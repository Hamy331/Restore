import { ListingStatus } from '@prisma/client';
import { AppError } from '../../../common/errors/app-error.js';
import { emit } from '../../../common/events/domain-events.js';
import { assertProfessional, createPromotion, findActivePackage, findActivePackagesOfKind, findListingPromotions, findPromotionKindsSince,
  findRunningPromotion, findRunningPromotionsOf, professionalOf, promotionEvent, storeUsage, utcMonthStart,
  withQuotaTransaction, type PriceBook } from '../../commerce/index.js';
import { serviceCredits } from '../../commerce/seller-pricing.js';
import { availableCredits } from '../../credits/index.js';
import { addDays } from '../listing-lifecycle.js';
import { listingFilters } from '../listing.validator.js';
import * as feedRepository from '../repositories/feed.repository.js';
import * as listingRepository from '../repositories/listing.repository.js';
import type { Db } from '../repositories/listing.repository.js';
import { requireActiveCategory, requireOwnedListing } from './listing.service.js';
import { spendForListing } from './listing-lifecycle.service.js';
import { listingPricing } from './posting-quota.service.js';

/* ---------- Quảng bá tin: đẩy tin (Bump) và Spotlight ---------- */

/** Gói BUMP theo số ngày (có sẵn từ migration store_promotions) và mã giá dịch vụ tương ứng */
const BUMP = {
  1: { packageId: 'bump-1', service: 'BUMP_1D' },
  3: { packageId: 'bump-3', service: 'BUMP_3D' },
  7: { packageId: 'bump-7', service: 'BUMP_7D' },
} as const;
type BumpDays = keyof typeof BUMP;
const BUMP_DAYS = [1, 3, 7] as const;

/** Mã giá Spotlight gia hạn theo số ngày của gói FEATURED */
const SPOTLIGHT_EXTEND = { 1: 'SPOTLIGHT_EXTEND_1D', 3: 'SPOTLIGHT_EXTEND_3D', 7: 'SPOTLIGHT_EXTEND_7D' } as const;

/** Số tin mỗi trang của trang danh mục trên app (CategoryListingsRepository.pageSize) */
const CATEGORY_PAGE_SIZE = 10;

/**
 * Tin đang ở trang mấy của danh mục, theo thứ tự mặc định của trang danh mục (Spotlight, Bump, thời gian),
 * không kèm bộ lọc nào. null khi tin không có trong danh sách (đang ẩn, chờ duyệt...).
 */
async function categoryPlacement(listingId: string, category: { id: string; name: string }, now: Date) {
  const { nearby: _nearby, allowExchange: _exchange, ...filters } = listingFilters({ categoryId: category.id });
  const found = await feedRepository.findRankOf(filters, now, listingId);
  if (!found) return null;
  return { categoryId: category.id, categoryName: category.name, rank: found.rank, total: found.totalItems,
    page: Math.ceil(found.rank / CATEGORY_PAGE_SIZE), pages: Math.max(1, Math.ceil(found.totalItems / CATEGORY_PAGE_SIZE)),
    pageSize: CATEGORY_PAGE_SIZE };
}

/** Vị trí trong danh mục của tin của tôi (null khi tin không hiển thị) */
export async function getListingPlacement(ownerId: string, id: string) {
  const category = await listingRepository.transaction(async (tx) => {
    const current = await requireOwnedListing(tx, id, ownerId);
    if (current.status !== ListingStatus.AVAILABLE || !current.categoryId) return null;
    return listingRepository.findActiveCategory(tx, current.categoryId);
  });
  return category ? categoryPlacement(id, category, new Date()) : null;
}

/** Giá xu Bump [days] ngày cho tin thuộc chuyên mục, giảm theo gói */
const bumpCredits = (book: PriceBook, categoryId: string, days: BumpDays, discountPercent: number) =>
  serviceCredits(book.require(categoryId, BUMP[days].service), discountPercent);

/** Bảng giá Bump 1 / 3 / 7 ngày (bỏ mốc chưa có giá) */
const bumpOptions = (book: PriceBook, categoryId: string, discountPercent: number) =>
  BUMP_DAYS.flatMap((days) => {
    const vnd = book.vnd(categoryId, BUMP[days].service);
    return vnd === null ? [] : [{ days, credits: serviceCredits(vnd, discountPercent) }];
  });

type FeaturedPackage = { id: string; durationDays: number };

