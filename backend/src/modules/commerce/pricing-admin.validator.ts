import { ServiceCode } from '@prisma/client';
import { z } from 'zod';
import { AppError } from '../../common/errors/app-error.js';
import { boolean, choice, integer, object, text } from '../../common/validation/admin-input.js';
import { discount, vndPrice } from './commerce.validator.js';

/* Đầu vào API quản trị giá bán (/admin/professional-config, /admin/service-prices, /admin/pricing-categories, /admin/quota-groups) */

const SERVICE_CODES = Object.values(ServiceCode);
/** Mã nhóm (nhóm ngành, nhóm hạn mức, danh mục): chữ thường, số, gạch ngang */
const SLUG = /^[a-z0-9][a-z0-9-]{0,63}$/;

const slug = (value: unknown, name: string) => {
  const id = text(value, name, 1, 64);
  if (!SLUG.test(id)) throw new AppError(400, 'INVALID_ADMIN_INPUT', `${name}: chỉ dùng chữ thường, số và dấu gạch ngang.`, name);
  return id;
};

/**
 * Body PUT /admin/professional-config: { monthlyPrice, minMonths, businessDiscountPercent, posterActiveLimit?, posterMonthlyLimit?,
 *   posterHomeSlots?, posterPrice3d?, posterPrice7d?, posterPrice14d? (xu) }; trường tuỳ chọn không gửi thì giữ nguyên
 */
export const professionalConfigBody = z.unknown().transform((value) => {
  const body = object(value, ['monthlyPrice', 'minMonths', 'businessDiscountPercent', 'posterActiveLimit', 'posterMonthlyLimit',
    'posterHomeSlots', 'posterPrice3d', 'posterPrice7d', 'posterPrice14d']);
  // Trường không gửi thì không có trong kết quả (giữ nguyên giá trị đang lưu)
  const optional = <K extends string>(key: K, min: number, max: number) =>
    (body[key] === undefined ? {} : { [key]: integer(body[key], min, max) }) as Partial<Record<K, number>>;
  return {
    monthlyPrice: vndPrice(body.monthlyPrice, 'monthlyPrice'),
    minMonths: integer(body.minMonths, 1, 36),
    businessDiscountPercent: discount(body.businessDiscountPercent),
    ...optional('posterActiveLimit', 0, 2),
    ...optional('posterMonthlyLimit', 0, 4),
    ...optional('posterHomeSlots', 0, 5),
    ...optional('posterPrice3d', 0, 100000),
    ...optional('posterPrice7d', 0, 100000),
    ...optional('posterPrice14d', 0, 100000),
  };
});

/** Body PUT /admin/service-prices: { prices: [{ service, pricingGroupId, price, active }] } (tối đa 200 dòng) */
export const servicePricesBody = z.unknown().transform((value) => {
  const body = object(value, ['prices']);
  if (!Array.isArray(body.prices) || body.prices.length < 1 || body.prices.length > 200) {
    throw new AppError(400, 'INVALID_ADMIN_INPUT', 'Danh sách giá không hợp lệ.');
  }
  const seen = new Set<string>();
  return {
    prices: body.prices.map((row) => {
      const item = object(row, ['service', 'pricingGroupId', 'price', 'active']);
      const service = choice(item.service, SERVICE_CODES);
      const pricingGroupId = slug(item.pricingGroupId, 'pricingGroupId');
      const key = `${service}:${pricingGroupId}`;
      if (seen.has(key)) throw new AppError(400, 'INVALID_ADMIN_INPUT', 'Một dịch vụ chỉ có một giá cho mỗi nhóm ngành.');
      seen.add(key);
      return { service, pricingGroupId, price: vndPrice(item.price, 'price'), active: boolean(item.active) };
    }),
  };
});

/** Body PUT /admin/pricing-categories/:id: { pricingGroupId, displayDays, maxDisplayDays } */
export const pricingCategoryBody = z.unknown().transform((value) => {
  const body = object(value, ['pricingGroupId', 'displayDays', 'maxDisplayDays']);
  const displayDays = integer(body.displayDays, 1, 365);
  const maxDisplayDays = integer(body.maxDisplayDays, 1, 730);
  if (maxDisplayDays < displayDays) {
    throw new AppError(400, 'INVALID_ADMIN_INPUT', 'Số ngày tối đa phải lớn hơn hoặc bằng thời hạn cơ bản.', 'maxDisplayDays');
  }
  return { pricingGroupId: slug(body.pricingGroupId, 'pricingGroupId'), displayDays, maxDisplayDays };
});

/** Một danh mục con trong nhóm hạn mức; attributeKey/attributeValue rỗng = cả danh mục con */
function memberInput(row: unknown) {
  const item = object(row, ['subcategoryId', 'attributeKey', 'attributeValue']);
  const attributeKey = item.attributeKey === undefined || item.attributeKey === '' ? '' : text(item.attributeKey, 'attributeKey', 1, 64);
  const attributeValue = item.attributeValue === undefined || item.attributeValue === '' ? '' : text(item.attributeValue, 'attributeValue', 1, 64);
  if (!attributeKey !== !attributeValue) {
    throw new AppError(400, 'INVALID_ADMIN_INPUT', 'Thuộc tính cần đủ cả tên và giá trị, hoặc bỏ trống cả hai.');
  }
  return { subcategoryId: slug(item.subcategoryId, 'subcategoryId'), attributeKey, attributeValue };
}

/** Body POST / PUT /admin/quota-groups: { id (chỉ khi tạo), name, baseLimit, cycleMonths: 1 | 3, sortOrder, members } */
function quotaGroupInput(value: unknown, withId: boolean) {
  const body = object(value, ['id', 'name', 'baseLimit', 'cycleMonths', 'sortOrder', 'members']);
  if (!Array.isArray(body.members) || body.members.length > 100) {
    throw new AppError(400, 'INVALID_ADMIN_INPUT', 'Danh sách danh mục con không hợp lệ.');
  }
  const members = body.members.map(memberInput);
  const keys = new Set(members.map((m) => `${m.subcategoryId}:${m.attributeKey}:${m.attributeValue}`));
  if (keys.size !== members.length) throw new AppError(400, 'INVALID_ADMIN_INPUT', 'Danh mục con bị lặp trong nhóm.');
  const cycleMonths = integer(body.cycleMonths, 1, 3);
  if (cycleMonths === 2) throw new AppError(400, 'INVALID_ADMIN_INPUT', 'Chu kỳ cấp lượt chỉ là 1 hoặc 3 tháng.', 'cycleMonths');
  return {
    ...(withId ? { id: slug(body.id, 'id') } : {}),
    name: text(body.name, 'name', 2, 200),
    baseLimit: integer(body.baseLimit, 0, 10000),
    cycleMonths,
    sortOrder: body.sortOrder === undefined ? 0 : integer(body.sortOrder, 0, 1000),
    members,
  };
}

export const quotaGroupCreateBody = z.unknown().transform((value) => quotaGroupInput(value, true) as QuotaGroupInput & { id: string });
export const quotaGroupUpdateBody = z.unknown().transform((value) => quotaGroupInput(value, false) as QuotaGroupInput);

export type QuotaGroupInput = {
  name: string; baseLimit: number; cycleMonths: number; sortOrder: number;
  members: { subcategoryId: string; attributeKey: string; attributeValue: string }[];
};
export type ProfessionalConfigInput = z.output<typeof professionalConfigBody>;
export type ServicePricesInput = z.output<typeof servicePricesBody>;
export type PricingCategoryInput = z.output<typeof pricingCategoryBody>;
