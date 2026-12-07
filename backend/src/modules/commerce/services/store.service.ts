import { StoreTier } from '@prisma/client';
import { AppError } from '../../../common/errors/app-error.js';
import { audit } from '../../../common/audit/admin-audit.js';
import { emit } from '../../../common/events/domain-events.js';
import { ADMIN_PAGE_SIZE } from '../../../common/validation/admin-input.js';
import type { AdminOrderQuery, StoreOrderInput, StorePackageInput } from '../commerce.dto.js';
import { availableCredits, spendCredits } from '../../credits/credit.hold.js';
import { DAY_MS, PURCHASABLE_STORE_TIERS } from '../commerce.type.js';
import { planPriceCredits, quotePlan, VND_PER_CREDIT } from '../plan-pricing.js';
import * as storeRepository from '../repositories/store.repository.js';
import { transaction, type Db } from '../repositories/quota.repository.js';
import { assertBuyerActive, assertPending, auditDecision, markConfirmed, rejectOrder } from './order-approval.service.js';
import { expireLapsedPartner, partnerStateOf, professionalConfig, professionalOf } from './professional.service.js';
import { storePackageForUser, storeUsage, withQuotaTransaction } from './quota.service.js';

export const listCategories = () => storeRepository.findAllCategories();

type PackageRow = Awaited<ReturnType<typeof storeRepository.findPackageOrThrow>>;

/** Gói kèm giá theo xu (1 xu = 1 đ): priceCredits (tháng), yearlyPriceCredits (năm) */
const withCredits = <T extends PackageRow>(item: T) => ({
  ...item, priceCredits: planPriceCredits(item.monthlyPrice), yearlyPriceCredits: planPriceCredits(item.yearlyPrice),
});

/** includeFree dùng cho bảng so sánh mới; mặc định giữ danh sách trả phí của app cũ. */
export const listPackages = async (includeFree = false) =>
  (await storeRepository.findPackagesByTier(includeFree
    ? [StoreTier.PERSONAL, ...PURCHASABLE_STORE_TIERS]
    : [...PURCHASABLE_STORE_TIERS])).map(withCredits);

/**
 * % giảm khi mua gói Business theo hạng người bán: Cá nhân 0, Professional ProfessionalConfig.businessDiscountPercent (7%),
 * Đối tác partnerBusinessDiscountPercent (10%). Hồ sơ Đối tác đã duyệt đang chờ gói Business (SUSPENDED) cũng được mức Đối tác,
 * vì lần mua này kích hoạt Đối tác.
 */
async function businessDiscount(tx: Db, userId: string, now: Date) {
  const professional = await professionalOf(tx, userId, now);
  if (!professional.active) return 0;
  const [config, partner] = await Promise.all([professionalConfig(tx), partnerStateOf(tx, userId, now)]);
  return partner.state === 'APPROVED' || partner.state === 'SUSPENDED' ? config.partnerBusinessDiscountPercent : config.businessDiscountPercent;
}

/** Gói đang dùng, kỳ gói, lượt đã dùng, lượt còn lại và đơn đang chờ của người dùng */
export async function getMyStore(userId: string) {
  const now = new Date();
  return transaction(async (tx) => {
    const current = await storePackageForUser(tx, userId, now);
    const usage = await storeUsage(tx, userId, now);
    const pendingOrder = await storeRepository.findLatestPendingOrderSummary(tx, userId);
    return {
      package: withCredits(current.package),
      endsAt: current.endsAt,
      periodMonths: current.periodMonths,
      businessDiscountPercent: await businessDiscount(tx, userId, now),
      pendingOrder,
      usage,
      remaining: {
        // Không giới hạn tin mỗi ngày và tổng tin đang hiển thị; lượt đăng tính theo nhóm và chu kỳ. null giữ cho app cũ.
        listingsToday: null,
        activeListings: null,
        drafts: Math.max(0, current.package.draftLimit - usage.drafts),
        promotionsThisMonth: 0,
      },
    };
  });
}