/**
 * Lựa chọn Spotlight: chưa chạy thì chỉ gói 24 giờ (START, giá SPOTLIGHT_1D); đang chạy thì gói 1 / 3 / 7 ngày
 * (EXTEND, giá SPOTLIGHT_EXTEND_*). Bỏ gói chưa có giá.
 */
function spotlightOptions(book: PriceBook, categoryId: string, discountPercent: number, running: boolean, packages: FeaturedPackage[]) {
  return packages.flatMap((p) => {
    const service = running
      ? SPOTLIGHT_EXTEND[p.durationDays as keyof typeof SPOTLIGHT_EXTEND]
      : p.durationDays === 1 ? 'SPOTLIGHT_1D' as const : undefined;
    const vnd = service ? book.vnd(categoryId, service) : null;
    return vnd === null ? [] : [{
      packageId: p.id, durationDays: p.durationDays, credits: serviceCredits(vnd, discountPercent),
      kind: running ? 'EXTEND' as const : 'START' as const,
    }];
  });
}

/**
 * Đẩy tin (Bump) đang hiển thị lên đầu [days] ngày. Còn lượt tặng của gói trong tháng thì miễn phí,
 * hết lượt thì trả giá BUMP_* của nhóm ngành (giảm theo gói). Đang trong lượt đẩy thì 409 BOOST_TOO_SOON
 * (details.availableAt); thiếu xu thì 409 NOT_ENOUGH_CREDITS.
 */
export async function boostListing(ownerId: string, id: string, days: BumpDays = 1) {
  const { result, event } = await withQuotaTransaction(async (tx) => {
    const now = new Date();
    const current = await requireOwnedListing(tx, id, ownerId);
    if (current.status !== ListingStatus.AVAILABLE) {
      throw new AppError(409, 'LISTING_NOT_BOOSTABLE', 'Chỉ đẩy được tin đang hiển thị.');
    }
    const category = await requireActiveCategory(tx, current.categoryId);
    const running = await findRunningPromotion(tx, id, 'BUMP', now);
    if (running) {
      throw new AppError(409, 'BOOST_TOO_SOON', 'Tin đang được đẩy, chờ hết lượt đẩy hiện tại rồi đẩy tiếp.', undefined,
        { availableAt: running.endsAt.toISOString() });
    }
    const [{ plan, book }, usage] = await Promise.all([listingPricing(tx, ownerId, now), storeUsage(tx, ownerId, now)]);
    // Lượt tặng của gói chỉ áp dụng cho đẩy 1 ngày
    const free = days === 1 && usage.promotionsThisMonth < plan.monthlyPromotionQuota;
    const credits = free ? 0 : bumpCredits(book, category.id, days, plan.boostDiscountPercent);
    await spendForListing(tx, ownerId, id, credits, `Đẩy tin ${days} ngày · ${current.title}`, `đẩy tin này ${days} ngày`);
    const promotion = await createPromotion(tx, {
      userId: ownerId, listingId: id, packageId: BUMP[days].packageId, source: free ? 'INCLUDED' : 'PURCHASED', credits,
      startsAt: now, endsAt: addDays(now, days),
    });
    const result = { listingId: id, days, free, credits, startsAt: promotion.startsAt, endsAt: promotion.endsAt,
      freeLeft: Math.max(0, plan.monthlyPromotionQuota - usage.promotionsThisMonth - (free ? 1 : 0)) };
    return { result, event: promotionEvent(current, promotion) };
  });
  // Sau khi commit: báo tin bắt đầu được đẩy (2.5)
  await emit('promotion.started', event);
  return result;
}

/** Tin của chủ đang hiển thị, kèm chuyên mục còn dùng; dùng cho Spotlight */
async function requireFeaturable(tx: Db, id: string, ownerId: string) {
  const current = await requireOwnedListing(tx, id, ownerId);
  if (current.status !== ListingStatus.AVAILABLE) {
    throw new AppError(409, 'LISTING_NOT_FEATURABLE', 'Chỉ đưa tin đang hiển thị lên Spotlight.');
  }
  const category = await requireActiveCategory(tx, current.categoryId);
  return { current, category };
}

/**
 * Báo giá Spotlight: gói đang bán theo giá nhóm ngành và giảm Spotlight của gói Business, số xu đang có,
 * hạn Spotlight đang chạy (nếu có) và quyền người bán Professional.
 */
