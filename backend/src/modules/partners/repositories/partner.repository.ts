import { Prisma } from '@prisma/client';
import { prisma } from '../../../lib/prisma.js';
import { listingSelect, type ListingRecord } from '../../listings/listing.dto.js';
import { visible } from '../../listings/repositories/listing.repository.js';
import { partnerCardSelect } from '../partner.dto.js';
import { partnerWhere } from '../seller-badges.js';

/** Đối tác đang hiệu lực (trừ [exceptId]) */
export const findPartners = (now: Date, where: Prisma.UserWhereInput = {}) =>
  prisma.user.findMany({ where: { AND: [partnerWhere(now), where] }, select: partnerCardSelect });

/** Tin đang bán của các Đối tác đang hiệu lực */
export const partnerListing = (now: Date) => ({ ...visible, owner: partnerWhere(now) }) satisfies Prisma.ListingWhereInput;

/** Số tin đang bán theo người bán */
export async function countListingsByOwner(ownerIds: string[]) {
  if (!ownerIds.length) return new Map<string, number>();
  const rows = await prisma.listing.groupBy({ by: ['ownerId'], where: { ...visible, ownerId: { in: ownerIds } }, _count: true });
  return new Map(rows.map((row) => [row.ownerId, row._count]));
}

/** Người bán (trong [ownerIds]) mà [userId] đang theo dõi */
export async function findFollowedIds(userId: string | undefined, ownerIds: string[]) {
  if (!userId || !ownerIds.length) return new Set<string>();
  const rows = await prisma.userFollow.findMany({ where: { followerId: userId, followingId: { in: ownerIds } }, select: { followingId: true } });
  return new Set(rows.map((row) => row.followingId));
}

const newestFirst = [{ publishedAt: 'desc' }, { id: 'desc' }] satisfies Prisma.ListingOrderByWithRelationInput[];

export const findListings = (where: Prisma.ListingWhereInput, take: number, skip = 0) =>
  prisma.listing.findMany({ where, select: listingSelect, take, skip, orderBy: newestFirst });

export const countListings = (where: Prisma.ListingWhereInput) => prisma.listing.count({ where });

/**
 * [perOwner] tin đang bán mới nhất của từng người bán trong [ownerIds], gom theo người bán (thứ tự như findListings).
 * Một câu SQL chọn id rồi một lần đọc tin, thay cho mỗi người bán một lần findListings.
 */
export async function findLatestByOwners(ownerIds: string[], perOwner: number) {
  const byOwner = new Map<string, ListingRecord[]>(ownerIds.map((id) => [id, []]));
  if (!ownerIds.length) return byOwner;
  // Cùng điều kiện với `visible` và cùng thứ tự với `newestFirst`
  const ranked = await prisma.$queryRaw<{ id: string }[]>`
    SELECT id FROM (
      SELECT l.id, ROW_NUMBER() OVER (PARTITION BY l."ownerId" ORDER BY l."publishedAt" DESC, l.id DESC) AS n
      FROM "Listing" l JOIN "User" u ON u.id = l."ownerId" AND u.status = 'ACTIVE'
      WHERE l.status = 'AVAILABLE' AND l."ownerId" IN (${Prisma.join(ownerIds)})
    ) ranked
    WHERE n <= ${perOwner}`;
  const listings = await prisma.listing.findMany({
    where: { id: { in: ranked.map((row) => row.id) } }, select: listingSelect, orderBy: newestFirst,
  });
  for (const listing of listings) byOwner.get(listing.ownerId)?.push(listing);
  return byOwner;
}

/** Danh mục có ít nhất một tin đang bán của Đối tác */
export async function findPartnerCategories(now: Date) {
  const rows = await prisma.listing.groupBy({ by: ['categoryId'], where: partnerListing(now) });
  const ids = rows.map((row) => row.categoryId).filter((id): id is string => Boolean(id));
  return prisma.category.findMany({ where: { id: { in: ids }, active: true }, orderBy: { id: 'asc' } });
}
