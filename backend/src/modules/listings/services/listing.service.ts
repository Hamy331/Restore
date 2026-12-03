import { ListingStatus, Prisma } from '@prisma/client';
import { hasPermission, PERMISSION } from '../../../common/auth/permissions.js';
import { AppError } from '../../../common/errors/app-error.js';
import { assertProfessional, createPromotion, findActivePackage, findActivePackagesOfKind, findListingPromotions, findPromotionKindsSince,
  findRunningPromotion, findRunningPromotionsOf, professionalOf, promotionEvent, utcMonthStart, storeUsage,
  withQuotaTransaction, type PriceBook } from '../../commerce/index.js';
import { serviceCredits } from '../../commerce/seller-pricing.js';
import { emit } from '../../../common/events/domain-events.js';
import { availableCredits } from '../../credits/index.js';
import type { AuthRequest } from '../../../middlewares/auth.middleware.js';
import { toCategoryDto } from '../../catalog/catalog.dto.js';
import { resolveSubcategory } from '../../catalog/category-tree.js';
import { ListingInput, MineQuery, toListingDto, toOwnerListingDto } from '../listing.dto.js';
import { LISTING_EDITABLE } from '../listing.type.js';
import { validateAttributes } from '../listing.validator.js';
import * as listingRepository from '../repositories/listing.repository.js';
import type { Db } from '../repositories/listing.repository.js';
import { addableDays, addDays, categoryHasCondition, isExpired } from '../listing-lifecycle.js';
import { extraDaysCredits, freeDaysFor, MAX_START_DELAY_DAYS, postingDisplayQuote } from '../display-pricing.js';
import { COUNTED_STATUSES } from '../repositories/posting-quota.repository.js';
import { assertNotDuplicate, spendForListing } from './listing-lifecycle.service.js';
import { assertListingVideo } from '../../media/services/listing-video.service.js';
import { removeStoredImages, revisionOnlyImages } from './image.service.js';
import { assertPostingSlot, chargeListing, displayRuleOf, listingPricing, postingQuota } from './posting-quota.service.js';
import { recordRecentView } from './favorite.service.js';
import { isFlagged } from '../content-flags.js';

type Viewer = AuthRequest['user'];

/* ---------- Dùng chung cho tin, nháp ---------- */

/** Tin của chủ tin, không có thì 404 */
export async function requireOwnedListing(tx: Db, id: string, ownerId: string) {
  const listing = await listingRepository.findOwned(id, ownerId, tx);
  if (!listing) throw new AppError(404, 'LISTING_NOT_FOUND', 'Không tìm thấy tin đăng của bạn.');
  return listing;
}

/** Cập nhật tin khi trạng thái vẫn như lúc đọc, nếu không thì 409 LISTING_CHANGED */
export async function updateOwnedListing(tx: Db, id: string, ownerId: string,
  expectedStatus: ListingStatus, data: Prisma.ListingUncheckedUpdateManyInput) {
  if (!await listingRepository.updateOwnedWhereStatus(tx, id, ownerId, expectedStatus, data)) {
    throw new AppError(409, 'LISTING_CHANGED', 'Tin đã thay đổi. Vui lòng tải lại.');
  }
}

/** Chủ tin được đổi trạng thái theo các bước này */
export function canChangeListingStatus(current: ListingStatus, target: ListingStatus) {
  return (current === ListingStatus.AVAILABLE && (target === ListingStatus.HIDDEN || target === ListingStatus.SOLD || target === ListingStatus.EXCHANGED)) ||
    (current === ListingStatus.HIDDEN && (target === ListingStatus.AVAILABLE || target === ListingStatus.SOLD || target === ListingStatus.EXCHANGED));
}

/**
 * Danh mục còn dùng, tình trạng chưa ngừng, thuộc tính đúng metadata danh mục.
 * Danh mục không hỏi tình trạng thì bỏ tình trạng ([data.condition] thành null), còn lại bắt buộc.
 */
