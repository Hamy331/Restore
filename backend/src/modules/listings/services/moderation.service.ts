import { ListingStatus, Prisma } from '@prisma/client';
import { audit } from '../../../common/audit/admin-audit.js';
import { AppError } from '../../../common/errors/app-error.js';
import { ADMIN_PAGE_SIZE, changed, text } from '../../../common/validation/admin-input.js';
import { storePackageForUser, withQuotaTransaction } from '../../commerce/index.js';
import { captureListingHold, releaseListingHold } from '../../credits/index.js';
import { AdminDecisionInput, AdminListingQuery, DecisionInput, toAdminListing, toOwnerListingDto, toRevisionDto } from '../listing.dto.js';
import { contentFlags, isFlagged } from '../content-flags.js';
import { MIN_SAMPLES, priceWarning } from '../price-check.js';
import { removeStoredImages, revisionOnlyImages } from './image.service.js';
import { aiReviewFor } from './ai-review.service.js';
import { approvalWindow, categoryHasCondition } from '../listing-lifecycle.js';
import { resolveSubcategory } from '../../catalog/category-tree.js';
import { freeDaysFor } from '../display-pricing.js';
import type { ModerationAction } from '../listing.type.js';

/** Danh mục con còn hợp lệ và có tình trạng nếu danh mục (con) hỏi tình trạng */
function usableCategory(metadata: unknown, subcategoryId: string | null, condition: unknown) {
  const { child, required, metadata: effective } = resolveSubcategory(metadata, subcategoryId);
  return (!required || !!child) && (!categoryHasCondition(effective) || !!condition);
}
import * as listingRepository from '../repositories/listing.repository.js';
import { runApprovalHooks, runModeratedHooks } from './approval-hooks.js';

/**
 * Ra quyết định trên một tin trong transaction [tx], ghi AdminAudit.
 * - PENDING: APPROVE (cần ảnh, danh mục và tình trạng còn dùng), REJECT, REQUEST_CHANGES
 * - AVAILABLE: REMOVE
 * updatedAt phải khớp [expected] lúc admin mở tin (409 ADMIN_STALE nếu không).
 * Dùng ở /listings/admin, /admin/listings và khi xử lý báo cáo vi phạm.
 * Duyệt xong thì chạy các hook onListingApproved (VD chấm điểm thông báo "Báo khi có hàng").
 * Mọi quyết định chạy các hook onListingModerated (VD gửi thông báo cho người bán).
 * Tin đã duyệt có bản sửa chờ duyệt: APPROVE / REJECT / REQUEST_CHANGES áp lên bản sửa (xem moderateRevision).
 * Trả về URL ảnh không còn dùng, để xóa file sau khi transaction xong (removeStoredImages).
 */
