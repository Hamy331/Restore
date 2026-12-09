import { CreditBucket, CreditPayMethod, CreditTxnType, Prisma, TopupStatus } from '@prisma/client';
import { AppError } from '../../../common/errors/app-error.js';
import { emit } from '../../../common/events/domain-events.js';
import { prisma } from '../../../lib/prisma.js';
import { serializableTransaction } from '../../commerce/repositories/quota.repository.js';
import * as repo from '../repositories/credit.repository.js';
import type { HistoryQuery, TopupInput } from '../credit.validator.js';
import {
  BONUS_REMINDER_DAYS, BONUS_TTL_MS, DAY_MS, HISTORY_FILTERS, MAX_PENDING_TOPUPS, PAID_TTL_MS, TOPUP_TTL_MS,
  sandboxEnabled, summarizeWallet, topupCode,
} from '../credit.type.js';
import * as vnpay from '../credit.vnpay.js';

/**
 * Xu ReStore (tên trong code: credit). Số dư luôn tính từ sổ cái CreditTransaction,
 * xu chỉ được cộng trong markPaid(), nơi duy nhất đổi đơn nạp sang PAID.
 */

export const listPackages = () => repo.findActivePackages();

export async function getWallet(userId: string) {
  const now = new Date();
  const [sums, next, held] = await Promise.all([
    repo.sumByBucket(userId), repo.findNextBonusExpiry(userId, now), repo.sumHeld(userId),
  ]);
  return summarizeWallet(sums, next?.expiresAt ?? null, held);
}

/**
 * Xu tặng còn trong ví, tách theo từng lần được tặng kèm hạn dùng (gần hết hạn trước):
 * [{ id, type: BONUS | REFUND, note, amount, grantedAt, expiresAt }].
 * Xu tặng được tiêu theo hạn gần nhất trước, nên phần còn lại nằm ở các lần tặng hạn xa nhất;
 * số còn lại của mỗi lần = phần số dư xu tặng rơi vào lần đó khi chia từ lần hạn xa nhất về.
 */
export async function getBonusBatches(userId: string) {
  const now = new Date();
  const [balance, grants] = await Promise.all([
    prisma.creditTransaction.aggregate({ where: { userId, bucket: CreditBucket.BONUS }, _sum: { amount: true } }),
    prisma.creditTransaction.findMany({
      where: { userId, bucket: CreditBucket.BONUS, amount: { gt: 0 }, OR: [{ expiresAt: null }, { expiresAt: { gt: now } }] },
      select: { id: true, type: true, note: true, amount: true, createdAt: true, expiresAt: true },
    }),
  ]);
  // Hạn xa nhất (hoặc không hết hạn) nhận số dư trước
  grants.sort((a, b) => (b.expiresAt?.getTime() ?? Infinity) - (a.expiresAt?.getTime() ?? Infinity));
  let left = Math.max(0, balance._sum.amount ?? 0);
  const batches = [];
  for (const grant of grants) {
    if (left <= 0) break;
    const amount = Math.min(grant.amount, left);
    left -= amount;
    batches.push({ id: grant.id, type: grant.type, note: grant.note, amount, grantedAt: grant.createdAt, expiresAt: grant.expiresAt });
  }
  return batches.reverse();
}

export async function listTransactions(userId: string, { page, limit, type }: HistoryQuery) {
  const types = type ? HISTORY_FILTERS[type] : undefined;
  const [items, totalItems] = await Promise.all([
    repo.findTransactions(userId, types, (page - 1) * limit, limit),
    repo.countTransactions(userId, types),
  ]);
  return { items, page, limit, totalItems };
}

type Order = NonNullable<Awaited<ReturnType<typeof repo.findOrder>>>;

/**
 * Đơn nạp kèm cách trả: vnpay.paymentUrl = trang thanh toán VNPAY (chỉ khi đơn còn chờ trả);
 * sandbox = được giả lập kết quả.
 */
