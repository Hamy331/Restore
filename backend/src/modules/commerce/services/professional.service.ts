import { AppError } from '../../../common/errors/app-error.js';
import { emit } from '../../../common/events/domain-events.js';
import { availableCredits, spendCredits } from '../../credits/credit.hold.js';
import { businessPaidUntil, partnerStatus } from '../../partners/seller-badges.js';
import {
  PROFESSIONAL_MAX_MONTHS, PROFESSIONAL_TERMS_VERSION, professionalAmount, professionalPeriod, professionalStatus,
} from '../professional.js';
import { transaction, type Db } from '../repositories/quota.repository.js';
import { withQuotaTransaction } from './quota.service.js';

/** Cấu hình người bán Professional; chưa có thì 503 (migration chưa chạy) */
export async function professionalConfig(tx: Db) {
  const config = await tx.professionalConfig.findUnique({ where: { id: 'default' } });
  if (!config) throw new AppError(503, 'PROFESSIONAL_CONFIG_UNAVAILABLE', 'Gói Professional chưa được cấu hình.');
  return { ...config, monthlyPrice: Number(config.monthlyPrice), posterHomeSlots: Math.min(5, config.posterHomeSlots),
    posterActiveLimit: Math.min(2, config.posterActiveLimit), posterMonthlyLimit: Math.min(4, config.posterMonthlyLimit) };
}

const findState = (tx: Db, userId: string) =>
  tx.professionalSubscription.findUnique({ where: { userId }, select: { paidUntil: true } });

/**
 * Quyền Professional của người dùng: active khi hạn trả phí còn.
 * Trả { status: NONE | ACTIVE | EXPIRED, active, endsAt, paidUntil }
 */
export async function professionalOf(tx: Db, userId: string, now: Date) {
  const state = await findState(tx, userId);
  return { ...professionalStatus(state, now), paidUntil: state?.paidUntil ?? null };
}

/** Quyền Professional còn hiệu lực, không thì 403 PROFESSIONAL_REQUIRED */
export async function assertProfessional(tx: Db, userId: string, now: Date, feature: string) {
  if ((await professionalOf(tx, userId, now)).active) return;
  throw new AppError(403, 'PROFESSIONAL_REQUIRED', `${feature} chỉ dành cho người bán Professional còn hạn.`);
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
 * Trang Professional: trạng thái, phiên bản hợp đồng, cấu hình (giá tháng, số tháng tối thiểu, % giảm gói Business)
 * và báo giá mặc định cho số tháng tối thiểu
 */
export function getMyProfessional(userId: string) {
  return transaction(async (tx) => {
    const now = new Date();
    const [current, config, wallet] = await Promise.all([professionalOf(tx, userId, now), professionalConfig(tx), availableCredits(tx, userId)]);
    const { startsAt, endsAt, amount } = await quote(tx, userId, config.minMonths, now);
    return {
      ...current,
      termsVersion: PROFESSIONAL_TERMS_VERSION,
      config: {
        monthlyPrice: config.monthlyPrice, minMonths: config.minMonths, maxMonths: PROFESSIONAL_MAX_MONTHS,
        businessDiscountPercent: config.businessDiscountPercent,
        partnerBusinessDiscountPercent: config.partnerBusinessDiscountPercent,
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
 * Trạng thái Đối tác của người dùng (seller-badges.partnerStatus): hồ sơ, hạn Professional và hạn gói Business trả phí.
 */
export async function partnerStateOf(tx: Db, userId: string, now: Date) {
  const user = await tx.user.findUnique({ where: { id: userId }, select: {
    professionalSubscription: { select: { paidUntil: true } },
    storeSubscription: { select: { endsAt: true, package: { select: { tier: true } } } },
    partnerApplication: { select: { status: true, approvedAt: true } },
  } });
  return partnerStatus(user?.partnerApplication, user?.professionalSubscription?.paidUntil, businessPaidUntil(user?.storeSubscription), now);
}

/**
 * Hồ sơ Đối tác đã duyệt mà thiếu Professional hoặc gói Business quá PARTNER_GRACE_DAYS ngày thì mất tư cách Đối tác (EXPIRED):
 * mua lại xong phải gửi lại giấy phép. Gọi trước khi trả phí Professional / gói Business.
 */
export async function expireLapsedPartner(tx: Db, userId: string, now: Date) {
  if ((await partnerStateOf(tx, userId, now)).state !== 'EXPIRED') return;
  await tx.partnerApplication.updateMany({ where: { userId, status: 'APPROVED' }, data: { status: 'EXPIRED' } });
}

/**
 * Chuyển sang / gia hạn Professional: đồng ý hợp đồng [termsVersion], trả trước [months] tháng bằng xu, có hiệu lực ngay.
 * Lỗi 409 NOT_ENOUGH_CREDITS, 400 INVALID_PROFESSIONAL_MONTHS
 */
export async function subscribeProfessional(userId: string, months: number, termsVersion: string) {
  const result = await withQuotaTransaction(async (tx) => {
    const now = new Date();
    const { config, state, amount, startsAt, endsAt } = await quote(tx, userId, months, now);
    await expireLapsedPartner(tx, userId, now);
    await spendCredits(tx, { userId, amount, note: `Professional ${months} tháng` });
    const terms = { termsVersion, termsAcceptedAt: now };
    await tx.professionalSubscription.upsert({
      where: { userId }, create: { userId, paidUntil: endsAt, ...terms }, update: { paidUntil: endsAt, ...terms },
    });
    const order = await tx.professionalOrder.create({
      data: { userId, months, monthlyPrice: config.monthlyPrice, amount, startsAt, endsAt, status: 'CONFIRMED', decidedAt: now },
    });
    return { orderId: order.id, months, amount, startsAt, endsAt };
  });
  await emit('plan.activated', { userId, packageId: 'professional', planName: 'Professional', endsAt: result.endsAt, mode: 'ORDER' });
  return result;
}