export async function getFeatureQuote(ownerId: string, id: string) {
  return listingRepository.transaction(async (tx) => {
    const now = new Date();
    const { category } = await requireFeaturable(tx, id, ownerId);
    const [{ plan, book }, packages, running, available, professional] = await Promise.all([
      listingPricing(tx, ownerId, now), findActivePackagesOfKind(tx, 'FEATURED'),
      findRunningPromotion(tx, id, 'FEATURED', now), availableCredits(tx, ownerId), professionalOf(tx, ownerId, now)]);
    const discountPercent = plan.spotlightDiscountPercent;
    return {
      listingId: id, professional: professional.active, discountPercent, available, runningUntil: running?.endsAt ?? null,
      options: spotlightOptions(book, category.id, discountPercent, !!running, packages),
    };
  });
}

/** Số tin tối đa trang Boost trả về (tin đang hiển thị, sắp hết hạn trước) */
const PROMOTION_HUB_LIMIT = 100;

/**
 * Trang Boost của tôi: tất cả tin đang hiển thị (sắp hết hạn trước) kèm hạn đẩy tin / Spotlight
 * đang chạy và giá Bump 1 ngày theo nhóm ngành; lượt đẩy tặng còn lại, số xu, số lượt đã dùng tháng này.
 */
export async function getPromotionHub(ownerId: string) {
  return listingRepository.transaction(async (tx) => {
    const now = new Date();
    const listings = await tx.listing.findMany({
      where: { ownerId, status: ListingStatus.AVAILABLE },
      select: { id: true, title: true, price: true, images: true, categoryId: true, viewCount: true,
        expiresAt: true, autoExtend: true, createdAt: true },
      orderBy: [{ expiresAt: { sort: 'asc', nulls: 'last' } }, { createdAt: 'desc' }],
      take: PROMOTION_HUB_LIMIT,
    });
    const [{ plan, book }, usage, available, running, usedKinds, professional] = await Promise.all([
      listingPricing(tx, ownerId, now), storeUsage(tx, ownerId, now), availableCredits(tx, ownerId),
      findRunningPromotionsOf(tx, listings.map((l) => l.id), now),
      findPromotionKindsSince(tx, ownerId, utcMonthStart(now)), professionalOf(tx, ownerId, now)]);
    const discountPercent = plan.boostDiscountPercent;
    const freePerMonth = plan.monthlyPromotionQuota;
    const price = (categoryId: string | null) => {
      const vnd = categoryId ? book.vnd(categoryId, 'BUMP_1D') : null;
      return vnd === null ? null : serviceCredits(vnd, discountPercent);
    };
    const until = (listingId: string, kind: 'BUMP' | 'FEATURED') => running
      .filter((p) => p.listingId === listingId && p.package.kind === kind)
      .reduce<Date | null>((max, p) => (!max || p.endsAt > max ? p.endsAt : max), null);
    return {
      available, discountPercent, professional: professional.active,
      boost: { freeLeft: Math.max(0, freePerMonth - usage.promotionsThisMonth), freePerMonth },
      thisMonth: { boosts: usedKinds.filter((p) => p.package.kind === 'BUMP').length,
        features: usedKinds.filter((p) => p.package.kind === 'FEATURED').length },
      items: listings.map((l) => ({
        id: l.id, title: l.title, price: l.price.toString(), image: l.images[0] ?? null, categoryId: l.categoryId,
        viewCount: l.viewCount, expiresAt: l.expiresAt, autoExtend: l.autoExtend,
        boostCredits: price(l.categoryId),
        bumpUntil: until(l.id, 'BUMP'), featuredUntil: until(l.id, 'FEATURED'),
      })),
    };
  });
}

/**
 * Trang quảng bá một tin: giá Bump / Spotlight theo nhóm ngành và gói Business, lượt đẩy tặng
 * còn lại, số xu đang có, hạn quảng bá đang chạy, 10 lượt gần nhất và vị trí của tin trong danh mục
 * (placement: trang mấy / bao nhiêu trang). Tin không hiển thị vẫn
 * trả về (promotable = false) để trang báo lý do thay vì lỗi.
 */
