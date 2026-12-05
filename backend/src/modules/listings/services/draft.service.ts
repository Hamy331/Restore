import { assertListingVideo } from '../../media/services/listing-video.service.js';
import { assertVerifiedPhone } from '../../../common/auth/phone-verification.js';
import { ListingStatus } from '@prisma/client';
import { AppError } from '../../../common/errors/app-error.js';
import { assertDraftQuota, draftQuota } from '../../commerce/index.js';
import { releaseListingHold } from '../../credits/index.js';
import { DraftInput, toOwnerListingDto } from '../listing.dto.js';
import { DRAFT_EDITABLE } from '../listing.type.js';
import { createInput, validateAttributes } from '../listing.validator.js';
import { resolveSubcategory } from '../../catalog/category-tree.js';
import * as listingRepository from '../repositories/listing.repository.js';
import { removeStoredImages } from './image.service.js';
import { assertPublishable, requireOwnedListing, resolveDisplay, updateOwnedListing, withListingWriteTransaction } from './listing.service.js';
import { assertNotDuplicate } from './listing-lifecycle.service.js';
import { assertNoContentFlags, isFlagged } from '../content-flags.js';
import { assertPostingSlot, chargeListing } from './posting-quota.service.js';

/** Số tin nháp đang giữ và giới hạn của gói */
export const getDraftQuota = (ownerId: string) =>
  listingRepository.transaction((tx) => draftQuota(tx, ownerId, new Date()));

/** Lưu nháp mới; danh mục nếu có phải tồn tại, chưa vượt số tin nháp của gói */
export async function createDraft(ownerId: string, data: DraftInput) {
  if (data.categoryId && !await listingRepository.findCategory(data.categoryId)) {
    throw new AppError(400, 'INVALID_DRAFT', 'Danh mục không tồn tại.', 'categoryId');
  }
  const listing = await withListingWriteTransaction(async (tx) => {
    await assertListingVideo(tx, ownerId, data.videoUrl);
    await assertDraftQuota(tx, ownerId, new Date());
    return listingRepository.createListing({ ...data, ownerId, status: ListingStatus.DRAFT, images: [] }, tx);
  });
  return toOwnerListingDto(listing);
}

/** Sửa nháp, hoặc đưa tin đã đăng về nháp để sửa tiếp */
export async function updateDraft(ownerId: string, id: string, data: DraftInput) {
  const listing = await withListingWriteTransaction(async (tx) => {
    const current = await requireOwnedListing(tx, id, ownerId);
    await assertListingVideo(tx, ownerId, data.videoUrl, current.videoUrl);
    if (!DRAFT_EDITABLE.includes(current.status)) throw new AppError(409, 'DRAFT_CHANGED', 'Tin này không còn sửa được.');
    // Đưa tin đã đăng về nháp cũng chiếm một chỗ nháp
    if (current.status !== ListingStatus.DRAFT) await assertDraftQuota(tx, ownerId, new Date());
    if (data.categoryId && !await listingRepository.findActiveCategory(tx, data.categoryId)) {
      throw new AppError(400, 'INVALID_DRAFT', 'Danh mục không tồn tại.', 'categoryId');
    }
    const category = data.categoryId ? await listingRepository.findCategory(data.categoryId, tx) : null;
    // Nháp chưa chọn (hoặc chọn sai) danh mục con thì bỏ danh mục con, thuộc tính xét theo danh mục cha
    if (category) {
      const { child, metadata } = resolveSubcategory(category.metadata, data.subcategoryId);
      data.subcategoryId = child?.id ?? null;
      validateAttributes(data.attributes, metadata, false);
    }
    await updateOwnedListing(tx, id, ownerId, current.status, { ...data, status: ListingStatus.DRAFT, reviewReason: null });
    // Tin chờ duyệt đưa về nháp: hoàn xu đang giữ (đăng lại thì xét lượt và xu như đăng mới)
    if (current.status !== ListingStatus.DRAFT) {
      await releaseListingHold(tx, id, `Hoàn xu · tin chuyển về nháp: ${current.title}`.slice(0, 200));
    }
    // Tin đã duyệt đưa về nháp: bản sửa chờ duyệt không còn dùng (nháp đã chứa nội dung mới)
    if (current.revision) await listingRepository.deleteRevision(tx, id);
    return listingRepository.findSelected(tx, id);
  });
  return toOwnerListingDto(listing);
}

/** Đăng nháp: kiểm tra đủ nội dung như tin mới, cần ít nhất một ảnh, trừ lượt đăng */
export async function publishDraft(ownerId: string, id: string, payWithCredits = false, allowDuplicate = false, acceptFlags = false) {
  await assertVerifiedPhone(ownerId);
  const listing = await withListingWriteTransaction(async (tx) => {
    const current = await requireOwnedListing(tx, id, ownerId);
    if (current.status === ListingStatus.PENDING) return listingRepository.findSelected(tx, id);
    if (current.status !== ListingStatus.DRAFT) throw new AppError(409, 'DRAFT_CHANGED', 'Tin này không còn là bản nháp.');
    if (!current.images.length) throw new AppError(400, 'INVALID_LISTING', 'Cần ít nhất một ảnh để đăng tin.', 'images');
    const location = current.location as Record<string, unknown> | null;
    const data = createInput({
      title: current.title, description: current.description,
      price: current.price.toString(), condition: current.condition,
      categoryId: current.categoryId, subcategoryId: current.subcategoryId, isNegotiable: current.isNegotiable,
      isFree: current.isFree, multipleUnits: current.multipleUnits, meetUp: current.meetUp,
      allowSale: current.allowSale, allowExchange: current.allowExchange,
      exchangeWish: current.exchangeWish, sellerType: current.sellerType, attributes: current.attributes,
      displayDays: current.displayDays, startsAt: current.startsAt?.toISOString() ?? null,
      location: location
        ? Object.fromEntries(['provinceCode', 'wardCode', 'streetAddress', 'latitude', 'longitude', 'geoSource'].map((key) => [key, location[key]]))
        : null,
    });
    const category = await assertPublishable(tx, data);
    await assertListingVideo(tx, ownerId, current.videoUrl);
    const now = new Date();
    assertNoContentFlags(acceptFlags, data.title, data.description);
    await assertNotDuplicate(tx, ownerId, data, { excludeId: id, allowDuplicate, now });
    const price = await assertPostingSlot(tx, ownerId, now, {
      categoryId: data.categoryId, subcategoryId: data.subcategoryId, attributes: data.attributes, daily: true, payWithCredits, excludeId: id,
    });
    const display = await resolveDisplay(tx, ownerId, now, category, data);
    await updateOwnedListing(tx, id, ownerId, ListingStatus.DRAFT, { status: ListingStatus.PENDING, publishedAt: now, paidCredits: price,
      condition: data.condition, flagged: isFlagged(data.title, data.description), displayDays: display.displayDays, startsAt: display.startsAt, paidDays: display.paidDays });
    await chargeListing(tx, ownerId, id, price, data.title, display);
    return listingRepository.findSelected(tx, id);
  });
  return toOwnerListingDto(listing);
}

/** Xóa nháp và ảnh của nó */
export async function deleteDraft(ownerId: string, id: string) {
  const current = await listingRepository.findOwnedDraft(id, ownerId);
  if (!current) throw new AppError(404, 'LISTING_NOT_FOUND', 'Không tìm thấy bản nháp của bạn.');
  if (!await listingRepository.deleteOwnedDraft(id, ownerId)) throw new AppError(409, 'DRAFT_CHANGED', 'Tin này không còn là bản nháp.');
  await removeStoredImages(current.images);
}
