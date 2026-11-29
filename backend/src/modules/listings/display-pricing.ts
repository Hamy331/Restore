/**
 * Thời gian hiển thị tin (chính sách người bán, mục 3.2 và bảng giá gia hạn hiển thị).
 * Phần tính toán thuần, không đụng database, để test được.
 *
 * - Mỗi chuyên mục có thời hạn cơ bản (Category.displayDays) và số ngày tối đa (maxDisplayDays).
 * - Gói Business cộng thêm ngày theo StorePackage.freeDaysPercent (Growing 110%, Pro 120%), làm tròn xuống,
 *   không quá số ngày tối đa.
 * - Mua thêm ngày theo bảng giá của nhóm ngành (ServicePrice DISPLAY_30D, DISPLAY_60D). Mua đúng một mốc thì trả giá mốc;
 *   số ngày lẻ tính theo giá một ngày của mốc ngắn nhất. Giảm theo gói (extendDiscountPercent), làm tròn lên, ít nhất 1 xu.
 */

/** Giá VND của một mốc mua ngày hiển thị */
export type DayPrice = { days: number; vnd: number };
export type DisplayRule = { displayDays: number; maxDisplayDays: number; dayPrices: DayPrice[] };
export type PlanDisplay = { freeDaysPercent: number; extendDiscountPercent: number };

/** Ngày hẹn bắt đầu xa nhất (tính từ hôm nay) */
export const MAX_START_DELAY_DAYS = 14;
/** Số ngày mỗi lần tự gia hạn */
export const AUTO_EXTEND_DAYS = 30;

const percent = (value: number) => Math.min(100, Math.max(0, Math.round(value)));

/** Số ngày miễn phí của chuyên mục theo gói, làm tròn xuống, ít nhất 1, không quá thời gian tối đa */
export const freeDaysFor = (rule: Pick<DisplayRule, 'displayDays' | 'maxDisplayDays'>, plan: Pick<PlanDisplay, 'freeDaysPercent'>) =>
  Math.min(rule.maxDisplayDays, Math.max(1, Math.floor((rule.displayDays * plan.freeDaysPercent) / 100)));

const sortedPrices = (rule: Pick<DisplayRule, 'dayPrices'>) =>
  [...rule.dayPrices].filter((item) => item.days > 0 && item.vnd > 0).sort((a, b) => a.days - b.days);

/** Giá xu cho [days] ngày thêm (0 khi không thêm ngày hoặc chưa có bảng giá) */
export function extraDaysCredits(days: number, rule: Pick<DisplayRule, 'dayPrices'>, plan: Pick<PlanDisplay, 'extendDiscountPercent'>) {
  if (days <= 0) return 0;
  const prices = sortedPrices(rule);
  if (!prices.length) return 0;
  const keep = 100 - percent(plan.extendDiscountPercent);
  const exact = prices.find((item) => item.days === days);
  // Tính bằng số nguyên: giá VND x (100 - giảm) / (100 x 1.000); ngày lẻ nhân days / số ngày của mốc ngắn nhất
  const numerator = exact ? exact.vnd * keep : prices[0].vnd * days * keep;
  const denominator = exact ? 100_000 : prices[0].days * 100_000;
  return Math.max(1, Math.ceil(numerator / denominator));
}

/**
 * Mốc nên gợi ý thay cho [days] ngày lẻ: mốc nhỏ nhất dài hơn mà giá không cao hơn, và không vượt [maxDays].
 * Null khi [days] đã là một mốc hoặc không có mốc nào lợi hơn.
 */
export function suggestedPack(days: number, maxDays: number, rule: Pick<DisplayRule, 'dayPrices'>, plan: Pick<PlanDisplay, 'extendDiscountPercent'>) {
  const prices = sortedPrices(rule);
  if (days <= 0 || prices.some((item) => item.days === days)) return null;
  const price = extraDaysCredits(days, rule, plan);
  const better = prices.find((item) => item.days > days && item.days <= maxDays && extraDaysCredits(item.days, rule, plan) <= price);
  return better ? { days: better.days, credits: extraDaysCredits(better.days, rule, plan) } : null;
}

/** Báo giá khi đăng: số ngày chọn (mặc định = miễn phí), số ngày phải trả và giá */
export function postingDisplayQuote(chosenDays: number | null, rule: DisplayRule, plan: PlanDisplay) {
  const freeDays = freeDaysFor(rule, plan);
  const displayDays = chosenDays ?? freeDays;
  const paidDays = Math.max(0, displayDays - freeDays);
  return { freeDays, displayDays, paidDays, credits: extraDaysCredits(paidDays, rule, plan) };
}

/**
 * Bảng mốc tương thích app cũ: giá 30 ngày (xu) và % giảm của từng mốc.
 * Kèm giá VND gốc để app mới áp ưu đãi trước khi đổi sang xu, kể cả giá admin không tròn nghìn.
 */
export function legacyPacks(rule: Pick<DisplayRule, 'dayPrices'>) {
  const prices = sortedPrices(rule);
  if (!prices.length) return { dayPackCredits: 0, packs: [] as { days: number; discountPercent: number; vnd: number }[] };
  const perDay = prices[0].vnd / prices[0].days;
  return {
    dayPackCredits: Math.ceil((perDay * 30) / 1000),
    packs: prices.map((item) => ({ days: item.days, discountPercent: percent(100 - (item.vnd * 100) / (perDay * item.days)), vnd: item.vnd })),
  };
}
