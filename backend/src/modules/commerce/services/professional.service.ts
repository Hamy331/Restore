import { AppError } from '../../../common/errors/app-error.js';
import { emit } from '../../../common/events/domain-events.js';
import { availableCredits, spendCredits } from '../../credits/credit.hold.js';
import { PROFESSIONAL_MAX_MONTHS, professionalAmount, professionalPeriod, professionalStatus } from '../professional.js';
import { transaction, type Db } from '../repositories/quota.repository.js';
import { withQuotaTransaction } from './quota.service.js';

/** Cấu hình Shop Professional; chưa có thì 503 (migration chưa chạy) */
export async function professionalConfig(tx: Db) {
  const config = await tx.professionalConfig.findUnique({ where: { id: 'default' } });
  if (!config) throw new AppError(503, 'PROFESSIONAL_CONFIG_UNAVAILABLE', 'Shop Professional chưa được cấu hình.');
  return { ...config, monthlyPrice: Number(config.monthlyPrice) };
}

const findState = (tx: Db, userId: string) =>
  tx.professionalSubscription.findUnique({ where: { userId }, select: { trialStartsAt: true, trialEndsAt: true, paidUntil: true } });

/** Shop đã duyệt hoặc đã xác minh: điều kiện để có quyền Professional */
async function hasApprovedShop(tx: Db, userId: string) {
  const shop = await tx.shop.findUnique({ where: { ownerId: userId }, select: { status: true, verificationType: true } });
  return !!shop && (shop.status === 'APPROVED' || shop.verificationType !== null);
}

/**
 * Quyền Shop Professional của người dùng: active khi shop đã duyệt và đang dùng thử / còn hạn trả phí.
 * Trả { status: NONE | TRIAL | PAID | EXPIRED, active, endsAt, trialUsed, trialEndsAt, paidUntil, shopApproved }
 */
export async function professionalOf(tx: Db, userId: string, now: Date) {
  const [state, shopApproved] = await Promise.all([findState(tx, userId), hasApprovedShop(tx, userId)]);
  const status = professionalStatus(state, now);
  return {
    ...status, active: status.active && shopApproved, shopApproved,
    trialEndsAt: state?.trialEndsAt ?? null, paidUntil: state?.paidUntil ?? null,
  };
}

/** Quyền Professional còn hiệu lực, không thì 403 PROFESSIONAL_REQUIRED */
export async function assertProfessional(tx: Db, userId: string, now: Date, feature: string) {
  if ((await professionalOf(tx, userId, now)).active) return;
  throw new AppError(403, 'PROFESSIONAL_REQUIRED', `${feature} chỉ dành cho Shop Professional đang dùng thử hoặc còn hạn.`);
}

/** Bắt đầu dùng thử khi hồ sơ cửa hàng được duyệt; tài khoản đã dùng thử thì bỏ qua. Trả true khi vừa bắt đầu */
export async function startProfessionalTrial(tx: Db, userId: string, now: Date) {
  const state = await findState(tx, userId);
  if (state?.trialStartsAt) return false;
  const { trialDays } = await professionalConfig(tx);
  const trialEndsAt = new Date(now.getTime() + trialDays * 24 * 60 * 60 * 1000);
  await tx.professionalSubscription.upsert({
    where: { userId },
    create: { userId, trialStartsAt: now, trialEndsAt },
    update: { trialStartsAt: now, trialEndsAt },
  });
  return true;
}

function assertMonths(months: number, minMonths: number) {
  if (!Number.isInteger(months) || months < minMonths || months > PROFESSIONAL_MAX_MONTHS) {
    throw new AppError(400, 'INVALID_PROFESSIONAL_MONTHS',
      `Trả trước tối thiểu ${minMonths} tháng, tối đa ${PROFESSIONAL_MAX_MONTHS} tháng.`, 'months', { minMonths, maxMonths: PROFESSIONAL_MAX_MONTHS });
  }
}

async function quote(tx: Db, userId: string, months: number, now: Date) {
  const config = await professionalConfig(tx);
  assertMonths(months, config.minMonths);
  const state = await findState(tx, userId);
  return { config, state, months, amount: professionalAmount(config.monthlyPrice, months), ...professionalPeriod(state, months, now) };
}

/**
 * Trang Shop Professional: trạng thái, cấu hình (giá tháng, số tháng tối thiểu, ngày dùng thử, % giảm gói Business)
 * và báo giá mặc định cho số tháng tối thiểu
 */
export function getMyProfessional(userId: string) {
  return transaction(async (tx) => {
    const now = new Date();
    const [current, config, wallet] = await Promise.all([professionalOf(tx, userId, now), professionalConfig(tx), availableCredits(tx, userId)]);
    const { startsAt, endsAt, amount } = await quote(tx, userId, config.minMonths, now);
    return {
      ...current,
      config: {
        monthlyPrice: config.monthlyPrice, minMonths: config.minMonths, maxMonths: PROFESSIONAL_MAX_MONTHS,
        trialDays: config.trialDays, businessDiscountPercent: config.businessDiscountPercent,
        posterActiveLimit: config.posterActiveLimit, posterMonthlyLimit: config.posterMonthlyLimit,
      },
      quote: { months: config.minMonths, amount, startsAt, endsAt },
      available: wallet,
    };
  });
}

/** Báo giá trả trước [months] tháng: { months, amount (xu), startsAt, endsAt, available } */
export function getProfessionalQuote(userId: string, months: number) {
  return transaction(async (tx) => {
    const now = new Date();
    const { amount, startsAt, endsAt } = await quote(tx, userId, months, now);
    return { months, amount, startsAt, endsAt, available: await availableCredits(tx, userId) };
  });
}

/**
 * Trả trước Shop Professional [months] tháng bằng xu, có hiệu lực ngay. Cần shop đã duyệt.
 * Lỗi 409 SHOP_NOT_APPROVED | NOT_ENOUGH_CREDITS, 400 INVALID_PROFESSIONAL_MONTHS
 */
export async function subscribeProfessional(userId: string, months: number) {
  const result = await withQuotaTransaction(async (tx) => {
    const now = new Date();
    if (!await hasApprovedShop(tx, userId)) {
      throw new AppError(409, 'SHOP_NOT_APPROVED', 'Hồ sơ cửa hàng cần được duyệt trước khi trả phí Shop Professional.');
    }
    const { config, amount, startsAt, endsAt } = await quote(tx, userId, months, now);
    await spendCredits(tx, { userId, amount, note: `Shop Professional ${months} tháng` });
    await tx.professionalSubscription.upsert({
      where: { userId }, create: { userId, paidUntil: endsAt }, update: { paidUntil: endsAt },
    });
    const order = await tx.professionalOrder.create({
      data: { userId, months, monthlyPrice: config.monthlyPrice, amount, startsAt, endsAt, status: 'CONFIRMED', decidedAt: now },
    });
    return { orderId: order.id, months, amount, startsAt, endsAt };
  });
  await emit('plan.activated', { userId, packageId: 'professional', planName: 'Shop Professional', endsAt: result.endsAt, mode: 'ORDER' });
  return result;
}