export async function getPromotionOverview(ownerId: string, id: string) {
  return listingRepository.transaction(async (tx) => {
    const now = new Date();
    const current = await requireOwnedListing(tx, id, ownerId);
    const category = current.categoryId ? await listingRepository.findActiveCategory(tx, current.categoryId) : null;
    const [{ plan, book }, usage, packages, bump, featured, available, history, professional] = await Promise.all([
      listingPricing(tx, ownerId, now), storeUsage(tx, ownerId, now), findActivePackagesOfKind(tx, 'FEATURED'),
      findRunningPromotion(tx, id, 'BUMP', now), findRunningPromotion(tx, id, 'FEATURED', now),
      availableCredits(tx, ownerId), findListingPromotions(tx, id), professionalOf(tx, ownerId, now)]);
    const promotable = current.status === ListingStatus.AVAILABLE && !!category;
    const placement = promotable && category ? await categoryPlacement(id, category, now) : null;
    const discountPercent = plan.boostDiscountPercent;
    const freePerMonth = plan.monthlyPromotionQuota;
    const freeLeft = Math.max(0, freePerMonth - usage.promotionsThisMonth);
    const options = category ? bumpOptions(book, category.id, discountPercent) : [];
    return {
      listingId: id, title: current.title, price: current.price.toString(), image: current.images[0] ?? null,
      status: current.status, promotable, placement, available, discountPercent,
      boost: { credits: options.find((item) => item.days === 1)?.credits ?? null, options, free: freeLeft > 0, freeLeft, freePerMonth,
        runningUntil: bump?.endsAt ?? null },
      feature: {
        professional: professional.active, discountPercent: plan.spotlightDiscountPercent, runningUntil: featured?.endsAt ?? null,
        options: category ? spotlightOptions(book, category.id, plan.spotlightDiscountPercent, !!featured, packages) : [],
      },
      history: history.map((p) => ({ id: p.id, kind: p.package.kind, packageId: p.packageId,
        durationDays: p.package.durationDays, source: p.source, startsAt: p.startsAt, endsAt: p.endsAt })),
    };
  });
}

/**
 * Mua Spotlight bằng xu (chỉ người bán Professional): tin đứng đầu danh sách và hiện ở mục Spotlight.
 * Chưa chạy thì mua gói 24 giờ; đang chạy thì gia hạn 1 / 3 / 7 ngày nối tiếp hạn hiện tại.
 * Lỗi 403 PROFESSIONAL_REQUIRED, 409 SPOTLIGHT_START_REQUIRED (chưa chạy mà chọn gói dài hơn 24 giờ), NOT_ENOUGH_CREDITS
 */
export async function featureListing(ownerId: string, id: string, packageId: string) {
  const { result, event } = await withQuotaTransaction(async (tx) => {
    const now = new Date();
    await assertProfessional(tx, ownerId, now, 'Spotlight');
    const { current, category } = await requireFeaturable(tx, id, ownerId);
    const promotionPackage = await findActivePackage(tx, packageId);
    if (!promotionPackage || promotionPackage.kind !== 'FEATURED') {
      throw new AppError(404, 'PROMOTION_PACKAGE_NOT_FOUND', 'Gói Spotlight không còn bán.');
    }
    const running = await findRunningPromotion(tx, id, 'FEATURED', now);
    const { plan, book } = await listingPricing(tx, ownerId, now);
    const option = spotlightOptions(book, category.id, plan.spotlightDiscountPercent, !!running, [promotionPackage])[0];
    if (!option) {
      if (!running) throw new AppError(409, 'SPOTLIGHT_START_REQUIRED', 'Đăng vào Spotlight 24 giờ trước, sau đó mới gia hạn thêm.');
      throw new AppError(404, 'PROMOTION_PACKAGE_NOT_FOUND', 'Gói Spotlight không còn bán.');
    }
    const label = option.kind === 'EXTEND' ? `Gia hạn Spotlight ${promotionPackage.durationDays} ngày` : 'Spotlight 24 giờ';
    const purpose = option.kind === 'EXTEND'
      ? `gia hạn Spotlight ${promotionPackage.durationDays} ngày` : 'đưa tin này lên Spotlight 24 giờ';
    await spendForListing(tx, ownerId, id, option.credits, `${label} · ${current.title}`, purpose);
    const startsAt = running ? running.endsAt : now;
    const promotion = await createPromotion(tx, {
      userId: ownerId, listingId: id, packageId, source: 'PURCHASED', credits: option.credits,
      startsAt, endsAt: addDays(startsAt, promotionPackage.durationDays),
    });
    const result = { listingId: id, packageId, kind: option.kind, credits: option.credits, startsAt: promotion.startsAt, endsAt: promotion.endsAt };
    return { result, event: promotionEvent(current, promotion) };
  });
  // Sau khi commit: báo tin lên Spotlight (2.5)
  await emit('promotion.started', event);
  return result;
}
