/**
 * Thời gian hiển thị tin (bảng giá người bán, gói Business và dịch vụ lẻ). Phần tính toán thuần, không đụng database.
 *
 * - Thời hạn hiển thị ban đầu theo gói Business (StorePackage.displayDays: Miễn phí 60, Basic 60, Growing 66, Pro 72 ngày),
 *   mọi chuyên mục, tính từ lúc tin bắt đầu hiển thị. Lúc đăng không mua thêm ngày.
 * - Gia hạn hiển thị: cộng đúng 15 hoặc 30 ngày cho tin hiện tại, giá theo nhóm ngành (ServicePrice DISPLAY_15D / DISPLAY_30D),
 *   giảm theo gói (serviceDiscountPercent), làm tròn lên, ít nhất 1 xu. Không giới hạn số lần gia hạn.
 */
import type { ServiceCode } from '@prisma/client';
import { serviceCredits } from '../commerce/seller-pricing.js';

/** Các mốc gia hạn hiển thị (ngày) và mã giá */
export const DISPLAY_PACKS = [{ days: 15, service: 'DISPLAY_15D' }, { days: 30, service: 'DISPLAY_30D' }] as const satisfies
  readonly { days: number; service: ServiceCode }[];
export type DisplayPackDays = (typeof DISPLAY_PACKS)[number]['days'];

export const isDisplayPack = (days: number): days is DisplayPackDays => DISPLAY_PACKS.some((pack) => pack.days === days);

/** Ngày hẹn bắt đầu xa nhất (tính từ hôm nay) */
export const MAX_START_DELAY_DAYS = 14;

/** Giá VND của một mốc gia hạn (null = chưa có giá) */
export type DayPrice = { days: number; vnd: number };

/** Giá xu của mốc [days] ngày sau ưu đãi gói; null khi chưa có giá */
export function extendCredits(days: number, prices: DayPrice[], discountPercent: number) {
  const price = prices.find((item) => item.days === days);
  return price && price.vnd > 0 ? serviceCredits(price.vnd, discountPercent) : null;
}

/**
 * Bảng mốc cho app: [{ days, vnd (giá niêm yết), credits (sau ưu đãi), discountPercent (ưu đãi gói) }],
 * bỏ mốc chưa có giá.
 */
export function displayPacks(prices: DayPrice[], discountPercent: number) {
  return DISPLAY_PACKS.flatMap(({ days }) => {
    const price = prices.find((item) => item.days === days);
    return price && price.vnd > 0 ? [{ days, vnd: price.vnd, credits: serviceCredits(price.vnd, discountPercent), discountPercent }] : [];
  });
}