export async function moderate(tx: Prisma.TransactionClient, actorId: string, id: string, action: ModerationAction | string,
  reason: string, expected: Date): Promise<string[]> {
  const item = await listingRepository.findForModeration(tx, id);
  if (!item) throw new AppError(404, 'LISTING_NOT_FOUND', 'Không tìm thấy tin.');
  if (item.revision?.status === 'PENDING' && action !== 'REMOVE') {
    return moderateRevision(tx, actorId, { ...item, revision: item.revision }, action, reason, expected);
  }
  const allowed = item.status === 'PENDING' ? ['APPROVE', 'REJECT', 'REQUEST_CHANGES'] : item.status === 'AVAILABLE' ? ['REMOVE'] : [];
  if (!allowed.includes(action)) throw new AppError(409, 'INVALID_DECISION', 'Tin không ở trạng thái cho phép.');
  let expiresAt: Date | undefined;
  let scheduled = false;
  let startsAt: Date | null = null;
  let refunded = 0;
  const now = new Date();
  if (action === 'APPROVE') {
    if (!item.images.length) throw new AppError(400, 'INVALID_LISTING', 'Tin cần ít nhất một ảnh.');
    const [category, condition] = await Promise.all([
      listingRepository.findActiveCategory(tx, item.categoryId ?? ''),
      item.condition ? listingRepository.findConditionPolicy(tx, item.condition) : null,
    ]);
    if (!category || !usableCategory(category.metadata, item.subcategoryId, item.condition) || condition?.active === false) {
      throw new AppError(409, 'INVALID_LISTING', 'Danh mục hoặc tình trạng không còn được sử dụng.');
    }
    // Bắt đầu tính thời gian hiển thị từ ngày hẹn (hoặc lúc duyệt nếu muộn hơn), đủ số ngày người bán chọn;
    // tin sửa lại lúc còn hạn giữ hạn cũ. Chưa tới ngày hẹn thì tin chờ (HIDDEN + startsAt), job tự hiện.
    const days = item.displayDays ?? freeDaysFor(category, (await storePackageForUser(tx, item.ownerId, now)).package);
    ({ expiresAt, startsAt, scheduled } = approvalWindow(item.expiresAt, item.startsAt, now, days));
  }
  const status = action === 'APPROVE' ? (scheduled ? ListingStatus.HIDDEN : ListingStatus.AVAILABLE) : ListingStatus.REJECTED;
  // Tin bị từ chối / gỡ không còn suất đã trả: sửa lại để đăng thì phải xin suất mới
  changed(await listingRepository.updateWhereVersion(tx, id, item.status, expected,
    { status, reviewReason: action === 'APPROVE' ? null : reason,
      ...(expiresAt ? { expiresAt, startsAt, ...(!scheduled && { publishedAt: now }) } : { paidCredits: 0 }) }));
  await audit(tx, actorId, action, 'LISTING', id, reason, { status: item.status, ...aiVerdictOf(actorId, item) }, { status }, item.ownerId);
  // Gỡ tin: bản sửa chưa duyệt (nếu có) cũng bỏ
  const removed: string[] = [];
  if (action === 'REMOVE') {
    const revision = await listingRepository.deleteRevision(tx, id);
    removed.push(...revisionOnlyImages(revision?.images ?? [], item.images));
  }
  if (action === 'APPROVE') {
    // Xu giữ khi gửi tin vượt hạn mức được trừ hẳn
    await captureListingHold(tx, id);
    await runApprovalHooks(tx, id, new Date());
  } else {
    // Từ chối khi đang chờ duyệt: hoàn xu đang giữ (đã duyệt rồi bị gỡ thì không hoàn)
    refunded = await releaseListingHold(tx, id, `Hoàn xu · tin bị từ chối: ${item.title}`.slice(0, 200));
  }
  await runModeratedHooks(tx, { listingId: id, ownerId: item.ownerId, title: item.title, image: item.images[0] ?? null,
    action, reason, edit: false, scheduled, refunded });
  return removed;
}

/**
 * Kết luận của AI (OK | SUSPECT | UNKNOWN, null khi AI chưa xem bản hiện tại) và lý do lúc admin quyết định, ghi vào
 * before của AdminAudit để trang AI đếm số lần admin đảo kết quả AI. Hệ thống tự duyệt thì không ghi.
 */
function aiVerdictOf(actorId: string, row: Parameters<typeof aiReviewFor>[0]) {
  if (actorId === AUTO_APPROVER) return {};
  const review = aiReviewFor(row);
  return { aiVerdict: review?.verdict ?? null, ...(review?.reason && { aiReason: review.reason.slice(0, 300) }) };
}

type ModerationItem = NonNullable<Awaited<ReturnType<typeof listingRepository.findForModeration>>>;

/**
 * Duyệt bản sửa của tin đã duyệt (tin vẫn hiện bản cũ trong lúc chờ). updatedAt phải khớp updatedAt
 * của bản sửa lúc admin mở (409 ADMIN_STALE nếu người bán vừa sửa tiếp).
 * - APPROVE: nội dung + ảnh bản sửa thay vào tin; trạng thái, hạn hiển thị, xu đã trả, đẩy tin, Hot sale giữ nguyên.
 * - REJECT / REQUEST_CHANGES: bản sửa thành REJECTED kèm lý do, tin giữ nguyên bản cũ.
 */
