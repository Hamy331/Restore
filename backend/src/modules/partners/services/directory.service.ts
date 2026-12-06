import { prisma } from '../../../lib/prisma.js';
import { toCategoryDto } from '../../catalog/catalog.dto.js';
import { toFeedItemDto, type ListingRecord } from '../../listings/listing.dto.js';
import { findFavoriteIds } from '../../listings/repositories/feed.repository.js';
import { visible } from '../../listings/repositories/listing.repository.js';
import { toPartnerCard, type PartnerCardDto, type PartnerCardRecord, partnerCardSelect } from '../partner.dto.js';
import * as partnerRepository from '../repositories/partner.repository.js';
import { partnerWhere } from '../seller-badges.js';
import { listRunningPosters } from './poster.service.js';

const DAY = 86_400_000;
/** Đối tác mới: được duyệt trong 180 ngày gần đây */
const NEW_PARTNER_DAYS = 180;
const SHOWCASE_SIZE = 6;
/** Số Đối tác có hàng trưng bày (nhiều người theo dõi nhất) */
const SHOWCASE_PARTNERS = 12;
/** "Tin mới" của Đối tác đang theo dõi: đăng trong 7 ngày gần đây */
const NEW_LISTING_DAYS = 7;
/** Số tin xem trước trên mỗi thẻ gợi ý */
const PREVIEW_SIZE = 3;

type Page = { page: number; limit: number; skip: number };

/** Gắn số tin đang bán và trạng thái theo dõi của người xem cho các Đối tác */
export async function partnerCards(viewerId: string | undefined, users: PartnerCardRecord[], now = new Date()) {
  const ids = users.map((user) => user.id);
  const [counts, followed] = await Promise.all([
    partnerRepository.countListingsByOwner(ids),
    partnerRepository.findFollowedIds(viewerId, ids),
  ]);
  return users.map((user) => toPartnerCard(user, { listingCount: counts.get(user.id) ?? 0, isFollowing: followed.has(user.id) }, now));
}

/** Thẻ tin (như trang chủ); [favorites] = id các tin người xem đã lưu */
const card = (listing: ListingRecord, favorites: Set<string>) =>
  toFeedItemDto(listing, { distanceKm: null, isFeatured: false, isFavorite: favorites.has(listing.id) });

/** Thẻ tin (như trang chủ) cho danh sách tin, tính isFavorite theo người xem */
export async function cards(viewerId: string | undefined, listings: ListingRecord[]) {
  const favorites = await findFavoriteIds(viewerId, listings.map((listing) => listing.id));
  return listings.map((listing) => card(listing, favorites));
}

/** Tin đã lưu của người xem trong mọi nhóm tin, tra một lần */
const favoritesAmong = (viewerId: string | undefined, ...groups: ListingRecord[][]) =>
  findFavoriteIds(viewerId, groups.flat().map((listing) => listing.id));

const byFollowers = (a: PartnerCardDto, b: PartnerCardDto) => b.followerCount - a.followerCount || a.fullName.localeCompare(b.fullName);

/**
 * Trang Đối Tác RoundStore (trừ lưới "Tất cả sản phẩm" dùng GET /listings?partnerOnly=true):
 * stats { partnerCount, listingCount }, categories, posters (poster đang chạy), famousPartners (nhiều người theo dõi),
 * newPartners (được duyệt trong 180 ngày), newReleases (tin mới của Đối tác, kèm partner), showcases [{ partner, listings }]
 */
export async function overview(viewerId: string | undefined, now = new Date()) {
  const partners = await partnerCards(viewerId, await partnerRepository.findPartners(now), now);
  const byId = new Map(partners.map((partner) => [partner.id, partner]));
  const ranked = [...partners].sort(byFollowers);
  const showcased = ranked.filter((partner) => partner.listingCount > 0).slice(0, SHOWCASE_PARTNERS);
  const [listingCount, categories, posters, releases, showcaseListings] = await Promise.all([
    partnerRepository.countListings(partnerRepository.partnerListing(now)),
    partnerRepository.findPartnerCategories(now),
    listRunningPosters(now),
    partnerRepository.findListings(partnerRepository.partnerListing(now), 8),
    partnerRepository.findLatestByOwners(showcased.map((partner) => partner.id), SHOWCASE_SIZE),
  ]);
  const favorites = await favoritesAmong(viewerId, releases, ...showcaseListings.values());
  const showcases = showcased.map((partner) => ({
    partner,
    listings: (showcaseListings.get(partner.id) ?? []).map((listing) => card(listing, favorites)),
  }));
  return {
    stats: { partnerCount: partners.length, listingCount },
    categories: categories.map((category) => toCategoryDto(category)),
    posters,
    famousPartners: ranked.slice(0, 10),
    newPartners: partners
      .filter((partner) => partner.partnerSince && now.getTime() - partner.partnerSince.getTime() <= NEW_PARTNER_DAYS * DAY)
      .sort((a, b) => b.partnerSince!.getTime() - a.partnerSince!.getTime())
      .slice(0, 10),
    newReleases: releases.map((listing) => ({ ...card(listing, favorites), partner: byId.get(listing.ownerId) ?? null })),
    showcases,
  };
}