/** Giá VND của gói theo kỳ */
const periodPrice = (item: PackageRow, periodMonths: number) => (periodMonths === 12 ? item.yearlyPrice : item.monthlyPrice);

/** Gói trả phí đang dùng theo dạng quotePlan cần; gói Miễn phí là null */
const activePlan = (current: Awaited<ReturnType<typeof storePackageForUser>>) => (current.endsAt && current.package.tier !== StoreTier.PERSONAL
  ? { packageId: current.package.id, priorityLevel: current.package.priorityLevel, periodMonths: current.periodMonths,
    priceCredits: planPriceCredits(periodPrice(current.package, current.periodMonths)), endsAt: current.endsAt }
  : null);

const downgradeError = (endsAt: Date | null) => new AppError(409, 'STORE_DOWNGRADE_NOT_ALLOWED',
  'Gói hiện tại còn hạn. Bạn chuyển sang gói thấp hơn được khi gói này hết hạn.', undefined, { endsAt: endsAt?.toISOString() });

/** Báo giá mua / gia hạn / nâng cấp sang [packageId] kỳ [periodMonths]; hạ gói lúc gói cao hơn còn hạn thì 409 */
async function planQuote(tx: Db, userId: string, packageId: string, periodMonths: number, now: Date) {
  const target = await storeRepository.findPackage(tx, packageId);
  if (!target || !target.active || target.tier === StoreTier.PERSONAL ||
      !(PURCHASABLE_STORE_TIERS as readonly StoreTier[]).includes(target.tier)) {
    throw new AppError(404, 'STORE_PACKAGE_NOT_FOUND', 'Gói không tồn tại.');
  }
  if (Number(periodPrice(target, periodMonths)) <= 0) {
    throw new AppError(409, 'PLAN_PERIOD_UNAVAILABLE', 'Gói này chưa bán theo kỳ đã chọn.', 'periodMonths');
  }
  const [current, discountPercent] = await Promise.all([storePackageForUser(tx, userId, now), businessDiscount(tx, userId, now)]);
  const quote = quotePlan({
    packageId: target.id, priorityLevel: target.priorityLevel, periodMonths,
    priceCredits: planPriceCredits(periodPrice(target, periodMonths), discountPercent),
  }, activePlan(current), now);
  if (!quote) throw downgradeError(current.endsAt);
  return { target, current, quote: { ...quote, discountPercent } };
}

/** Báo giá cho màn nâng cấp: { packageId, mode, price, credit, amount, periodMonths, discountPercent, endsAt, available } */
export async function getPlanQuote(userId: string, { packageId, periodMonths }: { packageId: string; periodMonths: number }) {
  return transaction(async (tx) => {
    const now = new Date();
    const { quote } = await planQuote(tx, userId, packageId, periodMonths, now);
    const wallet = await availableCredits(tx, userId);
    return { packageId, ...quote, available: wallet };
  });
}

const periodLabel = (periodMonths: number) => (periodMonths === 12 ? '12 tháng' : '1 tháng');

/**
 * Mua / gia hạn / nâng cấp gói Business bằng xu, có hiệu lực ngay, không cần admin duyệt. Gói áp dụng cho mọi ngành.
 * Thiếu xu thì 409 NOT_ENOUGH_CREDITS (details: required, available, missing).
 */