export async function assertPublishable(tx: Db, data: Pick<ListingInput, 'categoryId' | 'subcategoryId' | 'condition' | 'attributes'>) {
  const category = await listingRepository.findActiveCategory(tx, data.categoryId);
  if (!category) throw new AppError(400, 'INVALID_LISTING', 'Danh mục không tồn tại.', 'categoryId');
  // Danh mục đã chia con thì bắt buộc chọn một danh mục con của nó; danh mục chưa chia con thì bỏ
  const { child, required, metadata } = resolveSubcategory(category.metadata, data.subcategoryId);
  if (required && !child) throw new AppError(400, 'INVALID_LISTING', 'Chọn danh mục con hợp lệ.', 'subcategoryId');
  data.subcategoryId = child?.id ?? null;
  if (!categoryHasCondition(metadata)) data.condition = null;
  else if (!data.condition) throw new AppError(400, 'INVALID_LISTING', 'Tình trạng không hợp lệ.', 'condition');
  if (data.condition && (await listingRepository.findConditionPolicy(tx, data.condition))?.active === false) {
    throw new AppError(400, 'INVALID_CONDITION', 'Tình trạng đã ngừng sử dụng.');
  }
  validateAttributes(data.attributes, metadata, true);
  return category;
}

type DisplayCategory = { id: string; displayDays: number; maxDisplayDays: number };

/** Chuyên mục còn dùng của tin đã đăng, không còn thì 409 */
async function requireActiveCategory(tx: Db, categoryId: string | null) {
  const category = categoryId ? await listingRepository.findActiveCategory(tx, categoryId) : null;
  if (!category) throw new AppError(409, 'INVALID_LISTING', 'Danh mục không còn được sử dụng.');
  return category;
}

/**
 * Thời gian hiển thị lúc đăng: số ngày chọn (null = miễn phí) không quá tối đa của chuyên mục,
 * ngày hẹn bắt đầu trong MAX_START_DELAY_DAYS ngày tới (đã qua thì hiện ngay khi duyệt). Trả về ngày phải trả và giá.
 */
export async function resolveDisplay(tx: Db, ownerId: string, now: Date, category: DisplayCategory,
  data: { displayDays: number | null; startsAt: Date | null }) {
  if (data.displayDays !== null && data.displayDays > category.maxDisplayDays) {
    throw new AppError(400, 'INVALID_LISTING', `Chuyên mục này hiển thị tối đa ${category.maxDisplayDays} ngày.`, 'displayDays',
      { maxDisplayDays: category.maxDisplayDays });
  }
  const startsAt = data.startsAt && data.startsAt.getTime() > now.getTime() ? data.startsAt : null;
  if (startsAt && startsAt.getTime() > addDays(now, MAX_START_DELAY_DAYS).getTime()) {
    throw new AppError(400, 'INVALID_LISTING', `Chỉ hẹn ngày bắt đầu trong ${MAX_START_DELAY_DAYS} ngày tới.`, 'startsAt');
  }
  const { plan, book } = await listingPricing(tx, ownerId, now);
  return { ...postingDisplayQuote(data.displayDays, displayRuleOf(category, book), plan), startsAt };
}

/* ---------- Tin đăng ---------- */

/** Các thao tác lưu tin cần đủ thời gian cho nhiều truy vấn quota qua pooler. */
export async function withListingWriteTransaction<T>(work: (tx: Db) => Promise<T>): Promise<T> {
  try {
    return await withQuotaTransaction(work, { timeout: 12_000 });
  } catch (error) {
    if (error instanceof Prisma.PrismaClientKnownRequestError &&
        error.code === 'P2028' &&
        /expired transaction|unable to start a transaction in the given time/i.test(error.message)) {
      throw new AppError(503, 'LISTING_WRITE_TIMEOUT', 'Lưu tin mất nhiều thời gian hơn dự kiến. Vui lòng thử lại.');
    }
    throw error;
  }
}

/**
 * Đăng tin mới, chờ duyệt (PENDING). Hết suất miễn phí thì cần [payWithCredits]:
 * xu được giữ ngay, duyệt thì trừ hẳn, từ chối thì hoàn.
 */
