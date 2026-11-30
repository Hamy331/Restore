import type { ServiceCode } from '@prisma/client';
import { AppError } from '../../../common/errors/app-error.js';
import type { Db } from '../repositories/quota.repository.js';

/** Nhóm ngành mặc định khi chuyên mục chưa được gán */
export const DEFAULT_PRICING_GROUP = 'other';

export type PriceBook = {
  /** Nhóm ngành tính giá của chuyên mục */
  groupOf(categoryId: string | null | undefined): string;
  /** Giá niêm yết (VND) của dịch vụ cho tin thuộc chuyên mục; null khi admin chưa đặt hoặc đã tắt */
  vnd(categoryId: string | null | undefined, service: ServiceCode): number | null;
  /** Như vnd nhưng thiếu giá thì 503 SERVICE_PRICE_UNAVAILABLE */
  require(categoryId: string | null | undefined, service: ServiceCode): number;
};

/** Bảng giá dịch vụ theo nhóm ngành (ServicePrice) và nhóm của từng chuyên mục, đọc một lần cho mỗi thao tác */
export async function loadPriceBook(tx: Db): Promise<PriceBook> {
  const [prices, categories] = await Promise.all([
    tx.servicePrice.findMany({ where: { active: true }, select: { service: true, pricingGroupId: true, price: true } }),
    tx.category.findMany({ select: { id: true, pricingGroupId: true } }),
  ]);
  const groups = new Map(categories.map((item) => [item.id, item.pricingGroupId ?? DEFAULT_PRICING_GROUP]));
  const table = new Map(prices.map((item) => [`${item.pricingGroupId}:${item.service}`, Number(item.price)]));
  const groupOf = (categoryId: string | null | undefined) => (categoryId && groups.get(categoryId)) || DEFAULT_PRICING_GROUP;
  const vnd = (categoryId: string | null | undefined, service: ServiceCode) => table.get(`${groupOf(categoryId)}:${service}`) ?? null;
  return {
    groupOf,
    vnd,
    require(categoryId, service) {
      const price = vnd(categoryId, service);
      if (price === null) throw new AppError(503, 'SERVICE_PRICE_UNAVAILABLE', 'Dịch vụ tạm thời chưa có giá. Vui lòng thử lại sau.');
      return price;
    },
  };
}
