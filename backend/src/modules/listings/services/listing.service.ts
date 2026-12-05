import { ListingStatus, Prisma } from '@prisma/client';
import { hasPermission, PERMISSION } from '../../../common/auth/permissions.js';
import { AppError } from '../../../common/errors/app-error.js';
import { withQuotaTransaction } from '../../commerce/index.js';
import { emit } from '../../../common/events/domain-events.js';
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
import { assertVerifiedPhone } from '../../../common/auth/phone-verification.js';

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
export async function requireActiveCategory(tx: Db, categoryId: string | null) {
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
  await assertVerifiedPhone(ownerId);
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
    const category = await assertPublishable(tx, data);
    if (current.paidCredits > 0 && categoryChanged) {
      throw new AppError(409, 'CATEGORY_LOCKED', 'Tin đã trả xu không đổi được chuyên mục.', 'categoryId');
    }
    const now = new Date();
    // Tin bị từ chối đã được hoàn hết xu đang giữ: gửi lại mà bắt đầu kỳ hiển thị mới thì chọn lại thời gian
    // hiển thị và trả lại ngày mua thêm như đăng mới. Tin chờ duyệt (xu vẫn giữ) và tin bị gỡ còn hạn (duyệt lại
    // giữ hạn cũ) không đổi thời gian đã chọn; muốn thêm ngày thì gia hạn.
    const resubmit = current.status === ListingStatus.REJECTED && !(current.expiresAt && !isExpired(current.expiresAt, now));
    const display = resubmit ? await resolveDisplay(tx, ownerId, now, category, data) : null;
    data.displayDays = display ? display.displayDays : current.displayDays;
    data.startsAt = display ? display.startsAt : current.startsAt;
    let price = 0;
    if (current.paidCredits === 0 && (categoryChanged || !COUNTED_STATUSES.includes(current.status))) {
      price = await assertPostingSlot(tx, ownerId, now, {
        categoryId: data.categoryId, subcategoryId: data.subcategoryId, attributes: data.attributes, daily: false, payWithCredits, excludeId: id,
      });
    }
    await updateOwnedListing(tx, id, ownerId, current.status, {
      ...data, status: ListingStatus.PENDING, reviewReason: null, ...(price > 0 && { paidCredits: price }),
      ...(display && { paidDays: display.paidDays }),
      flagged: isFlagged(data.title, data.description),
    });
    await chargeListing(tx, ownerId, id, price, data.title, display ?? undefined);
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
        await spendForListing(tx, ownerId, id, price, `Kích hoạt lại tin · ${current.title}`, 'kích hoạt lại tin này');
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
    await spendForListing(tx, ownerId, id, credits, `Gia hạn tin ${days} ngày · ${current.title}`, `gia hạn tin này ${days} ngày`);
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
  if (!listing) throw await listingGone(id);
  const skipCount = refresh || seenToday || hasPermission(viewer?.role, PERMISSION.LISTING_MODERATE);
  const views = await listingRepository.incrementViewCount(id, skipCount, userId ?? '');
  if (!views.length) throw await listingGone(id);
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

/**
 * 404 của trang chi tiết. Tin còn tồn tại thì kèm details.status (RESERVED / SOLD / EXCHANGED, còn lại HIDDEN)
 * để trang đang mở báo người mua là tin đã có người giữ, đã bán hoặc không còn hiển thị.
 */
async function listingGone(id: string) {
  const row = await listingRepository.findStatus(id);
  const status = row && (GONE_SHOWN.includes(row.status) ? row.status : ListingStatus.HIDDEN);
  return new AppError(404, 'LISTING_NOT_FOUND', 'Không tìm thấy tin đăng.', undefined, status ? { status } : undefined);
}

const GONE_SHOWN: readonly ListingStatus[] = [ListingStatus.RESERVED, ListingStatus.SOLD, ListingStatus.EXCHANGED];

/** Đổi mã số ngắn trong URL thành mã tin (UUID); tin không tồn tại thì 404 */
export async function resolveShortId(shortId: number) {
  const listing = await listingRepository.findIdByShortId(shortId);
  if (!listing) throw new AppError(404, 'LISTING_NOT_FOUND', 'Không tìm thấy tin đăng.');
  return { id: listing.id };
}