async function moderateRevision(tx: Prisma.TransactionClient, actorId: string,
  item: ModerationItem & { revision: NonNullable<ModerationItem['revision']> }, action: string, reason: string,
  expected: Date): Promise<string[]> {
  const { revision } = item;
  if (!['APPROVE', 'REJECT', 'REQUEST_CHANGES'].includes(action)) {
    throw new AppError(409, 'INVALID_DECISION', 'Tin không ở trạng thái cho phép.');
  }
  if (action !== 'APPROVE') {
    changed(await listingRepository.rejectRevision(tx, item.id, expected, reason));
    await audit(tx, actorId, `${action}_EDIT`, 'LISTING', item.id, reason, { edit: 'PENDING', ...aiVerdictOf(actorId, revision) },
      { edit: 'REJECTED' }, item.ownerId);
    await runModeratedHooks(tx, { listingId: item.id, ownerId: item.ownerId, title: revision.title,
      image: revision.images[0] ?? item.images[0] ?? null, action, reason, edit: true, scheduled: false });
    return [];
  }
  if (!revision.images.length) throw new AppError(400, 'INVALID_LISTING', 'Tin cần ít nhất một ảnh.');
  const [category, condition] = await Promise.all([
    listingRepository.findActiveCategory(tx, item.categoryId ?? ''),
    revision.condition ? listingRepository.findConditionPolicy(tx, revision.condition) : null,
  ]);
  if (!category || !usableCategory(category.metadata, item.subcategoryId, revision.condition) || condition?.active === false) {
    throw new AppError(409, 'INVALID_LISTING', 'Danh mục hoặc tình trạng không còn được sử dụng.');
  }
  changed(await listingRepository.applyRevision(tx, item.id, item.status, expected, {
    title: revision.title, description: revision.description, price: revision.price,
    isNegotiable: revision.isNegotiable, isFree: revision.isFree, multipleUnits: revision.multipleUnits, meetUp: revision.meetUp,
    condition: revision.condition, allowSale: revision.allowSale,
    allowExchange: revision.allowExchange, exchangeWish: revision.exchangeWish,
    attributes: revision.attributes as Prisma.InputJsonValue, location: (revision.location ?? Prisma.JsonNull) as Prisma.InputJsonValue,
    images: revision.images, videoUrl: revision.videoUrl, flagged: isFlagged(revision.title, revision.description),
    aiAssisted: revision.aiAssisted,
  }));
  await audit(tx, actorId, 'APPROVE_EDIT', 'LISTING', item.id, reason,
    { title: item.title, edit: 'PENDING', ...aiVerdictOf(actorId, revision) }, { title: revision.title, edit: 'APPROVED' }, item.ownerId);
  const priceDrop = item.status === ListingStatus.AVAILABLE && revision.price.lessThan(item.price)
    ? { from: item.price.toFixed(0), to: revision.price.toFixed(0) } : undefined;
  await runModeratedHooks(tx, { listingId: item.id, ownerId: item.ownerId, title: revision.title,
    image: revision.images[0] ?? null, action, reason, edit: true, scheduled: false, priceDrop });
  // Ảnh cũ không còn trong bản mới
  return item.images.filter((url) => !revision.images.includes(url));
}

/* ---------- Tự duyệt ---------- */

/** Người duyệt ghi ở nhật ký quản trị khi hệ thống tự duyệt */
export const AUTO_APPROVER = 'Hệ thống';

type AutoApproveCandidate = { id: string; ownerId: string; categoryId: string | null; title: string; description: string;
  price: { toString(): string }; flagged: boolean; videoUrl: string | null; version: Date };

/**
 * Tự duyệt tin / bản sửa đơn giản sau khi AI xem ảnh và thấy bình thường (gọi từ job AI xem tin chờ duyệt).
 * Chỉ duyệt khi: không có cờ nội dung (lúc gửi và quét lại theo luật hiện tại), không có video (AI chưa xem video),
 * giá không bất thường, người đăng không bị từ chối / gỡ tin trong 30 ngày. Không đủ điều kiện hoặc lỗi
 * (VD người bán vừa sửa tiếp, danh mục đã tắt) thì để admin duyệt tay. Trả về true khi đã duyệt.
 */
