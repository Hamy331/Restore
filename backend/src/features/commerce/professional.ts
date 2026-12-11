/**
 * Người bán Professional (chính sách người bán, mục 1.1). Phần tính toán thuần để test được.
 *
 * - Người bán tự chuyển sang Professional: đồng ý hợp đồng rồi trả trước từ [minMonths] tới 12 tháng
 *   (1 tháng = 30 ngày) bằng xu, có hiệu lực ngay, không dùng thử, không cần duyệt hồ sơ.
 * - Gia hạn nối tiếp sau hạn đã trả, không mất ngày nào.
 * - Hết hạn mà không gia hạn thì trở về Cá nhân (ẩn nhãn, ảnh bìa; gói Business giữ tới hạn riêng).
 */

import { VND_PER_CREDIT } from './seller-pricing.js';

export const PROFESSIONAL_MONTH_MS = 30 * 24 * 60 * 60 * 1000;
/** Số tháng tối đa trả trước một lần */
export const PROFESSIONAL_MAX_MONTHS = 12;

/** Phiên bản hợp đồng Professional hiện hành; đổi nội dung hợp đồng ở app thì tăng số này ở cả hai bên */
export const PROFESSIONAL_TERMS_VERSION = '2026-12-professional';

export type ProfessionalState = { paidUntil: Date | null } | null;

/** Trạng thái Professional: ACTIVE (còn hạn), EXPIRED (đã hết), NONE (chưa từng trả phí) */
export function professionalStatus(state: ProfessionalState, now: Date) {
  const paidUntil = state?.paidUntil ?? null;
  const active = !!paidUntil && paidUntil.getTime() > now.getTime();
  const status = active ? 'ACTIVE' : paidUntil ? 'EXPIRED' : 'NONE';
  return { status, active, endsAt: active ? paidUntil : null } as const;
}

/** Kỳ trả phí [months] tháng: bắt đầu sau hạn đã trả (nếu còn), hoặc từ bây giờ */
export function professionalPeriod(state: ProfessionalState, months: number, now: Date) {
  const starts = Math.max(now.getTime(), state?.paidUntil?.getTime() ?? 0);
  return { startsAt: new Date(starts), endsAt: new Date(starts + months * PROFESSIONAL_MONTH_MS) };
}

/** Giá xu cho [months] tháng theo giá tháng VND (1 xu = 1 đ), làm tròn lên */
export const professionalAmount = (monthlyPriceVnd: number, months: number) => Math.ceil((monthlyPriceVnd * months) / VND_PER_CREDIT);