export async function subscribeWithCredits(userId: string, { packageId, periodMonths }: { packageId: string; periodMonths: number }) {
  const { result, planName } = await withQuotaTransaction(async (tx) => {
    const now = new Date();
    const { target, quote } = await planQuote(tx, userId, packageId, periodMonths, now);
    await expireLapsedPartner(tx, userId, now);
    const verb = quote.mode === 'UPGRADE' ? 'Nâng cấp' : quote.mode === 'RENEW' ? 'Gia hạn' : 'Mua';
    await spendCredits(tx, { userId, amount: quote.amount, note: `${verb} gói ${target.name} ${periodLabel(periodMonths)}` });
    const subscription = await storeRepository.upsertSubscription(tx, userId, {
      packageId: target.id, periodMonths, startsAt: now, endsAt: quote.endsAt,
    });
    return { result: { ...quote, packageId: target.id, subscription }, planName: target.name };
  });
  // Sau khi commit: báo gói đã kích hoạt (2.8)
  await emit('plan.activated', { userId, packageId: result.packageId, planName, endsAt: result.subscription.endsAt, mode: result.mode });
  return result;
}

/**
 * Đặt mua gói Business (chờ admin đối soát); mỗi người chỉ có một đơn chờ.
 * Cùng luật với mua bằng xu: hạ gói lúc gói cao hơn còn hạn thì 409, nâng gói được trừ phần giá trị còn lại của gói cũ.
 */
export async function createOrder(userId: string, { packageId, periodMonths }: StoreOrderInput) {
  return withQuotaTransaction(async (tx) => {
    const { quote } = await planQuote(tx, userId, packageId, periodMonths, new Date());
    if (await storeRepository.findPendingOrder(tx, userId)) {
      throw new AppError(409, 'STORE_ORDER_PENDING', 'Bạn đã có đơn gói đang chờ xác nhận.');
    }
    return storeRepository.createOrder(tx, {
      userId, packageId, periodMonths, discountPercent: quote.discountPercent, amount: quote.amount * VND_PER_CREDIT,
    });
  });
}

export const listPendingOrders = () => storeRepository.findPendingOrders();

/**
 * Xác nhận đơn đã thanh toán: kích hoạt gói một kỳ (tháng / năm theo đơn), tính hạn như mua bằng xu (quotePlan):
 * mua lại đúng gói đang chạy thì cộng dồn từ ngày hết hạn cũ, nâng gói thì kỳ mới tính từ hôm nay.
 * Người mua đã lên gói cao hơn trong lúc chờ thì 409 STORE_DOWNGRADE_NOT_ALLOWED (admin từ chối đơn).
 */
export async function confirmOrder(actorId: string, id: string, reason: unknown) {
  const { result, planName, userId } = await withQuotaTransaction(async (tx) => {
    const now = new Date();
    const order = await storeRepository.findOrderForApproval(tx, id);
    assertPending('STORE_ORDER', order);
    assertBuyerActive('STORE_ORDER', order.user);
    const [target, current] = await Promise.all([
      storeRepository.findPackageOrThrow(tx, order.packageId), storePackageForUser(tx, order.userId, now),
    ]);
    // Giá đã chốt lúc đặt đơn, ở đây chỉ cần hạn dùng nên priceCredits không ảnh hưởng
    const quote = quotePlan({ packageId: target.id, priorityLevel: target.priorityLevel, periodMonths: order.periodMonths, priceCredits: 0 },
      activePlan(current), now);
    if (!quote) throw downgradeError(current.endsAt);
    await markConfirmed(tx, 'STORE_ORDER', id, now);
    await expireLapsedPartner(tx, order.userId, now);
    const subscription = await storeRepository.upsertSubscription(tx, order.userId, {
      packageId: order.packageId, periodMonths: order.periodMonths, startsAt: now, endsAt: quote.endsAt,
    });
    await auditDecision(tx, 'STORE_ORDER', actorId, id, 'CONFIRM', reason, { status: 'PENDING' }, { status: 'CONFIRMED', amount: order.amount });
    return { result: { orderId: id, subscription }, planName: target.name, userId: order.userId };
  });
  // Sau khi commit: báo người mua gói đã kích hoạt (2.8)
  await emit('plan.activated', { userId, packageId: result.subscription.packageId, planName, endsAt: result.subscription.endsAt, mode: 'ORDER' });
  return result;
}