export async function autoApprove(item: AutoApproveCandidate) {
  if (item.flagged || item.videoUrl || contentFlags(item.title, item.description).length) return false;
  const [history, typical] = await Promise.all([listingRepository.findSellerHistory([item.ownerId]),
    listingRepository.findTypicalPrices([item.categoryId], MIN_SAMPLES)]);
  if ((history.get(item.ownerId)?.recentStrikes ?? 0) > 0 || priceWarning(item.price, typical.get(item.categoryId ?? ''))) return false;
  try {
    const removed = await withQuotaTransaction((tx) => moderate(tx, AUTO_APPROVER, item.id, 'APPROVE',
      'Tự duyệt: nội dung không bị gắn cờ, AI xem ảnh không thấy hàng cấm.', item.version));
    await removeStoredImages(removed);
    return true;
  } catch (error) {
    console.warn('[listings:auto-approve]', error instanceof AppError ? error.code : 'AUTO_APPROVE_FAILED');
    return false;
  }
}

/* ---------- /listings/admin ---------- */

/** Duyệt hoặc từ chối tin đang chờ; updatedAt phải khớp lúc admin mở tin */
export async function decide(actorId: string, id: string, { decision, reason, expectedUpdatedAt }: DecisionInput) {
  const removed = await withQuotaTransaction((tx) => moderate(tx, actorId, id, decision === 'APPROVED' ? 'APPROVE' : 'REJECT',
    text(reason, 'reason', decision === 'APPROVED' ? 0 : 5, 300), expectedUpdatedAt));
  await removeStoredImages(removed);
}

/**
 * Tối đa 100 tin chờ duyệt, gửi sớm trước, rồi tối đa 100 bản sửa của tin đã duyệt.
 * Bản sửa: nội dung là bản sửa, edit = true (tin mới không có trường này), current = nội dung đang hiển thị để so sánh,
 * updatedAt = updatedAt của bản sửa (gửi lại khi ra quyết định).
 */
export async function listPending() {
  const [listings, edits] = await Promise.all([listingRepository.findPending(), listingRepository.findPendingRevisions()]);
  return [
    ...listings.map(toOwnerListingDto),
    ...edits.map(({ revision, ...listing }) => {
      const current = toOwnerListingDto(listing);
      const { status: _status, submittedAt, updatedAt, reviewReason: _reason, ...content } = toRevisionDto(revision!);
      return { ...current, ...content, updatedAt, submittedAt, edit: true,
        current: { title: current.title, description: current.description, price: current.price,
          isNegotiable: current.isNegotiable, isFree: current.isFree, multipleUnits: current.multipleUnits, meetUp: current.meetUp,
          condition: current.condition, allowSale: current.allowSale,
          allowExchange: current.allowExchange, exchangeWish: current.exchangeWish, attributes: current.attributes,
          location: current.location, images: current.images, videoUrl: current.videoUrl } };
    }),
  ];
}

/* ---------- /admin/listings ---------- */

/**
 * Mọi tin, lọc trạng thái / tiêu đề / có bản sửa chờ duyệt, 25 tin mỗi trang. Tin đã duyệt có bản sửa thì thêm
 * pendingEdit { status, title, price, ..., updatedAt } (ra quyết định trên bản sửa thì gửi updatedAt của bản sửa)
 * và current { title, description, price, ..., images }: nội dung đang hiển thị, để so với bản sửa.
 * flags (và pendingEdit.flags): cờ nội dung tự động (số điện thoại, link, hàng cấm), quét lại theo luật hiện tại.
 * flagged (và pendingEdit.flagged): nội dung bị gắn cờ lúc gửi duyệt, tức người đăng đã được cảnh báo và vẫn gửi.
 * Query flagged: chỉ tin có flagged, tính cả bản sửa đang chờ duyệt. owner.history { rejected, changesRequested, removed, recentStrikes }: số lần tin của
 * người đăng bị từ chối / yêu cầu sửa / gỡ, và số lần bị từ chối / gỡ trong 30 ngày (từ 3 là tái phạm).
 * Query offender: chỉ tin của người đăng tái phạm.
 * aiReview (và pendingEdit.aiReview): null (chưa xem / đang xem lại) hoặc { verdict: OK | SUSPECT | UNKNOWN, reason, checkedAt }:
 * AI xem ảnh và nội dung lúc chờ duyệt (khi bật AI). Query ai: chỉ tin AI nghi là hàng cấm.
 * priceWarning (và pendingEdit.priceWarning): null hoặc { reason: TOO_LOW } (dưới 10.000đ) | { reason: BELOW_TYPICAL,
 * typical } (dưới 1/10 giá thường gặp của chuyên mục, cần từ 20 tin có giá).
 */
