import type { Prisma } from '@prisma/client';
import { sellerBadges, sellerBadgeSelect } from './seller-badges.js';

/** Cột người bán cho thẻ Đối tác (mục Đối Tác RoundStore, theo dõi, gợi ý) */
export const partnerCardSelect = {
  id: true, fullName: true, username: true, avatarUrl: true, coverUrl: true, ratingAverage: true, ratingCount: true,
  ...sellerBadgeSelect,
  _count: { select: { followers: true } },
} as const satisfies Prisma.UserSelect;

export type PartnerCardRecord = Prisma.UserGetPayload<{ select: typeof partnerCardSelect }>;

/**
 * Thẻ Đối tác cho app: { id (id người dùng), fullName, username, avatarUrl, coverUrl, ratingAverage, ratingCount,
 *   followerCount, listingCount (tin đang bán), isFollowing, isProfessional, isPartner, partnerPolicy { warrantyMonths, returnDays },
 *   partnerSince }
 */
export function toPartnerCard(user: PartnerCardRecord, extra: { listingCount: number; isFollowing: boolean }, now: Date) {
  const { professionalSubscription: _sub, partnerApplication: _app, storeSubscription: _plan, _count, coverUrl, ...rest } = user;
  const badges = sellerBadges(user, now);
  return {
    ...rest, coverUrl: badges.isProfessional ? coverUrl : null, followerCount: _count.followers, ...extra, ...badges,
  };
}

export type PartnerCardDto = ReturnType<typeof toPartnerCard>;
