import { PromotionKind } from '@prisma/client';
import { z } from 'zod';
import { AppError } from '../../common/errors/app-error.js';
import { boolean, choice, integer, object, page, text } from '../../common/validation/admin-input.js';
import { paymentClient } from '../credits/credit.vnpay.js';
import { PLAN_PERIODS } from './commerce.type.js';
import { PROFESSIONAL_TERMS_VERSION } from './professional.js';

/* ---------- Gói cửa hàng ---------- */

/** Kỳ mua 1 | 12 (tháng), không gửi thì 1; chuỗi "12" từ query cũng nhận */
function periodMonths(value: unknown) {
  if (value === undefined || value === null || value === '') return 1;
  const months = Number(value);
  if (!(PLAN_PERIODS as readonly number[]).includes(months)) {
    throw new AppError(400, 'INVALID_PLAN_PERIOD', 'Kỳ gói chỉ là 1 tháng hoặc 12 tháng.', 'periodMonths');
  }
  return months as (typeof PLAN_PERIODS)[number];
}

/** Gói Business: { packageId, periodMonths? }. categoryId của app cũ được bỏ qua (gói áp dụng mọi ngành) */
function planBody(body: unknown) {
  const { packageId, periodMonths: period } = (body ?? {}) as Record<string, unknown>;
  if (typeof packageId !== 'string' || !packageId || packageId.length > 100) {
    throw new AppError(400, 'INVALID_STORE_ORDER', 'Gói không hợp lệ.');
  }
  return { packageId, periodMonths: periodMonths(period) };
}

/** Body POST /stores/orders: { packageId, periodMonths? } */
export const storeOrderBody = z.unknown().transform(planBody);

/**
 * Body POST /stores/subscribe(/vnpay): { packageId, periodMonths?, autoRenew?, client? } (autoRenew mặc định bật;
 * client app | web chỉ dùng khi trả qua VNPAY)
 */
export const subscribeBody = z.unknown().transform((body) => {
  const { autoRenew, client } = (body ?? {}) as Record<string, unknown>;
  if (autoRenew !== undefined && typeof autoRenew !== 'boolean') {
    throw new AppError(400, 'INVALID_AUTO_RENEW', 'Tự gia hạn không hợp lệ.', 'autoRenew');
  }
  return { ...planBody(body), autoRenew: autoRenew ?? true, client: paymentClient(client) };
});

/** Body PUT /stores/me/renewal: { autoRenew, packageId?, periodMonths? } */
export const renewalBody = z.unknown().transform((body) => {
  const { autoRenew, packageId, periodMonths: period } = (body ?? {}) as Record<string, unknown>;
  if (typeof autoRenew !== 'boolean') throw new AppError(400, 'INVALID_AUTO_RENEW', 'Tự gia hạn không hợp lệ.', 'autoRenew');
  if (packageId !== undefined && (typeof packageId !== 'string' || !packageId || packageId.length > 100)) {
    throw new AppError(400, 'INVALID_STORE_ORDER', 'Gói không hợp lệ.', 'packageId');
  }
  return { autoRenew, packageId: packageId as string | undefined, periodMonths: period === undefined ? undefined : periodMonths(period) };
});

/** Query GET /stores/quote: { packageId, periodMonths? } */
export const quoteQuery = z.record(z.string(), z.unknown()).transform(planBody);

/** Số tháng trả trước Professional (kiểm tra tối thiểu / tối đa ở service theo cấu hình) */
function professionalMonths(value: unknown) {
  const months = Number(value);
  if (!Number.isInteger(months) || months < 1 || months > 12) {
    throw new AppError(400, 'INVALID_PROFESSIONAL_MONTHS', 'Số tháng không hợp lệ.', 'months');
  }
  return months;
}

/** Body POST /stores/professional/subscribe: { months, termsVersion (hợp đồng Professional hiện hành) } */
export const professionalBody = z.unknown().transform((raw) => {
  const body = (raw ?? {}) as { months?: unknown; termsVersion?: unknown };
  if (body.termsVersion !== PROFESSIONAL_TERMS_VERSION) {
    throw new AppError(400, 'TERMS_NOT_ACCEPTED', 'Bạn cần đồng ý hợp đồng người bán Professional hiện hành.', 'termsVersion');
  }
  return { months: professionalMonths(body.months), termsVersion: PROFESSIONAL_TERMS_VERSION };
});

/** Query GET /stores/professional/quote: { months } */
export const professionalQuery = z.record(z.string(), z.unknown()).transform((query) => ({ months: professionalMonths(query.months) }));