export async function listForAdmin({ status, q, tier, edit, flagged, ai, offender, page }: AdminListingQuery) {
  const ownerIds = offender ? await listingRepository.findRepeatOffenders() : undefined;
  const [rows, total] = await listingRepository.findAdminPage({ status, q, tier, edit, flagged, ai, ownerIds }, (page - 1) * ADMIN_PAGE_SIZE, ADMIN_PAGE_SIZE);
  const [history, typical] = await Promise.all([listingRepository.findSellerHistory(rows.map((row) => row.ownerId)),
    listingRepository.findTypicalPrices(rows.map((row) => row.categoryId), MIN_SAMPLES)]);
  const items = rows.map(({ revision, isNegotiable, isFree, multipleUnits, meetUp, allowSale, allowExchange, exchangeWish, attributes, location, ...item }) => ({
    ...withHistory(toAdminListing(item), history), flags: contentFlags(item.title, item.description),
    priceWarning: priceWarning(item.price, typical.get(item.categoryId ?? '')), aiReview: aiReviewFor(item),
    ...(revision && {
      pendingEdit: { ...toRevisionDto(revision), flags: contentFlags(revision.title, revision.description), aiReview: aiReviewFor(revision),
        priceWarning: priceWarning(revision.price, typical.get(item.categoryId ?? '')) },
      current: { title: item.title, description: item.description, price: item.price.toString(),
        isNegotiable, isFree, multipleUnits, meetUp, condition: item.condition,
        allowSale, allowExchange,
        exchangeWish, attributes, location, images: item.images, videoUrl: item.videoUrl },
    }),
  }));
  return { items, total, page };
}

/** Quyết định của admin trên một tin bất kỳ */
export async function adminDecide(actorId: string, id: string, { action, reason, expectedUpdatedAt }: AdminDecisionInput) {
  const removed = await withQuotaTransaction((tx) => moderate(tx, actorId, id, action, reason, expectedUpdatedAt));
  await removeStoredImages(removed);
  return { updated: true };
}

/** Tin cho trang quản trị (null nếu không có) */
export async function getAdminListing(id: string) {
  const row = await listingRepository.findAdminListing(id);
  if (!row) return row;
  const [history, typical] = await Promise.all([listingRepository.findSellerHistory([row.ownerId]),
    listingRepository.findTypicalPrices([row.categoryId], MIN_SAMPLES)]);
  return { ...withHistory(toAdminListing(row), history), flags: contentFlags(row.title, row.description),
    priceWarning: priceWarning(row.price, typical.get(row.categoryId ?? '')), aiReview: aiReviewFor(row) };
}

/** Lịch sử vi phạm của người đăng tin [id]: số lần bị từ chối / yêu cầu sửa / gỡ và 5 lần gần nhất kèm lý do */
export async function getSellerHistory(id: string) {
  const row = await listingRepository.findOwnerId(id);
  if (!row) throw new AppError(404, 'LISTING_NOT_FOUND', 'Không tìm thấy tin.');
  const [history, recent] = await Promise.all([listingRepository.findSellerHistory([row.ownerId]), listingRepository.findRecentStrikes(row.ownerId)]);
  return { ...(history.get(row.ownerId) ?? listingRepository.NO_HISTORY), recent };
}

/** Gắn owner.history { rejected, changesRequested, removed }: số lần tin của người đăng không được duyệt / bị gỡ */
function withHistory<T extends { ownerId: string; owner?: object }>(item: T, history: Map<string, listingRepository.SellerHistory>) {
  return { ...item, ...(item.owner && { owner: { ...item.owner,
    history: history.get(item.ownerId) ?? listingRepository.NO_HISTORY } }) };
}