function withPayment({ paymentUrl, ...order }: Order) {
  const payable = order.method === CreditPayMethod.VNPAY && order.status === TopupStatus.PENDING && !!paymentUrl;
  return { ...order, payment: { sandbox: sandboxEnabled(), vnpay: payable ? { paymentUrl } : null } };
}

async function inTransaction<T>(work: (tx: repo.Db) => Promise<T>) {
  const result = await serializableTransaction(work);
  if (!result) throw new AppError(409, 'CREDIT_BUSY', 'Hệ thống đang bận, vui lòng thử lại.');
  return result.value;
}

/** Tạo đơn nạp PENDING (15 phút) kèm link thanh toán VNPAY. Tối đa 3 đơn đang chờ. ip = IP người mua (VNPAY bắt buộc) */
export async function createTopup(userId: string, { packageId, method, client }: TopupInput, ip?: string) {
  return createPendingOrder(userId, { ip, client, orderInfo: 'Nap xu RoundStore' }, async (tx) => {
    const pack = await repo.findActivePackage(tx, packageId);
    if (!pack) throw new AppError(404, 'CREDIT_PACKAGE_NOT_FOUND', 'Gói nạp không tồn tại hoặc đã ngừng bán.');
    return { packageId: pack.id, method, amountVnd: pack.priceVnd, credits: pack.credits, bonusCredits: pack.bonusCredits };
  });
}

export type PlanPurchase = { packageId: string; periodMonths: number; autoRenew: boolean };

/**
 * Đơn VNPAY trả một gói Business: số tiền đúng bằng số xu cần trả (1 xu = 1 đ). VNPAY xác nhận thì
 * cộng xu như nạp thường, rồi sự kiện credit.topupPaid (kèm plan) để gói được kích hoạt bằng chính số xu đó.
 */
export async function createPlanTopup(userId: string,
  { credits, plan, client }: { credits: number; plan: PlanPurchase; client?: vnpay.PaymentClient }, ip?: string) {
  return createPendingOrder(userId, { ip, client, orderInfo: 'Thanh toan goi RoundStore' }, async () => ({
    method: CreditPayMethod.VNPAY, amountVnd: credits, credits, bonusCredits: 0,
    planPackageId: plan.packageId, planPeriodMonths: plan.periodMonths, planAutoRenew: plan.autoRenew,
  }));
}

type OrderFields = Omit<Prisma.CreditTopupOrderUncheckedCreateInput, 'code' | 'userId' | 'expiresAt' | 'paymentUrl'>;

async function createPendingOrder(userId: string, payment: { ip?: string; client?: vnpay.PaymentClient; orderInfo: string }, fields: (tx: repo.Db) => Promise<OrderFields>) {
  const config = vnpay.vnpayConfig();
  // Không có VNPAY thì chỉ tạo đơn khi được giả lập kết quả (sandbox), không thì đơn không bao giờ trả được
  if (!config && !sandboxEnabled()) throw new AppError(503, 'PAYMENT_UNAVAILABLE', 'Cổng thanh toán đang tạm ngưng, vui lòng thử lại sau.');
  const now = new Date();
  const create = () => inTransaction(async (tx) => {
    const data = await fields(tx);
    await repo.expireStalePending(tx, userId, now);
    if (await repo.countPending(tx, userId) >= MAX_PENDING_TOPUPS) {
      throw new AppError(409, 'TOPUP_TOO_MANY_PENDING', 'Bạn đang có quá nhiều đơn nạp chưa thanh toán.');
    }
    const code = topupCode();
    const expiresAt = new Date(now.getTime() + TOPUP_TTL_MS);
    const paymentUrl = config && vnpay.buildPaymentUrl(config, {
      txnRef: code, amountVnd: data.amountVnd, orderInfo: `${payment.orderInfo} ${code}`,
      ipAddr: vnpay.clientIp(payment.ip), createdAt: now, expiresAt, client: payment.client,
    });
    return repo.createOrder(tx, { ...data, code, userId, expiresAt, paymentUrl });
  });
  // Mã đơn trùng (rất hiếm, ràng buộc UNIQUE chặn lại): tạo lại với mã mới
  let order: Order | undefined;
  for (let attempt = 0; !order; attempt++) {
    try {
      order = await create();
    } catch (error) {
      const duplicateCode = error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002'
        && String(error.meta?.target ?? '').includes('code');
      if (!duplicateCode || attempt >= 2) throw error;
    }
  }
  return withPayment(order);
}

