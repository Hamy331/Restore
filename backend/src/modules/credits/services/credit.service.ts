import { CreditBucket, CreditPayMethod, CreditTxnType, Prisma, SepayEventStatus, TopupStatus } from '@prisma/client';
import { AppError } from '../../../common/errors/app-error.js';
import { emit } from '../../../common/events/domain-events.js';
import { prisma } from '../../../lib/prisma.js';
import { serializableTransaction } from '../../commerce/repositories/quota.repository.js';
import * as repo from '../repositories/credit.repository.js';
import type { HistoryQuery, TopupInput } from '../credit.validator.js';
import {
  BONUS_REMINDER_DAYS, BONUS_TTL_MS, DAY_MS, HISTORY_FILTERS, MAX_PENDING_TOPUPS, PAID_TTL_MS, TOPUP_TTL_MS,
  gatewaySkipped, sandboxEnabled, summarizeWallet, topupCode, transferContent, vietQrAccount, vietQrImageUrl,
} from '../credit.type.js';
import * as sepay from '../credit.sepay.js';
import * as sepayApi from '../credit.sepay-api.js';
import * as zalopay from '../credit.zalopay.js';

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

/** Đơn nạp kèm cách trả: VietQR (ảnh mã + tài khoản) hoặc cổng; sandbox = được giả lập kết quả */
function withPayment(order: Order) {
  const account = order.method === CreditPayMethod.VIETQR ? vietQrAccount() : null;
  return {
    ...order,
    payment: {
      sandbox: sandboxEnabled(),
      // Trang thanh toán của cổng (ZaloPay); VietQR không có
      payUrl: order.payUrl ?? null,
      // Mở thẳng app ZaloPay (app-to-app); chỉ khi đơn còn chờ trả
      zaloPay: order.status === TopupStatus.PENDING ? zalopay.appToApp(order.payUrl) : null,
      vietQr: account && {
        bankBin: account.bankBin,
        accountNo: account.accountNo,
        accountName: account.accountName,
        content: transferContent(account, order.code),
        imageUrl: vietQrImageUrl(account, order.amountVnd, transferContent(account, order.code)),
      },
    },
  };
}

async function inTransaction<T>(work: (tx: repo.Db) => Promise<T>) {
  const result = await serializableTransaction(work);
  if (!result) throw new AppError(409, 'CREDIT_BUSY', 'Hệ thống đang bận, vui lòng thử lại.');
  return result.value;
}