/** Nhắc gói cửa hàng sắp hết hạn trước chừng này ngày */
export const PLAN_REMINDER_DAYS = 3;
/** Gói hết hạn quá chừng này thì không báo nữa (backend tắt lâu) */
const PLAN_EXPIRED_LOOKBACK_MS = 2 * DAY_MS;

/**
 * Job nhắc gói cửa hàng (2.9): còn dưới 3 ngày thì nhắc gia hạn, đã hết hạn thì báo về gói Cá nhân.
 * Mỗi mốc hết hạn báo một lần (dedupeKey theo endsAt, gia hạn xong là mốc mới).
 */
export async function remindStorePlans(now = new Date()) {
  const [expiring, expired] = await Promise.all([
    storeRepository.findSubscriptionsEnding(now, new Date(now.getTime() + PLAN_REMINDER_DAYS * DAY_MS)),
    storeRepository.findSubscriptionsEnding(new Date(now.getTime() - PLAN_EXPIRED_LOOKBACK_MS), now),
  ]);
  const ref = (row: (typeof expiring)[number]) =>
    ({ userId: row.userId, packageId: row.packageId, planName: row.package.name, endsAt: row.endsAt });
  for (const row of expiring) {
    await emit('plan.expiring', { ...ref(row), daysLeft: Math.max(1, Math.ceil((row.endsAt.getTime() - now.getTime()) / DAY_MS)) });
  }
  for (const row of expired) await emit('plan.expired', ref(row));
  return expiring.length + expired.length;
}

export const rejectStoreOrder = (actorId: string, id: string, reason: unknown) => rejectOrder('STORE_ORDER', actorId, id, reason);

/* ---------- Quản trị (/admin/store-packages, /admin/store-orders) ---------- */

export const listAllPackages = () => storeRepository.findAllPackages();

/** Đơn mua gói, 25 đơn mỗi trang */
export async function listOrders({ page, status }: AdminOrderQuery) {
  const [items, total] = await storeRepository.findOrderPage(status, (page - 1) * ADMIN_PAGE_SIZE, ADMIN_PAGE_SIZE);
  return { items, total, page };
}

/**
 * Sửa gói Business, ghi AdminAudit. Gói Miễn phí (PERSONAL): giá 0, ưu tiên 0, luôn bật.
 * Gói trả phí: giá tháng > 0, giá năm không vượt 12 tháng. Lỗi 400 INVALID_PERSONAL_PACKAGE | INVALID_PACKAGE_PRICE
 */
export function updatePackage(actorId: string, id: string, data: StorePackageInput) {
  return withQuotaTransaction(async (tx) => {
    const old = await storeRepository.findPackageOrThrow(tx, id);
    const next = {
      yearlyPrice: data.yearlyPrice ?? old.yearlyPrice.toString(),
      active: data.active ?? old.active,
    };
    if (old.tier === StoreTier.PERSONAL && (data.monthlyPrice !== '0' || next.yearlyPrice !== '0' || data.priorityLevel !== 0 || !next.active)) {
      throw new AppError(400, 'INVALID_PERSONAL_PACKAGE', 'Gói Miễn phí phải giá 0, không có ưu tiên và luôn bật.');
    }
    if (old.tier !== StoreTier.PERSONAL) {
      if (Number(data.monthlyPrice) <= 0) throw new AppError(400, 'INVALID_PACKAGE_PRICE', 'Gói trả phí cần giá tháng lớn hơn 0.', 'monthlyPrice');
      if (Number(next.yearlyPrice) > Number(data.monthlyPrice) * 12) {
        throw new AppError(400, 'INVALID_PACKAGE_PRICE', 'Giá năm không được cao hơn 12 lần giá tháng.', 'yearlyPrice');
      }
    }
    const item = await storeRepository.updatePackage(tx, id, data);
    await audit(tx, actorId, 'UPDATE', 'STORE_PACKAGE', id, data.name, old, item);
    return item;
  });
}