async function ownOrder(tx: repo.Db, userId: string, id: string) {
  const order = await repo.findOrder(tx, id);
  if (!order || order.userId !== userId) throw new AppError(404, 'TOPUP_NOT_FOUND', 'Không tìm thấy đơn nạp.');
  return order;
}

/** Trạng thái đơn để app kiểm tra kết quả thanh toán; đơn quá hạn chuyển EXPIRED */
export async function getTopup(userId: string, id: string) {
  // App hỏi mỗi 5 giây: chỉ đọc thường, không mở transaction SERIALIZABLE (pool Supabase
  // ít kết nối, mạng chậm thì transaction hết giờ và app chờ mãi). Đổi trạng thái vẫn an toàn
  // vì decidePending chỉ cập nhật khi đơn còn PENDING; cộng xu vẫn qua markPaid (có transaction).
  const current = await ownOrder(prisma, userId, id);
  if (current.status !== TopupStatus.PENDING || current.expiresAt > new Date()) return withPayment(current);
  await closePending(current, TopupStatus.EXPIRED);
  return withPayment(await ownOrder(prisma, userId, id));
}

/**
 * Đóng đơn còn chờ trả khi VNPAY báo thất bại / giả lập thất bại (FAILED) hoặc khi quá hạn (EXPIRED), rồi báo người nạp.
 * responseCode = mã lỗi VNPAY (vnp_ResponseCode) để app hiện lý do. Đơn đã được xử lý trước đó thì không làm gì;
 * trả về true nếu đã đóng.
 */
async function closePending(order: { id: string; userId: string; code: string }, status: 'FAILED' | 'EXPIRED', responseCode?: string) {
  if (!await repo.decidePending(prisma, order.id, { status, ...(responseCode ? { providerResponseCode: responseCode } : {}) })) return false;
  await emit('credit.topupFailed', { userId: order.userId, orderId: order.id, code: order.code, status });
  return true;
}

/** Job: đóng đơn chờ trả đã quá hạn và thông báo cho người nạp. */
export async function expireStaleTopups(now = new Date()) {
  const due = await prisma.creditTopupOrder.findMany({
    where: { status: TopupStatus.PENDING, expiresAt: { lte: now } },
    select: { id: true, userId: true, code: true },
    orderBy: { expiresAt: 'asc' },
    take: 200,
  });
  let closed = 0;
  for (const order of due) if (await closePending(order, TopupStatus.EXPIRED)) closed++;
  return closed;
}

/**
 * Job nhắc xu tặng sắp hết hạn (2.4): người có xu tặng hết hạn trong BONUS_REMINDER_DAYS ngày tới
 * mà vẫn còn trong ví. Xu tặng được tiêu trước theo hạn gần nhất, nên phần còn lại nằm ở các lần tặng
 * hạn xa nhất; số xu sắp hết = số xu tặng còn lại trừ phần thuộc các lần tặng hết hạn sau khoảng nhắc.
 * Mỗi mốc hết hạn nhắc một lần (dedupeKey trong thông báo).
 */
