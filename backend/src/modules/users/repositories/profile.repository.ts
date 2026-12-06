import { profileAddressSelect } from '../profile-address.js';
import { Prisma } from '@prisma/client';
import { prisma } from '../../../lib/prisma.js';
import { listRunningPostersOf, partnerWhere, sellerBadges, sellerBadgeSelect } from '../../partners/index.js';

export const profileSelect = {
  id: true, fullName: true, username: true, avatarUrl: true, bio: true, status: true,
  ratingAverage: true, ratingCount: true, createdAt: true, lastActiveAt: true, phoneVerifiedAt: true,
  _count: { select: { followers: true, following: true } },
} satisfies Prisma.UserSelect;

/** Số Đối tác (đang hiệu lực) [id] đang theo dõi; cũng nằm trong số "đang theo dõi" */
export const countFollowedPartners = (id: string) =>
  prisma.userFollow.count({ where: { followerId: id, following: partnerWhere(new Date()) } });

export const findProfile = (id: string) =>
  prisma.user.findUnique({ where: { id }, select: profileSelect });

export async function findStorefront(id: string, viewerId: string) {
  const [user, counts] = await Promise.all([
    prisma.user.findFirst({
      where: { id, status: 'ACTIVE' },
      select: {
        ...profileSelect,
        followers: { where: { followerId: viewerId }, select: { followerId: true } },
        storeSubscription: { select: { startsAt: true, endsAt: true, package: { select: { tier: true } } } },
        coverUrl: true,
        ...sellerBadgeSelect,
      },
    }),
    prisma.listing.groupBy({ by: ['status'], where: { ownerId: id, status: { in: ['AVAILABLE', 'SOLD'] } }, _count: true }),
  ]);
  if (!user) return null;
  const count = (status: 'AVAILABLE' | 'SOLD') => counts.find(row => row.status === status)?._count ?? 0;
  const now = new Date();
  const sub = user.storeSubscription;
  const tier = sub && sub.startsAt <= now && now < sub.endsAt ? sub.package.tier : 'PERSONAL';
  const badges = sellerBadges(user, now);
  // Ảnh bìa và dải poster chỉ hiện khi đang là người bán Professional / Đối tác
  const posters = badges.isPartner ? await listRunningPostersOf(id, now) : [];
  return { user, storefront: {
    tier, ...badges, coverUrl: badges.isProfessional ? user.coverUrl : null, posters,
    listingCount: count('AVAILABLE'), soldCount: count('SOLD'),
  } };
}

export const findFollow = (id: string, viewerId: string) =>
  prisma.userFollow.findUnique({
    where: { followerId_followingId: { followerId: viewerId, followingId: id } },
  });

export const findFollows = (id: string, viewerId: string, kind: 'followers' | 'following', page: number, followPageSize: number) => {
  const where = kind === 'followers'
    ? { followingId: id, follower: { status: 'ACTIVE' as const } }
    : { followerId: id, following: { status: 'ACTIVE' as const } };
  const userSelect = {
    id: true, fullName: true, username: true, avatarUrl: true,
    followers: { where: { followerId: viewerId }, select: { followerId: true } },
  } as const;
  return prisma.$transaction([
    prisma.userFollow.findMany({
      where,
      orderBy: [{ createdAt: 'desc' }],
      skip: (page - 1) * followPageSize,
      take: followPageSize,
      select: { follower: { select: userSelect }, following: { select: userSelect } },
    }),
    prisma.userFollow.count({ where }),
  ]);
};

export const updateProfile = (id: string, data: Prisma.UserUpdateInput) =>
  prisma.user.update({ where: { id }, data, select: { ...profileSelect, email: true, phone: true, ...profileAddressSelect } });

export const touchPresence = (id: string) =>
  prisma.user.update({ where: { id }, data: { lastActiveAt: new Date() }, select: { lastActiveAt: true } });

export const findPeers = (id: string) =>
  prisma.conversationMember.findMany({
    where: { conversation: { members: { some: { userId: id } } }, userId: { not: id } },
    select: { userId: true }, distinct: ['userId'],
  });

export const findEditState = (id: string) =>
  prisma.user.findUnique({ where: { id }, select: { username: true, usernameChangedAt: true, phone: true } });

/** Tài khoản khác (đang hoạt động) đã xác minh số [phone] */
export const findOtherVerifiedPhone = (id: string, phone: string) =>
  prisma.user.findFirst({ where: { phone, phoneVerifiedAt: { not: null }, id: { not: id }, status: { not: 'BANNED' } }, select: { id: true } });

export const markPhoneVerified = (id: string, phone: string) =>
  prisma.user.update({ where: { id }, data: { phone, phoneVerifiedAt: new Date() }, select: { phone: true, phoneVerifiedAt: true } });

export const findTarget = (targetId: string) =>
  prisma.user.findUnique({ where: { id: targetId }, select: { id: true, status: true } });

export const upsertFollow = (selfId: string, targetId: string) =>
  prisma.userFollow.upsert({
    where: { followerId_followingId: { followerId: selfId, followingId: targetId } },
    create: { followerId: selfId, followingId: targetId }, update: {},
  });

export const deleteFollow = (selfId: string, targetId: string) =>
  prisma.userFollow.deleteMany({ where: { followerId: selfId, followingId: targetId } });

/** Id của người dùng đang hoạt động theo tên người dùng (không phân biệt hoa thường) */
export const findIdByUsername = (username: string) =>
  prisma.user.findFirst({
    where: { username: { equals: username, mode: 'insensitive' }, status: 'ACTIVE' },
    select: { id: true },
  });