export async function createListing(ownerId: string, data: ListingInput, payWithCredits = false, allowDuplicate = false) {
  const listing = await withListingWriteTransaction(async (tx) => {
    const now = new Date();
    await assertListingVideo(tx, ownerId, data.videoUrl);
    const category = await assertPublishable(tx, data);
    await assertNotDuplicate(tx, ownerId, data, { allowDuplicate, now });
    const price = await assertPostingSlot(tx, ownerId, now,
      { categoryId: data.categoryId, subcategoryId: data.subcategoryId, attributes: data.attributes, daily: true, payWithCredits });
    const display = await resolveDisplay(tx, ownerId, now, category, data);
    const created = await listingRepository.createListing(
      { ...data, ownerId, images: [], publishedAt: now, status: ListingStatus.PENDING, paidCredits: price, flagged: isFlagged(data.title, data.description),
        displayDays: display.displayDays, startsAt: display.startsAt, paidDays: display.paidDays }, tx);
    await chargeListing(tx, ownerId, created.id, price, data.title, display);
    return created;
  });
  return toOwnerListingDto(listing);
}

/** Tin đã duyệt (đang hiển thị / đã ẩn): sửa thì tạo bản sửa chờ duyệt, tin vẫn hiện bản cũ */
export const REVISABLE: readonly ListingStatus[] = [ListingStatus.AVAILABLE, ListingStatus.HIDDEN];

/**
 * Sửa tin đã đăng.
 * - Tin đã duyệt (đang hiển thị / đã ẩn): lưu thành bản sửa chờ duyệt (ListingRevision), tin vẫn hiện bản cũ
 *   tới khi duyệt; từ chối thì giữ bản cũ. Không đổi được chuyên mục; thời gian hiển thị, xu đã trả,
 *   đẩy tin, Hot sale, giảm giá theo gói giữ nguyên. Ảnh sửa qua /:id/images sau đó cũng vào bản sửa.
 * - Tin chưa duyệt (chờ duyệt / bị từ chối): sửa thẳng, tin quay lại chờ duyệt.
 *   Tin miễn phí cần suất lại khi đang không chiếm suất (bị từ chối) hoặc đổi chuyên mục.
 *   Tin đã trả xu giữ nguyên suất nhưng không được đổi chuyên mục (giá mỗi chuyên mục khác nhau).
 */
export async function updateListing(ownerId: string, id: string, data: ListingInput, payWithCredits = false) {
  const listing = await withListingWriteTransaction(async (tx) => {
    const current = await requireOwnedListing(tx, id, ownerId);
    await assertListingVideo(tx, ownerId, data.videoUrl, current.revision?.videoUrl ?? current.videoUrl);
    if (!LISTING_EDITABLE.includes(current.status)) {
      throw new AppError(409, 'LISTING_NOT_EDITABLE', 'Chỉ sửa được tin đang hiển thị, đã ẩn, chờ duyệt hoặc bị từ chối.');
    }
    // Đổi danh mục con cũng tính là đổi chuyên mục (thuộc tính và bộ lọc khác nhau)
    const categoryChanged = current.categoryId !== data.categoryId || (current.subcategoryId ?? null) !== (data.subcategoryId ?? null);
    if (REVISABLE.includes(current.status)) {
      if (categoryChanged) {
        throw new AppError(409, 'CATEGORY_LOCKED', 'Tin đã duyệt không đổi được chuyên mục.', 'categoryId');
      }
      await assertPublishable(tx, data);
      await listingRepository.upsertRevision(tx, id, {
        status: 'PENDING', reviewReason: null, submittedAt: new Date(), flagged: isFlagged(data.title, data.description),
        title: data.title, description: data.description, price: data.price,
        isNegotiable: data.isNegotiable, isFree: data.isFree, multipleUnits: data.multipleUnits, meetUp: data.meetUp,
        // App không gửi aiAssisted thì giữ theo bản sửa đang có, chưa có bản sửa thì theo tin
        aiAssisted: data.aiAssisted ?? current.revision?.aiAssisted ?? current.aiAssisted,
        condition: data.condition, allowSale: data.allowSale,
        allowExchange: data.allowExchange, exchangeWish: data.exchangeWish,
        attributes: data.attributes as Prisma.InputJsonValue, location: (data.location ?? Prisma.JsonNull) as Prisma.InputJsonValue,
        // Sửa lần đầu: lấy ảnh của tin; đang có bản sửa thì giữ ảnh của bản sửa
        images: current.revision?.images ?? current.images,
        videoUrl: data.videoUrl === undefined ? (current.revision ? current.revision.videoUrl : current.videoUrl) : data.videoUrl,
      });
      return listingRepository.findSelected(tx, id);
    }
    await assertPublishable(tx, data);
    // Sửa tin không đổi thời gian hiển thị đã chọn / đã trả; muốn thêm ngày thì gia hạn
    data.displayDays = current.displayDays;
    data.startsAt = current.startsAt;
    if (current.paidCredits > 0 && categoryChanged) {
      throw new AppError(409, 'CATEGORY_LOCKED', 'Tin đã trả xu không đổi được chuyên mục.', 'categoryId');
    }
    let price = 0;
    if (current.paidCredits === 0 && (categoryChanged || !COUNTED_STATUSES.includes(current.status))) {
      price = await assertPostingSlot(tx, ownerId, new Date(), {
        categoryId: data.categoryId, subcategoryId: data.subcategoryId, attributes: data.attributes, daily: false, payWithCredits, excludeId: id,
      });
    }
    await updateOwnedListing(tx, id, ownerId, current.status, {
      ...data, status: ListingStatus.PENDING, reviewReason: null, ...(price > 0 && { paidCredits: price }),
      flagged: isFlagged(data.title, data.description),
    });
    await chargeListing(tx, ownerId, id, price, data.title);
    return listingRepository.findSelected(tx, id);
  });
  return toOwnerListingDto(listing);
}