export async function remindBonusExpiring(now = new Date()) {
  const windowEnd = new Date(now.getTime() + BONUS_REMINDER_DAYS * DAY_MS);
  const soon = await prisma.creditTransaction.groupBy({
    by: ['userId'],
    where: { bucket: CreditBucket.BONUS, amount: { gt: 0 }, expiresAt: { gt: now, lte: windowEnd } },
    _min: { expiresAt: true },
    _sum: { amount: true },
  });
  let reminded = 0;
  for (const row of soon) {
    const [balance, later] = await Promise.all([
      prisma.creditTransaction.aggregate({ where: { userId: row.userId, bucket: CreditBucket.BONUS }, _sum: { amount: true } }),
      prisma.creditTransaction.aggregate({
        where: { userId: row.userId, bucket: CreditBucket.BONUS, amount: { gt: 0 }, expiresAt: { gt: windowEnd } },
        _sum: { amount: true },
      }),
    ]);
    const amount = Math.min(row._sum.amount ?? 0, (balance._sum.amount ?? 0) - (later._sum.amount ?? 0));
    const expiresAt = row._min.expiresAt;
    if (amount <= 0 || !expiresAt) continue;
    const daysLeft = Math.max(1, Math.ceil((expiresAt.getTime() - now.getTime()) / DAY_MS));
    await emit('credit.bonusExpiring', { userId: row.userId, amount, expiresAt, daysLeft });
    reminded++;
  }
  return reminded;
}

/** Job chỉ xét các lần tặng hết hạn trong chừng này ngày gần nhất (lần trước đã trừ xong) */
const BONUS_EXPIRY_LOOKBACK_DAYS = 30;

/**
 * Job trừ xu tặng đã hết hạn (bút toán EXPIRE, loại BONUS). Xu tặng tiêu theo hạn gần nhất trước
 * (mọi lần tặng cùng hạn 90 ngày, nên hạn gần nhất cũng là lần tặng cũ nhất), vậy phần đã tiêu / đã trừ
 * luôn lấy từ các lần tặng cũ trước. Số cần trừ = tổng các lần tặng đã hết hạn − tổng xu tặng đã ra
 * (tiêu + trừ trước đó), không vượt số xu tặng còn lại. Chạy lại nhiều lần không trừ thêm.
 * Trả về tổng số xu đã trừ.
 */
export async function expireBonusCredits(now = new Date()) {
  const users = await prisma.creditTransaction.groupBy({
    by: ['userId'],
    where: {
      bucket: CreditBucket.BONUS, amount: { gt: 0 },
      expiresAt: { lte: now, gt: new Date(now.getTime() - BONUS_EXPIRY_LOOKBACK_DAYS * DAY_MS) },
    },
  });
  let total = 0;
  for (const { userId } of users) {
    total += await inTransaction(async (tx) => {
      const bonus = { userId, bucket: CreditBucket.BONUS };
      const [expired, outflow, balance] = await Promise.all([
        tx.creditTransaction.aggregate({ where: { ...bonus, amount: { gt: 0 }, expiresAt: { lte: now } }, _sum: { amount: true } }),
        tx.creditTransaction.aggregate({ where: { ...bonus, amount: { lt: 0 } }, _sum: { amount: true } }),
        tx.creditTransaction.aggregate({ where: bonus, _sum: { amount: true } }),
      ]);
      const due = Math.min(balance._sum.amount ?? 0, (expired._sum.amount ?? 0) + (outflow._sum.amount ?? 0));
      if (due <= 0) return 0;
      await repo.createTransactions(tx, [{ ...bonus, type: CreditTxnType.EXPIRE, amount: -due, note: 'Xu tặng hết hạn' }]);
      return due;
    });
  }
  return total;
}

/** Người dùng huỷ đơn còn chờ thanh toán. */
export async function cancelTopup(userId: string, id: string) {
  return inTransaction(async (tx) => {
    await ownOrder(tx, userId, id);
    if (!await repo.decidePending(tx, id, { status: TopupStatus.FAILED })) {
      throw new AppError(409, 'TOPUP_NOT_PENDING', 'Đơn không còn chờ thanh toán.');
    }
    return { id, status: TopupStatus.FAILED };
  });
}

export type PaymentDetails = { bankCode?: string | null; cardType?: string | null; responseCode?: string | null };