/** Lượt theo dõi của [userId] tới một Đối tác đang hiệu lực */
const followsPartner = (userId: string, now: Date) => ({ followerId: userId, following: partnerWhere(now) });

/**
 * Đối tác [userId] đang theo dõi, theo dõi gần nhất trước:
 * items [thẻ Đối tác + followedAt + newListingCount (tin đăng 7 ngày qua)], page info
 */
export async function listFollowedPartners(userId: string, { page, limit, skip }: Page, now = new Date()) {
  const where = followsPartner(userId, now);
  const [rows, totalItems] = await Promise.all([
    prisma.userFollow.findMany({
      where, orderBy: [{ createdAt: 'desc' }, { followingId: 'asc' }], skip, take: limit,
      select: { createdAt: true, following: { select: partnerCardSelect } },
    }),
    prisma.userFollow.count({ where }),
  ]);
  const users = rows.map((row) => row.following);
  const [dtos, fresh] = await Promise.all([
    partnerCards(userId, users, now),
    prisma.listing.groupBy({
      by: ['ownerId'],
      where: { ...visible, ownerId: { in: users.map((user) => user.id) }, publishedAt: { gte: new Date(now.getTime() - NEW_LISTING_DAYS * DAY) } },
      _count: true,
    }),
  ]);
  const freshByOwner = new Map(fresh.map((row) => [row.ownerId, row._count]));
  const items = dtos.map((dto, index) => ({ ...dto, followedAt: rows[index].createdAt, newListingCount: freshByOwner.get(dto.id) ?? 0 }));
  return { items, page: { page, limit, totalItems } };
}

/** Tin mới nhất của các Đối tác [userId] đang theo dõi (thẻ tin như trang chủ) */
export async function listFollowedListings(userId: string, { page, limit, skip }: Page, now = new Date()) {
  const follows = await prisma.userFollow.findMany({ where: followsPartner(userId, now), select: { followingId: true } });
  const where = { ...visible, ownerId: { in: follows.map((row) => row.followingId) } };
  const [listings, totalItems] = await Promise.all([
    partnerRepository.findListings(where, limit, skip),
    partnerRepository.countListings(where),
  ]);
  return { items: await cards(userId, listings), page: { page, limit, totalItems } };
}

/** Trọng số sở thích theo từng kiểu tương tác với một danh mục */
const INTEREST_WEIGHT = { favorite: 2, wantedAlert: 3 } as const;

/** Mức quan tâm của [userId] với từng danh mục: tin đã lưu và thẻ "Báo khi có hàng" */
async function interestByCategory(userId: string) {
  const [favorites, alerts] = await Promise.all([
    prisma.listingFavorite.findMany({
      where: { userId }, orderBy: { createdAt: 'desc' }, take: 100, select: { listing: { select: { categoryId: true } } },
    }),
    prisma.wantedAlert.findMany({ where: { userId, categoryId: { not: null } }, take: 50, select: { categoryId: true } }),
  ]);
  const interest = new Map<string, number>();
  const add = (id: string | null, weight: number) => {
    if (id) interest.set(id, (interest.get(id) ?? 0) + weight);
  };
  favorites.forEach((row) => add(row.listing.categoryId, INTEREST_WEIGHT.favorite));
  alerts.forEach((row) => add(row.categoryId, INTEREST_WEIGHT.wantedAlert));
  return interest;
}

/**
 * Gợi ý Đối tác để theo dõi: chưa theo dõi, không phải mình. Xếp theo: bán danh mục mình quan tâm (tin đã lưu,
 * Báo khi có hàng) → số người theo dõi. items [thẻ Đối tác + reason (MATCHES_INTEREST | POPULAR) + previews (≤ 3 thẻ tin)]
 */
export async function listSuggestedPartners(userId: string, limit: number, now = new Date()) {
  const [users, interest] = await Promise.all([
    partnerRepository.findPartners(now, { id: { not: userId }, followers: { none: { followerId: userId } } }),
    interestByCategory(userId),
  ]);
  const sold = users.length ? await prisma.listing.groupBy({
    by: ['ownerId', 'categoryId'], where: { ...visible, ownerId: { in: users.map((user) => user.id) } },
  }) : [];
  const scoreOf = new Map<string, number>();
  for (const row of sold) {
    if (row.categoryId) scoreOf.set(row.ownerId, (scoreOf.get(row.ownerId) ?? 0) + (interest.get(row.categoryId) ?? 0));
  }
  const ranked = users
    .map((user) => ({ user, score: scoreOf.get(user.id) ?? 0 }))
    .sort((a, b) => b.score - a.score || b.user._count.followers - a.user._count.followers
      || a.user.fullName.localeCompare(b.user.fullName))
    .slice(0, limit);
  const [dtos, previews] = await Promise.all([
    partnerCards(userId, ranked.map((row) => row.user), now),
    partnerRepository.findLatestByOwners(ranked.map((row) => row.user.id), PREVIEW_SIZE),
  ]);
  const favorites = await favoritesAmong(userId, ...previews.values());
  return dtos.map((dto, index) => ({
    ...dto,
    reason: ranked[index].score > 0 ? 'MATCHES_INTEREST' : 'POPULAR',
    previews: (previews.get(dto.id) ?? []).map((listing) => card(listing, favorites)),
  }));
}