/** Bỏ bản sửa của tin (chờ duyệt hoặc bị từ chối): tin giữ nguyên bản đang hiển thị */
export async function discardRevision(ownerId: string, id: string) {
  const { listing, removed } = await listingRepository.transaction(async (tx) => {
    const current = await requireOwnedListing(tx, id, ownerId);
    if (!current.revision) throw new AppError(404, 'EDIT_NOT_FOUND', 'Tin không có bản sửa nào.');
    const revision = await listingRepository.deleteRevision(tx, id);
    return { listing: await listingRepository.findSelected(tx, id),
      removed: revisionOnlyImages(revision?.images ?? [], current.images) };
  });
  await removeStoredImages(removed);
  return toOwnerListingDto(listing);
}

/** Ẩn, hiện lại, đánh dấu đã bán / đã trao đổi */
export async function changeStatus(ownerId: string, id: string, target: ListingStatus, payWithCredits = false) {
  let dropped: string[] = [];
  let sold: { title: string; image: string | null } | null = null;
  const listing = await withQuotaTransaction(async (tx) => {
    const now = new Date();
    const current = await requireOwnedListing(tx, id, ownerId);
    if ((target === ListingStatus.SOLD && !current.allowSale) || (target === ListingStatus.EXCHANGED && !current.allowExchange)) {
      throw new AppError(400, 'INVALID_STATUS', 'Tin không hỗ trợ loại giao dịch này.');
    }
    if (!canChangeListingStatus(current.status, target)) {
      throw new AppError(409, 'INVALID_STATUS_CHANGE', 'Không thể đổi trạng thái tin theo cách này.');
    }
    if (target === ListingStatus.AVAILABLE && current.categoryId) {
      const category = await requireActiveCategory(tx, current.categoryId);
      if (isExpired(current.expiresAt, now)) {
        // Kích hoạt lại tin hết hạn: tính như đăng mới (còn suất thì miễn phí, hết suất thì trả xu), hiển thị thêm một kỳ
        const price = await assertPostingSlot(tx, ownerId, now, {
          categoryId: current.categoryId, subcategoryId: current.subcategoryId, attributes: current.attributes,
          daily: false, payWithCredits, excludeId: id,
        });
        const { plan } = await listingPricing(tx, ownerId, now);
        await updateOwnedListing(tx, id, ownerId, current.status, {
          status: target, publishedAt: now, paidCredits: price, startsAt: null, expiresAt: addDays(now, freeDaysFor(category, plan)),
        });
        await spendForListing(tx, ownerId, id, price, `Kích hoạt lại tin · ${current.title}`);
        return listingRepository.findSelected(tx, id);
      }
      // Hiện lại tin còn hạn: tin đã dùng lượt khi đăng trong kỳ, hiện lại không tốn thêm lượt
      await updateOwnedListing(tx, id, ownerId, current.status, {
        status: target,
        // Tin đang chờ ngày hẹn mà người bán cho hiện sớm: bắt đầu hiển thị luôn, giữ ngày hết hạn
        ...(current.startsAt && { startsAt: null, publishedAt: now }),
        ...(current.expiresAt === null && { expiresAt: addDays(now, category.displayDays) }),
      });
      return listingRepository.findSelected(tx, id);
    }
    await updateOwnedListing(tx, id, ownerId, current.status, { status: target });
    // Đã bán / đã trao đổi: bản sửa chưa duyệt không còn dùng
    if (target === ListingStatus.SOLD || target === ListingStatus.EXCHANGED) {
      const revision = await listingRepository.deleteRevision(tx, id);
      dropped = revisionOnlyImages(revision?.images ?? [], current.images);
      sold = { title: current.title, image: current.images[0] ?? null };
    }
    return listingRepository.findSelected(tx, id);
  });
  await removeStoredImages(dropped);
  // 3.7: báo người đã lưu tin
  // Gán trong callback của transaction nên TS không thu hẹp được kiểu
  const soldInfo = sold as { title: string; image: string | null } | null;
  if (soldInfo) await emit('listing.sold', { listingId: id, ownerId, ...soldInfo, exchanged: target === ListingStatus.EXCHANGED });
  return toOwnerListingDto(listing);
}