/**
 * Đổi đơn sang PAID và cộng xu (nạp + tặng) trong cùng transaction.
 * Gọi lại với cùng đơn hoặc cùng mã giao dịch vẫn chỉ cộng một lần.
 * Chỉ gọi từ IPN của VNPAY hoặc khi giả lập trong sandbox.
 */
export async function markPaid(orderId: string,
  { providerTxnId, amountVnd, details = {} }: { providerTxnId: string; amountVnd: number; details?: PaymentDetails }) {
  const now = new Date();
  let result: { order: Order; credited: boolean };
  try {
    result = await inTransaction(async (tx) => {
      const order = await repo.findOrder(tx, orderId);
      if (!order) throw new AppError(404, 'TOPUP_NOT_FOUND', 'Không tìm thấy đơn nạp.');
      if (order.status === TopupStatus.PAID) return { order, credited: false };
      if (order.amountVnd !== amountVnd) throw new AppError(409, 'TOPUP_AMOUNT_MISMATCH', 'Số tiền không khớp đơn nạp.');
      if (!await repo.markOrderPaid(tx, orderId, {
        providerTxnId, paidAt: now,
        providerBankCode: details.bankCode ?? null, providerCardType: details.cardType ?? null, providerResponseCode: details.responseCode ?? null,
      })) {
        throw new AppError(409, 'TOPUP_NOT_PENDING', 'Đơn không còn chờ thanh toán.');
      }
      const base = { userId: order.userId, topupOrderId: order.id };
      await repo.createTransactions(tx, [
        { ...base, type: CreditTxnType.TOPUP, bucket: CreditBucket.PAID, amount: order.credits,
          expiresAt: new Date(now.getTime() + PAID_TTL_MS) },
        ...(order.bonusCredits > 0 ? [{ ...base, type: CreditTxnType.BONUS, bucket: CreditBucket.BONUS, amount: order.bonusCredits,
          expiresAt: new Date(now.getTime() + BONUS_TTL_MS) }] : []),
      ]);
      return { order: { ...order, status: TopupStatus.PAID, providerTxnId, paidAt: now }, credited: true };
    });
  } catch (error) {
    // Mã giao dịch đã dùng cho đơn khác, hoặc đơn đã được cộng: không cộng lần nữa
    if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
      throw new AppError(409, 'TOPUP_ALREADY_PROCESSED', 'Giao dịch đã được xử lý.');
    }
    throw error;
  }
  // Sau khi commit: báo người nạp (2.1); lỗi ghi thông báo chỉ ghi log, xu vẫn đã cộng
  if (result.credited) {
    const { order } = result;
    await emit('credit.topupPaid', { userId: order.userId, orderId: order.id, code: order.code,
      credits: order.credits, bonus: order.bonusCredits,
      ...(order.planPackageId && order.planPeriodMonths ? { plan: {
        packageId: order.planPackageId, periodMonths: order.planPeriodMonths, autoRenew: order.planAutoRenew } } : {}) });
  }
  return result;
}

/**
 * IPN của VNPAY (server VNPAY gọi server mình, GET kèm tham số vnp_*): kết quả thanh toán của một đơn.
 * Trả về đúng mã VNPAY chờ đợi; VNPAY gọi lại nếu không nhận được 00 / 02:
 *  - 97 sai chữ ký · 01 không có đơn · 04 sai số tiền · 02 đơn đã xử lý xong · 99 lỗi tạm (VNPAY gửi lại)
 *  - 00 đã ghi nhận: thành công thì cộng xu (markPaid), thất bại / huỷ thì đóng đơn FAILED kèm mã lỗi.
 * Đơn đã hết hạn / bị huỷ trong app mà tiền vẫn trừ thành công thì vẫn cộng xu (tiền đã nhận).
 */
