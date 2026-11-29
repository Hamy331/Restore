import { Prisma } from '@prisma/client';
import { prisma } from '../../../lib/prisma.js';
import { shopDisplayName } from '../../shops/shop-name.js';

export const profileSelect = {
  id: true, fullName: true, username: true, avatarUrl: true, bio: true, status: true,
  ratingAverage: true, ratingCount: true, createdAt: true, lastActiveAt: true, phoneVerifiedAt: true,
  _count: { select: { followers: true, following: true } },
} satisfies Prisma.UserSelect;

/** Số shop uy tín [id] đang theo dõi (theo dõi shop = theo dõi chủ shop, nên nằm trong số "đang theo dõi") */
export const countFollowedShops = (id: string) =>
  prisma.userFollow.count({
    where: { followerId: id, following: { status: 'ACTIVE', shop: { is: { verificationType: { not: null } } } } },
  });


export const findProfile = (id: string) =>
  prisma.user.findUnique({ where: { id }, select: profileSelect });

export async function findStorefront(id: string, viewerId: string) {
  const [user, counts] = await Promise.all([
    prisma.user.findFirst({
      where: { id, status: 'ACTIVE' },
      select: {
        ...profileSelect,
        followers: { where: { followerId: viewerId }, select: { followerId: true } },
        phone: true,
        storeSubscription: { select: { startsAt: true, endsAt: true, package: { select: { tier: true } } } },
        shop: { select: {
          id: true, name: true, address: true, logoUrl: true, coverUrl: true, description: true,
          verificationType: true, status: true, openingHours: true,
          contactPhone: true, businessEmail: true, website: true,
        } },
      },
    }),
    prisma.listing.groupBy({ by: ['status'], where: { ownerId: id, status: { in: ['AVAILABLE', 'SOLD'] } }, _count: true }),
  ]);
  if (!user) return null;
  const count = (status: 'AVAILABLE' | 'SOLD') => counts.find(row => row.status === status)?._count ?? 0;
  const now = new Date();
  const sub = user.storeSubscription;
  const tier = sub && sub.startsAt <= now && now < sub.endsAt ? sub.package.tier : 'PERSONAL';
  const shop = user.shop;
  // Cửa hàng (Đối tác) hiện lên trang cá nhân khi đã duyệt hoặc đã xác minh, không phụ thuộc gói tài khoản
  const branding = shop && (shop.verificationType || shop.status === 'APPROVED') ? {
    id: shop.id, name: shopDisplayName(shop.name, user.fullName), address: shop.address, logoUrl: shop.logoUrl,
    coverUrl: shop.coverUrl, description: shop.description, verified: !!shop.verificationType,
    verificationType: shop.verificationType, openingHours: shop.openingHours,
    businessEmail: shop.businessEmail, website: shop.website,
    // Theo dõi shop = theo dõi chủ shop: dùng chung số người theo dõi và trạng thái của chủ shop
    followerCount: user._count.followers, isFollowing: user.followers.length > 0,
  } : null;
  const listingCount = count('AVAILABLE');
  return { user, storefront: { tier, shop: branding, listingCount, soldCount: count('SOLD'),
    // Shop có số liên hệ riêng thì luôn hiện; không thì số của chủ shop khi đang có tin bán
    phone: branding && shop?.contactPhone ? shop.contactPhone : listingCount > 0 ? user.phone : null } };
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
  prisma.user.update({ where: { id }, data, select: { ...profileSelect, email: true, phone: true } });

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