/* ---------- Gói đẩy tin ---------- */

/** Gói đẩy tin: BUMP có priority 0, FEATURED có priority 1-10; thời lượng 1-30 ngày; giá chuỗi số VND */
export function promotionPackageInput(value: unknown) {
  if (!value || typeof value !== 'object' || Array.isArray(value)) {
    throw new AppError(400, 'INVALID_PROMOTION_PACKAGE', 'Dữ liệu gói quảng cáo không hợp lệ.');
  }
  const body = value as Record<string, unknown>;
  const name = typeof body.name === 'string' ? body.name.trim() : '';
  const { kind, durationDays, priority, price, active } = body;
  if (name.length < 3 || name.length > 80 ||
      !Object.values(PromotionKind).includes(kind as PromotionKind) ||
      !Number.isInteger(durationDays) || (durationDays as number) < 1 || (durationDays as number) > 30 ||
      !Number.isInteger(priority) || (priority as number) < 0 || (priority as number) > 10 ||
      (kind === PromotionKind.BUMP && priority !== 0) ||
      (kind === PromotionKind.FEATURED && (priority as number) < 1) ||
      typeof price !== 'string' || !/^[1-9]\d{0,11}$/.test(price) || typeof active !== 'boolean') {
    throw new AppError(400, 'INVALID_PROMOTION_PACKAGE', 'Tên, loại, thời lượng, giá hoặc độ ưu tiên không hợp lệ.');
  }
  return { name, kind: kind as PromotionKind, durationDays: durationDays as number,
    priority: priority as number, price: price as string, active: active as boolean };
}

export const promotionPackageBody = z.unknown().transform(promotionPackageInput);

/* ---------- Chung ---------- */

/** Params `:id` (gói hoặc đơn) */
export const idParams = z.object({ id: z.string() });

/* ---------- Quản trị (/admin/store-*), lỗi INVALID_ADMIN_INPUT / INVALID_QUERY như API cũ ---------- */

/** Query danh sách đơn quản trị: page, status? (PENDING | CONFIRMED | REJECTED) */
export const adminOrderQuery = z.record(z.string(), z.unknown()).transform((query) => {
  const current = page(query.page);
  return { page: current, status: query.status ? choice(query.status, ['PENDING', 'CONFIRMED', 'REJECTED'] as const) : undefined };
});

/** Giá VND dạng chuỗi số nguyên, tối đa 12 chữ số */
export function vndPrice(value: unknown, name: string) {
  const price = text(value, name, 1, 12);
  if (!/^(0|[1-9]\d{0,11})$/.test(price)) throw new AppError(400, 'INVALID_PRICE', 'Giá không hợp lệ.', name);
  return price;
}

/** Phần trăm giảm giá 0-100 */
export const discount = (value: unknown) => integer(value, 0, 100);

const PACKAGE_KEYS = [
  'name', 'monthlyPrice', 'yearlyPrice', 'quotaMultiplierPercent', 'draftLimit', 'priorityLevel', 'serviceDiscountPercent',
  'displayDays', 'active',
];

/**
 * Body PUT /admin/store-packages/:id (gói Business). Bắt buộc: name, monthlyPrice, priorityLevel.
 * Trường không gửi thì giữ nguyên giá trị hiện tại.
 */
export const storePackageBody = z.unknown().transform((value) => {
  const body = object(value, PACKAGE_KEYS);
  const optional = <T>(key: string, read: (v: unknown) => T) => (body[key] === undefined ? {} : { [key]: read(body[key]) });
  return {
    name: text(body.name, 'name', 3, 80),
    monthlyPrice: vndPrice(body.monthlyPrice, 'monthlyPrice'),
    priorityLevel: integer(body.priorityLevel, 0, 10),
    ...optional('yearlyPrice', (v) => vndPrice(v, 'yearlyPrice')),
    ...optional('quotaMultiplierPercent', (v) => integer(v, 0, 1000)),
    ...optional('draftLimit', (v) => integer(v, 1, 1000)),
    ...optional('serviceDiscountPercent', discount),
    ...optional('displayDays', (v) => integer(v, 1, 365)),
    ...optional('active', boolean),
  } as {
    name: string; monthlyPrice: string; priorityLevel: number; yearlyPrice?: string; quotaMultiplierPercent?: number;
    draftLimit?: number; serviceDiscountPercent?: number; displayDays?: number; active?: boolean;
  };
});