/** Tạo đơn nạp PENDING (15 phút). Tối đa 3 đơn đang chờ. ZaloPay: tạo luôn đơn bên cổng. */
export async function createTopup(userId: string, { packageId, method }: TopupInput) {
  const now = new Date();
  const gateway = method === CreditPayMethod.ZALOPAY && !gatewaySkipped() ? zalopay.zaloPayConfig() : null;
  // Chế độ thử chưa có khoá ZaloPay: vẫn tạo đơn (không có trang cổng) để dùng nút giả lập
  if (method === CreditPayMethod.ZALOPAY && !gateway && !sandboxEnabled()) {
    throw new AppError(503, 'PAYMENT_METHOD_UNAVAILABLE', 'Cổng ZaloPay chưa được cấu hình.', 'method');
  }
  const create = () => inTransaction(async (tx) => {
    const pack = await repo.findActivePackage(tx, packageId);
    if (!pack) throw new AppError(404, 'CREDIT_PACKAGE_NOT_FOUND', 'Gói nạp không tồn tại hoặc đã ngừng bán.');
    await repo.expireStalePending(tx, userId, now);
    if (await repo.countPending(tx, userId) >= MAX_PENDING_TOPUPS) {
      throw new AppError(409, 'TOPUP_TOO_MANY_PENDING', 'Bạn đang có quá nhiều đơn nạp chưa thanh toán.');
    }
    return repo.createOrder(tx, {
      code: topupCode(),
      userId,
      packageId: pack.id,
      method,
      amountVnd: pack.priceVnd,
      credits: pack.credits,
      bonusCredits: pack.bonusCredits,
      expiresAt: new Date(now.getTime() + TOPUP_TTL_MS),
    });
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
  if (!gateway) return withPayment(order);
  try {
    const { appTransId, orderUrl } = await zalopay.createOrder(gateway, {
      code: order.code, userId, amountVnd: order.amountVnd, expireSeconds: TOPUP_TTL_MS / 1000, now,
    });
    const linked = await inTransaction((tx) => repo.attachGateway(tx, order.id, { providerRef: appTransId, payUrl: orderUrl }));
    return withPayment(linked);
  } catch (error) {
    console.error('[credits] ZaloPay create order failed', error);
    await inTransaction((tx) => repo.decidePending(tx, order.id, { status: TopupStatus.FAILED }));
    throw new AppError(502, 'PAYMENT_GATEWAY_ERROR', 'Không tạo được đơn trên cổng thanh toán, vui lòng thử lại.');
  }
}

type PendingOrder = Pick<Order, 'id' | 'userId' | 'code' | 'method' | 'providerRef' | 'expiresAt'>;

/**
 * Hỏi ZaloPay đơn đã trả chưa (máy chủ tự hỏi, không tin kết quả từ app); đã trả thì cộng xu luôn.
 * Callback có thể không tới (backend ở localhost, mạng lỗi...), nên ZaloPay yêu cầu hỏi lại trước khi
 * coi đơn là chưa trả. Lỗi mạng / lỗi cổng trả 'unknown', lần sau hỏi lại.
 */
async function checkZaloPay(
  order: PendingOrder, { now = new Date(), fresh = false }: { now?: Date; fresh?: boolean } = {},
): Promise<zalopay.GatewayStatus> {
  if (order.method !== CreditPayMethod.ZALOPAY || !order.providerRef) return 'none';
  // Đơn đã tạo trên cổng mà giờ không hỏi được (thiếu khoá, đang bỏ qua cổng): chưa biết kết quả
  const config = gatewaySkipped() ? null : zalopay.zaloPayConfig();
  if (!config) return 'unknown';
  // Hỏi chưa tới một phút trước thì dùng lại kết quả đó (tài liệu ZaloPay: mỗi phút một lần).
  // fresh = người dùng vừa thao tác (huỷ đơn, vừa trả xong quay về) nên hỏi ngay.
  const last = lastQueries.get(order.id);
  if (!fresh && last && !zalopay.queryDue(last.at, order.expiresAt, now)) return last.status;
  let status: zalopay.QueryResult['status'];
  try {
    const result = await zalopay.queryOrder(config, order.providerRef);
    status = result.status;
    if (result.status === 'paid') {
      await markPaid(order.id, { providerTxnId: `ZLP-${result.zpTransId}`, amountVnd: result.amount });
    } else if (result.status === 'unknown') {
      console.warn('[credits] ZaloPay query inconclusive', order.code, result.reason);
    }
  } catch (error) {
    console.warn('[credits] ZaloPay query failed', order.code, error instanceof Error ? error.message : error);
    status = 'unknown';
  }
  if (status === 'paid') lastQueries.delete(order.id);
  else lastQueries.set(order.id, { at: now.getTime(), status });
  return status;
}

/**
 * Lần hỏi ZaloPay gần nhất của từng đơn còn chờ (trong bộ nhớ, mỗi tiến trình một bản).
 * Xoá khi đơn được trả / đóng; job dọn các bản quá cũ.
 */
const lastQueries = new Map<string, { at: number; status: zalopay.QueryResult['status'] }>();

/**
 * Job mỗi phút: hỏi ZaloPay các đơn ZaloPay còn chờ trả mà chưa có callback (tài liệu ZaloPay,
 * cách khuyến nghị), để khách đã trả mà đóng app vẫn được cộng xu sớm. Đơn đã hết hạn để
 * expireStaleTopups xử lý. Trả về số đơn đã hỏi.
 */
export async function queryPendingZaloPay(now = new Date()) {
  if (gatewaySkipped() || !zalopay.zaloPayConfig()) return 0;
  for (const [id, last] of lastQueries) {
    if (now.getTime() - last.at > zalopay.UNSETTLED_GRACE_MS) lastQueries.delete(id);
  }
  const pending = await prisma.creditTopupOrder.findMany({
    where: { status: TopupStatus.PENDING, method: CreditPayMethod.ZALOPAY, providerRef: { not: null }, expiresAt: { gt: now } },
    select: { id: true, userId: true, code: true, method: true, providerRef: true, expiresAt: true },
    orderBy: { expiresAt: 'asc' },
    take: 200,
  });
  let queried = 0;
  for (const order of pending) {
    if (!zalopay.queryDue(lastQueries.get(order.id)?.at, order.expiresAt, now)) continue;
    queried++;
    await settlePending(order, now);
  }
  return queried;
}

/**
 * Đơn còn chờ trả: hỏi cổng trước (khách có thể vừa trả xong sát giờ), rồi đóng EXPIRED nếu đã quá hạn
 * và cổng cho thấy không còn trả được. Cổng chưa rõ (đang xử lý / hỏi lỗi) thì giữ đơn chờ để hỏi tiếp.
 * Trả về true nếu đã đóng.
 */
async function settlePending(order: PendingOrder, now: Date) {
  const gateway = await checkZaloPay(order, { now });
  const due = order.expiresAt <= now || gateway === 'expired';
  if (!due || !zalopay.canCloseExpired(gateway, order.expiresAt, now)) return false;
  if (gateway === 'processing' || gateway === 'unknown') {
    console.warn('[credits] Closing ZaloPay order without a confirmed status', order.code, gateway);
  }
  lastQueries.delete(order.id);
  return closePending(order, TopupStatus.EXPIRED);
}

async function ownOrder(tx: repo.Db, userId: string, id: string) {
  const order = await repo.findOrder(tx, id);
  if (!order || order.userId !== userId) throw new AppError(404, 'TOPUP_NOT_FOUND', 'Không tìm thấy đơn nạp.');
  return order;
}

/** Trạng thái đơn để app hỏi lại sau khi quay về từ cổng; đơn quá hạn chuyển EXPIRED */
export async function getTopup(userId: string, id: string) {
  // App hỏi mỗi 5 giây: chỉ đọc thường, không mở transaction SERIALIZABLE (pool Supabase
  // ít kết nối, mạng chậm thì transaction hết giờ và app chờ mãi). Đổi trạng thái vẫn an toàn
  // vì decidePending chỉ cập nhật khi đơn còn PENDING; cộng xu vẫn qua markPaid (có transaction).
  const current = await ownOrder(prisma, userId, id);
  if (current.status !== TopupStatus.PENDING) return withPayment(current);
  await settlePending(current, new Date());
  return withPayment(await ownOrder(prisma, userId, id));
}

/**
 * Đóng đơn còn chờ trả: cổng báo thất bại (FAILED) hoặc quá 15 phút (EXPIRED), rồi báo người nạp (2.2).
 * Đơn đã được xử lý trước đó thì không làm gì; trả về true nếu đã đóng.
 */
async function closePending(order: { id: string; userId: string; code: string }, status: 'FAILED' | 'EXPIRED') {
  if (!await repo.decidePending(prisma, order.id, { status })) return false;
  await emit('credit.topupFailed', { userId: order.userId, orderId: order.id, code: order.code, status });
  return true;
}

/**
 * Job: đơn chờ trả đã quá hạn → EXPIRED và báo người nạp. Đơn ZaloPay được hỏi cổng trước
 * (callback có thể đã lỡ): đã trả thì cộng xu, cổng chưa rõ thì để lần chạy sau hỏi lại.
 * Trả về số đơn đã đóng.
 */
export async function expireStaleTopups(now = new Date()) {
  const due = await prisma.creditTopupOrder.findMany({
    where: { status: TopupStatus.PENDING, expiresAt: { lte: now } },
    select: { id: true, userId: true, code: true, method: true, providerRef: true, expiresAt: true },
    orderBy: { expiresAt: 'asc' },
    take: 200,
  });
  let closed = 0;
  for (const order of due) if (await settlePending(order, now)) closed++;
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

/**
 * Người dùng huỷ đơn chưa trả. Đơn ZaloPay được hỏi cổng trước: khách có thể đã trả trong app ZaloPay
 * mà callback chưa tới. Đã trả thì cộng xu và trả về status PAID thay vì huỷ; cổng đang xử lý hoặc
 * hỏi không được thì không huỷ (đơn tự hết hạn, job hỏi lại cổng trước khi đóng).
 */
export async function cancelTopup(userId: string, id: string) {
  const order = await ownOrder(prisma, userId, id);
  if (order.status === TopupStatus.PENDING) {
    // Huỷ là việc người dùng vừa bấm, và huỷ nhầm đơn đã trả là mất tiền: luôn hỏi ZaloPay ngay
    const gateway = await checkZaloPay(order, { fresh: true });
    if (gateway === 'paid') return { id, status: TopupStatus.PAID };
    if (gateway === 'processing') {
      throw new AppError(409, 'TOPUP_PAYMENT_PROCESSING', 'ZaloPay đang xử lý thanh toán của đơn này, vui lòng chờ ít phút.');
    }
    if (gateway === 'unknown') {
      throw new AppError(503, 'PAYMENT_STATUS_UNKNOWN', 'Chưa kiểm tra được thanh toán với ZaloPay, vui lòng thử lại sau.');
    }
  }
  return inTransaction(async (tx) => {
    await ownOrder(tx, userId, id);
    if (!await repo.decidePending(tx, id, { status: TopupStatus.FAILED })) {
      throw new AppError(409, 'TOPUP_NOT_PENDING', 'Đơn không còn chờ thanh toán.');
    }
    lastQueries.delete(id);
    return { id, status: TopupStatus.FAILED };
  });
}

/**
 * Cổng đã xác nhận nhận tiền: đổi đơn sang PAID và cộng xu (nạp + tặng) trong cùng transaction.
 * Gọi lại nhiều lần với cùng đơn hoặc cùng mã giao dịch của cổng vẫn chỉ cộng một lần.
 * Chỉ gọi từ IPN/webhook đã kiểm chữ ký, hoặc cổng thử.
 */
export async function markPaid(orderId: string, { providerTxnId, amountVnd }: { providerTxnId: string; amountVnd: number }) {
  const now = new Date();
  let result: { order: Order; credited: boolean };
  try {
    result = await inTransaction(async (tx) => {
      const order = await repo.findOrder(tx, orderId);
      if (!order) throw new AppError(404, 'TOPUP_NOT_FOUND', 'Không tìm thấy đơn nạp.');
      if (order.status === TopupStatus.PAID) return { order, credited: false };
      if (order.amountVnd !== amountVnd) throw new AppError(409, 'TOPUP_AMOUNT_MISMATCH', 'Số tiền không khớp đơn nạp.');
      if (!await repo.markOrderPaid(tx, orderId, { providerTxnId, paidAt: now })) {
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
    // Mã giao dịch của cổng đã dùng cho đơn khác, hoặc đơn đã được cộng: không cộng lần nữa
    if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
      throw new AppError(409, 'TOPUP_ALREADY_PROCESSED', 'Giao dịch đã được xử lý.');
    }
    throw error;
  }
  // Sau khi commit: báo người nạp (2.1); lỗi ghi thông báo chỉ ghi log, xu vẫn đã cộng
  if (result.credited) {
    const { order } = result;
    await emit('credit.topupPaid', { userId: order.userId, orderId: order.id, code: order.code,
      credits: order.credits, bonus: order.bonusCredits });
  }
  return result;
}

export type ZaloPayReturnResult = 'paid' | 'pending' | 'failed' | 'invalid';

/**
 * Trang ZaloPay chuyển khách về sau khi trả. Chỉ tin tham số trên URL khi checksum đúng (key2), và
 * cũng không cộng xu từ đó: theo tài liệu ZaloPay, redirect hợp lệ mà chưa có callback thì hỏi
 * trạng thái đơn ngay; xu chỉ được cộng qua kết quả hỏi đó hoặc callback.
 */
export async function zaloPayReturn(query: Record<string, unknown>): Promise<ZaloPayReturnResult> {
  const config = gatewaySkipped() ? null : zalopay.zaloPayConfig();
  const redirect = config && zalopay.verifyRedirect(config, query);
  if (!redirect) return 'invalid';
  const order = await repo.findOrderByProviderRef(prisma, redirect.appTransId);
  if (!order) return 'invalid';
  if (order.status === TopupStatus.PAID) return 'paid';
  if (order.status !== TopupStatus.PENDING) return 'failed';
  // status khác 1: khách chưa trả được, đơn vẫn chờ để trả lại hoặc huỷ trong app
  if (redirect.status !== 1) return 'failed';
  return await checkZaloPay(order, { fresh: true }) === 'paid' ? 'paid' : 'pending';
}

/**
 * Callback ZaloPay gửi tới máy chủ khi khách trả xong. Chỉ cộng xu khi chữ ký đúng (key2).
 * Trả return_code: 1 = đã ghi nhận, -1 = sai chữ ký, 0 = lỗi tạm (ZaloPay gửi lại).
 */
export async function zaloPayCallback(body: { data?: unknown; mac?: unknown }) {
  const config = zalopay.zaloPayConfig();
  if (!config) return { return_code: 0, return_message: 'not configured' };
  const data = zalopay.verifyCallback(config, body.data, body.mac);
  if (!data) return { return_code: -1, return_message: 'mac not equal' };
  try {
    const order = await inTransaction((tx) => repo.findOrderByProviderRef(tx, data.app_trans_id));
    if (!order) return { return_code: 2, return_message: 'order not found' };
    await markPaid(order.id, { providerTxnId: `ZLP-${data.zp_trans_id}`, amountVnd: data.amount });
    lastQueries.delete(order.id);
    return { return_code: 1, return_message: 'success' };
  } catch (error) {
    if (error instanceof AppError && error.code === 'TOPUP_ALREADY_PROCESSED') return { return_code: 1, return_message: 'success' };
    console.error('[credits] ZaloPay callback failed', data.app_trans_id, error);
    return { return_code: 0, return_message: error instanceof Error ? error.message : 'error' };
  }
}

/**
 * Webhook SePay khi tài khoản nhận VietQR có tiền vào. Mỗi giao dịch (id của SePay) được ghi vào
 * SepayWebhookEvent trước khi xử lý, kèm payload gốc để đối soát.
 *
 * Webhook bật "Dùng để xác thực thanh toán": success là kết quả thanh toán, không phải "đã nhận".
 *  - 200 { success: true }  : giao dịch này đã trả đơn nạp (cộng xu).
 *  - 200 { success: false } : tiền vào nhưng không trả đơn nào (thiếu mã, sai số tiền, sai tài khoản,
 *                             đơn đã được trả bằng giao dịch khác...). Lưu UNMATCHED / DUPLICATE để người xem và hoàn tiền.
 *  - 500                     : lỗi tạm (DB...), SePay gửi lại; giao dịch giữ RECEIVED và được xử lý tiếp lần sau.
 *  - Cùng id gửi lại         : trả đúng kết quả đã chốt lần đầu.
 * Đơn đã hết hạn / bị huỷ mà tiền vẫn tới đúng số thì vẫn cộng xu (xu là hàng số, không lo hết hàng).
 */
export type SepayRequest = { authorization: unknown; signature: unknown; timestamp: unknown; rawBody: Buffer | undefined; body: unknown };

type SepayDecision = { status: SepayEventStatus; success: boolean; reason?: string; topupOrderId?: string | null };

/** Quyết định một giao dịch SePay trả đơn nạp nào. Chạy lại nhiều lần cho cùng giao dịch vẫn ra cùng kết quả. */
async function decideSepayTransfer(transfer: sepay.SepayTransfer): Promise<SepayDecision> {
  const unmatched = (reason: string, topupOrderId: string | null = null): SepayDecision =>
    ({ status: SepayEventStatus.UNMATCHED, success: false, reason, topupOrderId });
  if (transfer.transferType !== 'in') return { status: SepayEventStatus.IGNORED, success: false, reason: 'not incoming' };
  if (!sepay.isExpectedAccount(transfer.accountNumber, vietQrAccount()?.accountNo)) return unmatched('wrong receiving account');
  const code = sepay.extractTopupCode(transfer);
  if (!code) return unmatched('no topup code');
  const order = await repo.findOrderByCode(prisma, code);
  if (!order || order.method !== CreditPayMethod.VIETQR) return unmatched('order not found');
  if (transfer.amount !== order.amountVnd) return unmatched('amount mismatch', order.id);

  const providerTxnId = `SEPAY-${transfer.id}`;
  try {
    const { order: paid, credited } = await markPaid(order.id, { providerTxnId, amountVnd: transfer.amount });
    const paidBy = { status: SepayEventStatus.PAID, success: true, topupOrderId: order.id } as const;
    // Đã cộng bởi chính giao dịch này (VD lần trước lỗi giữa chừng) vẫn là thành công
    if (credited || paid.providerTxnId === providerTxnId) return paidBy;
    // Cùng lần chuyển tiền đã được nguồn kia cộng (webhook ↔ job đối soát): vẫn là thành công, không cộng thêm
    const payers = await repo.findPayingEvents(order.id);
    if (payers.some((event) => event.id !== transfer.id && sepay.isSameTransfer(event, transfer))) return paidBy;
    return { status: SepayEventStatus.DUPLICATE, success: false, reason: 'order already paid by another transfer', topupOrderId: order.id };
  } catch (error) {
    if (error instanceof AppError && error.code === 'TOPUP_NOT_PENDING') return unmatched('order can no longer be paid', order.id);
    if (error instanceof AppError && error.code === 'TOPUP_ALREADY_PROCESSED') {
      return { status: SepayEventStatus.DUPLICATE, success: false, reason: 'transaction already used', topupOrderId: order.id };
    }
    throw error;
  }
}

export async function sepayWebhook({ authorization, signature, timestamp, rawBody, body }: SepayRequest) {
  // Có Secret Key thì kiểm chữ ký HMAC (khuyến nghị, chạy được qua SePay CLI), không thì kiểm API Key
  const secret = sepay.sepayWebhookSecret();
  const key = sepay.sepayWebhookKey();
  if (!secret && !key) return { status: 503, body: { success: false, message: 'not configured' } };
  const authorized = secret
    ? sepay.verifySignature({ signature, timestamp, rawBody, secret })
    : sepay.verifyApiKey(authorization, key!);
  if (!authorized) {
    // Không ghi key ra log, chỉ ghi lý do để dò cấu hình
    console.warn('[credits] SePay webhook unauthorized:', secret
      ? `HMAC signature ${signature ? 'mismatch or expired' : 'header missing'}`
      : sepay.describeAuthHeader(authorization));
    return { status: 401, body: { success: false, message: 'unauthorized' } };
  }
  const transfer = sepay.parseWebhook(body);
  if (!transfer) return { status: 400, body: { success: false, message: 'invalid payload' } };
  try {
    const result = await processSepayTransfer(transfer, body, { source: 'webhook' });
    return { status: 200, body: { success: result.success, ...(result.reason ? { message: result.reason } : {}) } };
  } catch (error) {
    console.error('[credits] SePay webhook failed', transfer.id, error instanceof Error ? error.message : error);
    return { status: 500, body: { success: false } };
  }
}

/**
 * Ghi một giao dịch SePay (webhook hoặc API) rồi xử lý. Ghi trước khi xử lý: lỗi giữa chừng thì
 * lần sau (SePay gửi lại / job đối soát) xử lý tiếp, không mất giao dịch. Giao dịch đã chốt thì trả lại kết quả cũ.
 */
async function processSepayTransfer(
  transfer: sepay.SepayTransfer, payload: unknown, origin: { source: 'webhook' | 'api'; apiTransactionId?: string },
) {
  const event = await repo.recordSepayEvent({
    id: transfer.id,
    source: origin.source,
    apiTransactionId: origin.apiTransactionId,
    transferType: transfer.transferType,
    amountVnd: transfer.amount,
    code: transfer.code,
    accountNumber: transfer.accountNumber,
    referenceCode: transfer.referenceCode,
    transactionDate: transfer.transactionDate,
    payload: payload as Prisma.InputJsonValue,
  });
  if (event.status !== SepayEventStatus.RECEIVED) return { status: event.status, success: event.success, reason: event.reason };
  return decideAndRecord(transfer);
}

async function decideAndRecord(transfer: sepay.SepayTransfer) {
  const decision = await decideSepayTransfer(transfer);
  await repo.decideSepayEvent(transfer.id, decision);
  // Log chỉ có mã định danh, không có nội dung chuyển khoản / tên / số tài khoản
  const log = decision.status === SepayEventStatus.PAID || decision.status === SepayEventStatus.IGNORED ? console.info : console.warn;
  log('[credits] SePay', transfer.id, decision.status, decision.reason ?? '', transfer.code ?? '');
  return decision;
}

/** Đối soát chỉ xử lý giao dịch cũ hơn chừng này: giao dịch mới để webhook tới trước */
const RECONCILE_SETTLE_MS = 5 * 60_000;
/** Lần chạy đầu tiên (chưa có con trỏ) xét giao dịch trong chừng này ngày gần nhất */
const RECONCILE_FIRST_RUN_DAYS = 3;
const SYNC_TRANSACTIONS = 'transactions';

/**
 * Job đối soát SePay (chạy định kỳ): kéo giao dịch tiền vào mới từ SePay API v2 (since_id), giao dịch nào
 * webhook chưa báo thì xử lý y như webhook (cộng xu, hoặc lưu UNMATCHED / DUPLICATE để hoàn tiền).
 * Cùng một lần chuyển tiền không bao giờ cộng hai lần: markPaid chỉ đổi đơn còn chờ, và giao dịch đã có
 * bản ghi webhook thì chỉ nối lại. Cũng xử lý tiếp các giao dịch đã ghi nhận mà bị lỗi giữa chừng.
 * Thiếu SEPAY_API_TOKEN thì bỏ qua. Trả về số giao dịch đã xét và số đã cộng xu.
 */
export async function reconcileSepayTransactions(now = new Date()) {
  await resumeStuckSepayEvents(now);
  const config = sepayApi.sepayApiConfig();
  if (!config) return { checked: 0, paid: 0 };

  let cursor = await repo.getSepaySyncCursor(SYNC_TRANSACTIONS);
  const query: Record<string, string> = { transfer_type: 'in', transaction_date_sort: 'asc', per_page: '100',
    ...(cursor ? { since_id: cursor }
      : { transaction_date_from: sepayApi.formatVnDateTime(new Date(now.getTime() - RECONCILE_FIRST_RUN_DAYS * DAY_MS)) }) };
  let checked = 0;
  let paid = 0;
  pages: for (let page = 1; ; page++) {
    const { rows, hasMore } = await sepayApi.listTransactionsPage(config, { ...query, page: String(page) });
    for (const row of rows) {
      const bookedAt = sepayApi.parseVnDateTime(row.transaction_date);
      // Giao dịch quá mới: dừng ở đây, chưa dời con trỏ qua, để webhook tới trước; lần sau xét lại
      if (bookedAt && now.getTime() - bookedAt.getTime() < RECONCILE_SETTLE_MS) break pages;
      if (await reconcileApiRow(row) === SepayEventStatus.PAID) paid++;
      checked++;
      cursor = row.id;
    }
    if (cursor) await repo.saveSepaySyncCursor(SYNC_TRANSACTIONS, cursor);
    if (!hasMore || rows.length === 0) break;
    // SePay API giới hạn 3 request/giây
    await new Promise((resolve) => setTimeout(resolve, 400));
  }
  if (cursor) await repo.saveSepaySyncCursor(SYNC_TRANSACTIONS, cursor);
  if (paid > 0) console.info('[credits] SePay reconcile recovered', paid, 'payment(s)');
  return { checked, paid };
}

/** Một dòng API: bỏ qua nếu đã xử lý (qua webhook hoặc lần trước), còn lại xử lý như webhook */
async function reconcileApiRow(row: sepayApi.ApiTransaction) {
  if (await repo.findEventByApiTransaction(row.id)) return null;
  const transfer = sepayApi.apiRowToTransfer(row);
  if (!transfer) return null;
  if (transfer.transactionDate) {
    const twins = await repo.findWebhookTwins({ amountVnd: transfer.amount, transactionDate: transfer.transactionDate, referenceCode: transfer.referenceCode });
    const twin = twins.find((event) => sepay.isSameTransfer(event, transfer));
    if (twin) {
      await repo.linkApiTransaction(twin.id, row.id);
      return null;
    }
  }
  const result = await processSepayTransfer(transfer, row, { source: 'api', apiTransactionId: row.id });
  return result.status;
}

/** Giao dịch đã ghi nhận nhưng xử lý dở (VD DB lỗi giữa chừng, SePay hết lượt gửi lại): xử lý tiếp */
async function resumeStuckSepayEvents(now: Date) {
  for (const event of await repo.findStuckSepayEvents(new Date(now.getTime() - RECONCILE_SETTLE_MS))) {
    const parsed = event.source === 'api'
      ? sepayApi.apiRowToTransfer(event.payload as sepayApi.ApiTransaction)
      : sepay.parseWebhook(event.payload);
    if (!parsed) continue;
    await decideAndRecord({ ...parsed, id: event.id });
  }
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
