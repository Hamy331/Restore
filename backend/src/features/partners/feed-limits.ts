/**
 * Số bài Bảng tin (ảnh hoặc video) được đăng mỗi ngày theo giờ Việt Nam: Cá nhân 1, Professional và Đối tác 3.
 * Admin không giới hạn.
 */
export const FEED_POSTS_PER_DAY = { personal: 1, professional: 3 } as const;

export const feedPostLimit = (isProfessional: boolean) =>
  isProfessional ? FEED_POSTS_PER_DAY.professional : FEED_POSTS_PER_DAY.personal;

/** Giờ Việt Nam (UTC+7) */
const VN_OFFSET_MS = 7 * 60 * 60 * 1000;

/** Đầu ngày (00:00 giờ Việt Nam) chứa [now] */
export function vnDayStart(now: Date) {
  const local = new Date(now.getTime() + VN_OFFSET_MS);
  return new Date(Date.UTC(local.getUTCFullYear(), local.getUTCMonth(), local.getUTCDate()) - VN_OFFSET_MS);
}
