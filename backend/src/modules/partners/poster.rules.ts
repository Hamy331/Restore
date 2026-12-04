import type { PosterRejectReason } from '@prisma/client';

/**
 * Luật poster quảng cáo của Đối tác:
 * - Thuê theo gói 3 / 7 / 14 ngày, giá xu theo ProfessionalConfig (mặc định 150 / 315 / 560 xu).
 * - Bắt đầu chạy trong vòng 14 ngày tới; ngày kết thúc không được quá hạn Professional.
 * - Mỗi Đối tác tối đa posterActiveLimit poster giữ chỗ cùng lúc, posterMonthlyLimit lần gửi mỗi tháng.
 * - Trang chủ có posterHomeSlots chỗ (mặc định 5): poster chờ duyệt hoặc đã duyệt giữ chỗ trong khung chạy của mình,
 *   ai gửi trước giữ chỗ trước.
 * - Gửi là giữ xu; duyệt thì tiêu xu; từ chối hoặc hủy trước ngày chạy thì hoàn xu; tự dừng khi đang chạy thì không hoàn.
 * - Bị từ chối 3 lần trong 30 ngày thì khóa gửi 7 ngày tính từ lần từ chối gần nhất.
 */
export const POSTER_RULES = {
  packages: [3, 7, 14],
  maxLeadDays: 14,
  rejectWindowDays: 30,
  rejectsBeforeCooldown: 3,
  cooldownDays: 7,
} as const;

export type PosterPackageDays = (typeof POSTER_RULES.packages)[number];

export const REJECT_REASONS = ['WRONG_SIZE', 'MISLEADING_PRICE', 'BRAND_MISUSE', 'PROHIBITED', 'TOO_MUCH_TEXT', 'OTHER'] as const satisfies readonly PosterRejectReason[];

export const DAY = 86_400_000;

/** Giá xu của gói [days] theo cấu hình */
export function posterPrice(config: { posterPrice3d: number; posterPrice7d: number; posterPrice14d: number }, days: PosterPackageDays) {
  return days === 3 ? config.posterPrice3d : days === 7 ? config.posterPrice7d : config.posterPrice14d;
}

/** Trạng thái hiển thị cho app: chờ duyệt, đã lên lịch, đang chạy, đã kết thúc, bị từ chối, đã dừng */
type PosterState = 'PENDING' | 'SCHEDULED' | 'RUNNING' | 'ENDED' | 'REJECTED' | 'STOPPED';

export function posterState(poster: { status: string; startsAt: Date; endsAt: Date }, now: Date): PosterState {
  const ended = poster.endsAt <= now;
  switch (poster.status) {
    case 'PENDING': return ended ? 'ENDED' : 'PENDING';
    case 'REJECTED': return 'REJECTED';
    case 'STOPPED': return 'STOPPED';
    default:
      if (ended) return 'ENDED';
      return poster.startsAt > now ? 'SCHEDULED' : 'RUNNING';
  }
}

/**
 * Hạn khóa gửi poster: [rejections] là thời điểm bị từ chối (mới nhất trước) trong 30 ngày gần đây.
 * Đủ 3 lần thì khóa tới lần gần nhất + 7 ngày; hết khóa hoặc chưa đủ thì null.
 */
export function cooldownUntil(rejections: Date[], now: Date): Date | null {
  if (rejections.length < POSTER_RULES.rejectsBeforeCooldown) return null;
  const until = new Date(rejections[0].getTime() + POSTER_RULES.cooldownDays * DAY);
  return until > now ? until : null;
}

type Range = { startsAt: Date; endsAt: Date };

/** Số poster chạy cùng lúc nhiều nhất trong khung [from, to) (các poster đang giữ chỗ [taken]) */
export function peakOverlap(taken: Range[], from: Date, to: Date) {
  const inside = taken.filter((item) => item.startsAt < to && item.endsAt > from);
  const points = [from.getTime(), ...inside.map((item) => item.startsAt.getTime()).filter((time) => time > from.getTime())];
  return points.reduce((peak, time) => Math.max(peak,
    inside.filter((item) => item.startsAt.getTime() <= time && item.endsAt.getTime() > time).length), 0);
}

/**
 * Ngày bắt đầu sớm nhất (từ [from], trước [latest]) mà khung [days] ngày còn chỗ trong [slots] chỗ.
 * Chỉ thử [from] và các mốc poster khác kết thúc (lúc nhả chỗ). Không có thì null.
 */
export function nextFreeStart(taken: Range[], from: Date, days: number, slots: number, latest: Date): Date | null {
  if (slots <= 0) return null;
  const candidates = [from.getTime(), ...taken.map((item) => item.endsAt.getTime()).filter((time) => time > from.getTime())]
    .filter((time) => time <= latest.getTime())
    .sort((a, b) => a - b);
  for (const time of candidates) {
    const start = new Date(time);
    if (peakOverlap(taken, start, new Date(time + days * DAY)) < slots) return start;
  }
  return null;
}
