/**
 * Shop Professional (chính sách người bán, mục 1.1). Phần tính toán thuần để test được.
 *
 * - Dùng thử [trialDays] ngày từ ngày hồ sơ cửa hàng được duyệt, mỗi tài khoản một lần.
 * - Sau dùng thử trả trước tối thiểu [minMonths] tháng (1 tháng = 30 ngày) theo giá tháng.
 *   Kỳ trả phí nối tiếp sau hạn dùng thử hoặc hạn đã trả, không mất ngày nào.
 * - Hết hạn mà không gia hạn thì trở về Personal (quyền Professional tắt, gói Business giữ tới hạn riêng).
 */

export const PROFESSIONAL_MONTH_MS = 30 * 24 * 60 * 60 * 1000;
/** Số tháng tối đa trả trước một lần */
export const PROFESSIONAL_MAX_MONTHS = 36;

export type ProfessionalState = { trialStartsAt: Date | null; trialEndsAt: Date | null; paidUntil: Date | null } | null;

const after = (date: Date | null | undefined, now: Date) => !!date && date.getTime() > now.getTime();

/** Trạng thái Professional: TRIAL (đang dùng thử), PAID (còn hạn trả phí), EXPIRED (đã hết), NONE (chưa từng có) */
export function professionalStatus(state: ProfessionalState, now: Date) {
  const trial = after(state?.trialEndsAt, now) && (!state!.trialStartsAt || state!.trialStartsAt.getTime() <= now.getTime());
  const paid = after(state?.paidUntil, now);
  const ends = [state?.trialEndsAt, state?.paidUntil].filter((date): date is Date => !!date && date.getTime() > now.getTime());
  const endsAt = ends.length ? new Date(Math.max(...ends.map((date) => date.getTime()))) : null;
  const status = paid && !trial ? 'PAID' : trial ? 'TRIAL' : state ? 'EXPIRED' : 'NONE';
  return { status, active: trial || paid, endsAt, trialUsed: !!state?.trialStartsAt } as const;
}

/** Kỳ trả phí [months] tháng: bắt đầu sau hạn dùng thử / hạn đã trả (cái nào muộn hơn), hoặc từ bây giờ */
export function professionalPeriod(state: ProfessionalState, months: number, now: Date) {
  const starts = Math.max(now.getTime(), state?.trialEndsAt?.getTime() ?? 0, state?.paidUntil?.getTime() ?? 0);
  return { startsAt: new Date(starts), endsAt: new Date(starts + months * PROFESSIONAL_MONTH_MS) };
}

/** Giá xu cho [months] tháng theo giá tháng VND (1 xu = 1.000 đ), làm tròn lên */
export const professionalAmount = (monthlyPriceVnd: number, months: number) => Math.ceil((monthlyPriceVnd * months) / 1000);