/**
 * Gia hạn tin đang hiển thị (hoặc đang chờ ngày hẹn) thêm [days] ngày, trả xu theo giá ngày của chuyên mục
 * (mua đúng mốc 30 / 60 / 90 ngày rẻ hơn, gói cao được giảm). Hạn mới không quá Category.maxDisplayDays ngày tính từ hôm nay:
 * vượt thì 409 EXTEND_TOO_LONG (details.addableDays); thiếu xu thì 409 NOT_ENOUGH_CREDITS.
 */
export async function extendListing(ownerId: string, id: string, days: number) {
  const listing = await withQuotaTransaction(async (tx) => {
    const now = new Date();
    const current = await requireOwnedListing(tx, id, ownerId);
    const waiting = current.status === ListingStatus.HIDDEN && current.startsAt !== null;
    if (current.status !== ListingStatus.AVAILABLE && !waiting) {
      throw new AppError(409, 'LISTING_NOT_EXTENDABLE', 'Chỉ gia hạn được tin đang hiển thị.');
    }
    const category = await requireActiveCategory(tx, current.categoryId);
    const base = current.expiresAt && !isExpired(current.expiresAt, now) ? current.expiresAt : null;
    const addable = addableDays(base, now, category.maxDisplayDays);
    if (days > addable) {
      throw new AppError(409, 'EXTEND_TOO_LONG', addable > 0
        ? `Tin chỉ gia hạn thêm được tối đa ${addable} ngày (hiển thị tối đa ${category.maxDisplayDays} ngày).`
        : `Tin đã hiển thị tối đa ${category.maxDisplayDays} ngày, chưa gia hạn thêm được.`,
      'days', { addableDays: addable, maxDisplayDays: category.maxDisplayDays });
    }
    const { plan, book } = await listingPricing(tx, ownerId, now);
    const credits = extraDaysCredits(days, displayRuleOf(category, book), plan);
    await updateOwnedListing(tx, id, ownerId, current.status, { expiresAt: addDays(base ?? now, days) });
    await spendForListing(tx, ownerId, id, credits, `Gia hạn tin ${days} ngày · ${current.title}`);
    return listingRepository.findSelected(tx, id);
  });
  return toOwnerListingDto(listing);
}

