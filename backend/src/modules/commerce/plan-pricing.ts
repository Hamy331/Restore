/**
 * Giá mua / gia hạn / nâng cấp gói Business bằng xu (chính sách người bán, mục 2). Phần tính toán thuần để test được.
 *
 * - Giá gói lưu bằng VND (StorePackage.monthlyPrice / yearlyPrice), trả bằng xu: 1 xu = 1 đ, làm tròn lên.
 * - Kỳ tháng 30 ngày, kỳ năm 365 ngày (12 tháng, giá bằng 10 tháng theo cấu hình).
 * - Giảm [discountPercent] theo hạng người bán (Professional 7%, Đối tác 10% theo ProfessionalConfig) trên giá đồng rồi mới đổi xu.
 * - Mua mới: trả đủ giá, dùng một kỳ từ hôm nay.
 * - Gia hạn đúng gói đang dùng (tháng hoặc năm): trả đủ giá, cộng một kỳ nối tiếp ngày hết hạn cũ.
 * - Nâng gói giữa kỳ: có hiệu lực ngay, trừ phần giá trị còn lại của gói cũ theo thời gian còn lại của kỳ đã mua,
 *   kỳ mới tính từ hôm nay.
 * - Hạ gói khi gói cao hơn còn hạn: không cho, đợi gói hiện tại hết hạn.
 */

import { VND_PER_CREDIT } from './seller-pricing.js';

export { VND_PER_CREDIT };
const DAY_MS = 24 * 60 * 60 * 1000;
export const PLAN_PERIOD_MS = 30 * DAY_MS;
export const YEAR_PERIOD_MS = 365 * DAY_MS;


/** Độ dài một kỳ gói */
export const periodMs = (months: number) => (months === 12 ? YEAR_PERIOD_MS : PLAN_PERIOD_MS);

/** Giá gói theo xu từ giá VND, sau khi giảm [discountPercent] */
export const planPriceCredits = (price: { toString(): string } | number, discountPercent = 0) =>
  Math.ceil((Number(price.toString()) * (100 - Math.min(100, Math.max(0, discountPercent)))) / (100 * VND_PER_CREDIT));

export type PlanRef = { packageId: string; priorityLevel: number; priceCredits: number; periodMonths: number };
export type CurrentPlan = PlanRef & { endsAt: Date };
export type PlanMode = 'NEW' | 'RENEW' | 'UPGRADE';
export type PlanQuote = { mode: PlanMode; price: number; credit: number; amount: number; periodMonths: number; endsAt: Date };

/** Báo giá đổi sang gói [target]; null khi là hạ gói lúc gói hiện tại còn hạn */
export function quotePlan(target: PlanRef, current: CurrentPlan | null, now: Date): PlanQuote | null {
  const price = target.priceCredits;
  const length = periodMs(target.periodMonths);
  const base = { price, periodMonths: target.periodMonths };
  const active = current && current.endsAt.getTime() > now.getTime() ? current : null;
  if (!active) return { mode: 'NEW', ...base, credit: 0, amount: price, endsAt: new Date(now.getTime() + length) };
  if (active.packageId === target.packageId) {
    return { mode: 'RENEW', ...base, credit: 0, amount: price, endsAt: new Date(active.endsAt.getTime() + length) };
  }
  if (target.priorityLevel <= active.priorityLevel) return null;
  const left = Math.min(1, (active.endsAt.getTime() - now.getTime()) / periodMs(active.periodMonths));
  const credit = Math.min(price, Math.floor(active.priceCredits * left));
  return { mode: 'UPGRADE', ...base, credit, amount: price - credit, endsAt: new Date(now.getTime() + length) };
}