export async function vnpayIpn(query: unknown): Promise<vnpay.IpnResponse> {
  const config = vnpay.vnpayConfig();
  if (!config) return vnpay.IPN.unknown;
  const params = vnpay.vnpParams(query);
  if (!vnpay.verifySecureHash(params, config.hashSecret)) {
    console.warn('[credits] VNPAY IPN signature mismatch', params.vnp_TxnRef ?? '');
    return vnpay.IPN.invalidSignature;
  }
  const result = vnpay.parseResult(params);
  if (!result) return vnpay.IPN.notFound;
  try {
    const order = await repo.findOrderByCode(prisma, result.txnRef);
    if (!order || order.method !== CreditPayMethod.VNPAY) return vnpay.IPN.notFound;
    if (order.amountVnd !== result.amountVnd) return vnpay.IPN.invalidAmount;
    if (order.status === TopupStatus.PAID) return vnpay.IPN.alreadyConfirmed;
    if (result.success) {
      await markPaid(order.id, {
        providerTxnId: `VNPAY-${result.transactionNo ?? result.txnRef}`, amountVnd: result.amountVnd,
        details: { bankCode: result.bankCode, cardType: result.cardType, responseCode: result.responseCode },
      });
      console.info('[credits] VNPAY paid', order.code, result.transactionNo ?? '');
      return vnpay.IPN.ok;
    }
    if (order.status !== TopupStatus.PENDING) return vnpay.IPN.alreadyConfirmed;
    await closePending(order, TopupStatus.FAILED, result.responseCode);
    console.info('[credits] VNPAY failed', order.code, result.responseCode);
    return vnpay.IPN.ok;
  } catch (error) {
    if (error instanceof AppError && (error.code === 'TOPUP_ALREADY_PROCESSED' || error.code === 'TOPUP_NOT_PENDING')) {
      return vnpay.IPN.alreadyConfirmed;
    }
    console.error('[credits] VNPAY IPN failed', result.txnRef, error instanceof Error ? error.message : error);
    return vnpay.IPN.unknown;
  }
}

export type ReturnOutcome = { orderId: string | null; result: 'success' | 'failed' | 'unknown'; code: string | null };

/**
 * Return URL: VNPAY đưa trình duyệt người mua về đây sau khi trả. Chỉ để mở lại app đúng màn kết quả;
 * KHÔNG cộng xu ở đây (đó là việc của IPN), app tự hỏi trạng thái đơn để biết chắc.
 */
export async function vnpayReturn(query: unknown): Promise<ReturnOutcome> {
  const config = vnpay.vnpayConfig();
  const params = vnpay.vnpParams(query);
  const result = config && vnpay.verifySecureHash(params, config.hashSecret) ? vnpay.parseResult(params) : null;
  if (!result) return { orderId: null, result: 'unknown', code: null };
  const order = await repo.findOrderByCode(prisma, result.txnRef);
  return { orderId: order?.id ?? null, result: result.success ? 'success' : 'failed', code: result.responseCode || null };
}

/** Cổng thử: giả lập cổng trả kết quả cho đơn của chính mình. Chỉ bật khi PAYMENT_MODE="sandbox" và không phải production. */
export async function simulateSandbox(userId: string, id: string, result: 'success' | 'fail') {
  if (!sandboxEnabled()) throw new AppError(404, 'NOT_FOUND', 'Không tìm thấy.');
  const order = await inTransaction((tx) => ownOrder(tx, userId, id));
  if (order.status !== TopupStatus.PENDING) throw new AppError(409, 'TOPUP_NOT_PENDING', 'Đơn không còn chờ thanh toán.');
  // Giả lập cổng báo thất bại: như cổng thật, có thông báo (2.2)
  if (result === 'fail') {
    if (!await closePending(order, TopupStatus.FAILED)) throw new AppError(409, 'TOPUP_NOT_PENDING', 'Đơn không còn chờ thanh toán.');
    return { id, status: TopupStatus.FAILED };
  }
  const { order: paid } = await markPaid(order.id, { providerTxnId: `SANDBOX-${order.code}`, amountVnd: order.amountVnd });
  return withPayment(paid);
}