/** Giữ API tắt tự gia hạn cho app cũ; chính sách mới chỉ gia hạn thủ công. */
export async function setAutoExtend(ownerId: string, id: string, enabled: boolean) {
  const listing = await withQuotaTransaction(async (tx) => {
    const current = await requireOwnedListing(tx, id, ownerId);
    if (enabled) {
      throw new AppError(403, 'AUTO_EXTEND_NOT_AVAILABLE', 'Chính sách hiện tại chỉ hỗ trợ gia hạn thủ công.');
    }
    await updateOwnedListing(tx, id, ownerId, current.status, { autoExtend: enabled });
    return listingRepository.findSelected(tx, id);
  });
  return toOwnerListingDto(listing);
}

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
    await spendForListing(tx, ownerId, id, credits, `Đẩy tin ${days} ngày · ${current.title}`);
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
 * hạn Spotlight đang chạy (nếu có) và quyền Shop Professional.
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
 * còn lại, số xu đang có, hạn quảng bá đang chạy và 10 lượt gần nhất. Tin không hiển thị vẫn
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
    const discountPercent = plan.boostDiscountPercent;
    const freePerMonth = plan.monthlyPromotionQuota;
    const freeLeft = Math.max(0, freePerMonth - usage.promotionsThisMonth);
    const options = category ? bumpOptions(book, category.id, discountPercent) : [];
    return {
      listingId: id, title: current.title, price: current.price.toString(), image: current.images[0] ?? null,
      status: current.status, promotable: current.status === ListingStatus.AVAILABLE && !!category,
      available, discountPercent,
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
 * Mua Spotlight bằng xu (chỉ Shop Professional): tin đứng đầu danh sách và hiện ở mục Spotlight.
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
    await spendForListing(tx, ownerId, id, option.credits, `${label} · ${current.title}`);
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

/** Hạn mức đăng tin cho màn đăng tin */
export const getPostingQuota = (ownerId: string) =>
  listingRepository.transaction((tx) => postingQuota(tx, ownerId, new Date()));

/** Tin của tôi, mới tạo trước */
export async function listMine(ownerId: string, { page, pageSize, status }: MineQuery) {
  const [items, totalItems] = await listingRepository.findMine(ownerId, status, (page - 1) * pageSize, pageSize);
  return {
    items: items.map(toOwnerListingDto),
    pagination: { page, pageSize, totalItems, totalPages: Math.ceil(totalItems / pageSize) },
  };
}

export async function getMine(ownerId: string, id: string) {
  const listing = await listingRepository.findOwnedDetail(id, ownerId);
  if (!listing) throw new AppError(404, 'LISTING_NOT_FOUND', 'Không tìm thấy tin đăng của bạn.');
  return toOwnerListingDto(listing);
}

/**
 * Chi tiết tin công khai, tăng lượt xem. Không tính: chủ tin, người kiểm duyệt,
 * lần trang tự tải lại ngầm ([refresh]) và người đã xem tin này trong hôm nay.
 */
export async function viewListing(viewer: Viewer, id: string, { refresh = false } = {}) {
  const userId = viewer?.userId;
  const [listing, seenToday] = await Promise.all([
    listingRepository.findVisible(id),
    userId && !refresh ? listingRepository.viewedToday(userId, id) : refresh,
  ]);
  if (!listing) throw new AppError(404, 'LISTING_NOT_FOUND', 'Không tìm thấy tin đăng.');
  const skipCount = refresh || seenToday || hasPermission(viewer?.role, PERMISSION.LISTING_MODERATE);
  const views = await listingRepository.incrementViewCount(id, skipCount, userId ?? '');
  if (!views.length) throw new AppError(404, 'LISTING_NOT_FOUND', 'Tin không còn hiển thị.');
  listing.viewCount = views[0]!.viewCount;
  if (userId && userId !== listing.ownerId && !refresh) void recordRecentView(userId, id);
  const [seller, category, sellerActiveListings, favorite] = await listingRepository.findDetailExtras(
    listing.ownerId, listing.categoryId, id, viewer?.userId);
  // Trang chi tiết (docs: listing-api-contract.md mục 5): người bán công khai, danh mục kèm thuộc tính
  if (!seller) throw new AppError(404, 'LISTING_NOT_FOUND', 'Không tìm thấy người bán của tin đăng.');
  const { _count, ...publicSeller } = seller;
  const subscription = listing.owner.storeSubscription;
  const now = new Date();
  return {
    ...toListingDto(listing),
    seller: publicSeller,
    sellerSoldCount: _count.listings,
    sellerPlanTier: subscription && subscription.startsAt <= now && now < subscription.endsAt ? subscription.package.tier : null,
    category: category ? toCategoryDto(category, listing.subcategoryId) : listing.category,
    sellerActiveListings,
    isFavorite: !!favorite,
    isOwner: viewer?.userId === listing.ownerId,
  };
}

/** Đổi mã số ngắn trong URL thành mã tin (UUID); tin không tồn tại thì 404 */
export async function resolveShortId(shortId: number) {
  const listing = await listingRepository.findIdByShortId(shortId);
  if (!listing) throw new AppError(404, 'LISTING_NOT_FOUND', 'Không tìm thấy tin đăng.');
  return { id: listing.id };
}
