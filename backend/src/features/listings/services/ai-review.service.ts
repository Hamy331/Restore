import { createHash } from 'node:crypto';
import type { Prisma } from '@prisma/client';
import { contentTypeOf, getObject } from '../../../services/storage.service.js';
import type { GeminiProvider } from '../../ai/shared/gemini.provider.js';
import type { ListingInspection } from '../../ai/review/review.type.js';
import { AI_MAX_IMAGES, inspectListing } from '../../ai/review/review.service.js';
import { IMAGE_NAME, IMAGE_PREFIX } from '../listing.type.js';
import * as aiReviewRepository from '../repositories/ai-review.repository.js';
import { autoApprove, autoRefuse } from './moderation.service.js';

/*
 * AI xem ảnh và nội dung tin / bản sửa đang chờ duyệt, lưu kết quả vào aiReview để admin tham khảo.
 * hash = md5 của tiêu đề, mô tả và ảnh lúc xem: nội dung đổi thì kết quả cũ không còn hiện và được xem lại.
 * AI thấy bình thường và xem được hết ảnh đã gửi thì thử tự duyệt tin đơn giản (autoApprove). Ảnh không khớp
 * tiêu đề / danh mục (MISMATCH) thì để admin duyệt tay. Vi phạm rõ ràng (SĐT / link, hoặc từ hàng cấm mà AI cũng thấy
 * hàng cấm) thì tự từ chối và báo người đăng (autoRefuse).
 */

/** Kết quả lưu ở Listing.aiReview / ListingRevision.aiReview; images: số ảnh AI xem được (kết quả cũ không có) */
type StoredReview = { hash: string; verdict: AiVerdict; reason: string; checkedAt: string; images?: number };
/**
 * Kết quả trả cho trang quản trị: OK, SUSPECT (nghi hàng cấm, kèm lý do), MISMATCH (ảnh không khớp tiêu đề hoặc
 * danh mục, kèm lý do), UNKNOWN (AI không trả lời được)
 */
export type AiReview = Omit<StoredReview, 'hash'>;

export type AiVerdict = 'OK' | 'SUSPECT' | 'MISMATCH' | 'UNKNOWN';

/** Kết luận từ kết quả AI; hàng cấm xếp trước ảnh không khớp */
export const verdictOf = (result: ListingInspection | null): AiVerdict =>
  !result ? 'UNKNOWN' : result.prohibited ? 'SUSPECT' : result.mismatch ? 'MISMATCH' : 'OK';

/** Ảnh gửi AI không quá ngần này byte tổng cộng (giới hạn yêu cầu của Gemini là 20 MB sau base64) */
const MAX_IMAGE_BYTES = 8 * 1024 * 1024;

/** Cùng công thức với md5(...) trong SQL của aiReviewRepository.findPendingReviews */
const contentHash = ({ title, description, images }: { title: string; description: string; images: string[] }) =>
  createHash('md5').update(`${title}\n${description}\n${images.join(' ')}`).digest('hex');

/** Kết quả AI cho admin; null khi chưa xem hoặc nội dung đã đổi từ lúc xem (đang chờ xem lại) */
export function aiReviewFor(row: { title: string; description: string; images: string[]; aiReview?: Prisma.JsonValue }): AiReview | null {
  const review = row.aiReview as StoredReview | null | undefined;
  if (!review || review.hash !== contentHash(row)) return null;
  const { hash: _hash, ...rest } = review;
  return rest;
}

/** Ảnh đầu của tin đọc được từ storage, tối đa AI_MAX_IMAGES ảnh và MAX_IMAGE_BYTES */
async function readImages(urls: string[]) {
  const images: { mimeType: string; data: Buffer }[] = [];
  let total = 0;
  for (const url of urls) {
    const name = url.slice(IMAGE_PREFIX.length);
    if (images.length >= AI_MAX_IMAGES || !url.startsWith(IMAGE_PREFIX) || !IMAGE_NAME.test(name)) continue;
    const data = await getObject('listings', name).catch(() => null);
    if (!data || total + data.length > MAX_IMAGE_BYTES) continue;
    total += data.length;
    images.push({ mimeType: contentTypeOf(name), data });
  }
  return images;
}

/**
 * Xem [batch] tin / bản sửa chờ duyệt chưa có kết quả (hoặc đã đổi nội dung), gửi sớm trước; trả về số mục đã xem.
 * Tin vi phạm rõ ràng thì tự từ chối, tin AI thấy bình thường thì thử tự duyệt (một lần cho mỗi nội dung, vì lượt sau không xem lại).
 * Lỗi nhà cung cấp (hạn mức, mạng) ném ra để dừng lượt này, lượt sau thử lại.
 */
export async function reviewPendingListings(provider: GeminiProvider, batch = 5) {
  const rows = await aiReviewRepository.findPendingReviews(batch);
  for (const row of rows) {
    const images = await readImages(row.images);
    const result = await inspectListing(provider, images,
      { category: row.category, title: row.title, description: row.description }, AbortSignal.timeout(60_000));
    const review: StoredReview = {
      hash: row.hash, verdict: verdictOf(result),
      reason: result?.reason ?? '', checkedAt: new Date().toISOString(), images: images.length,
    };
    // SQL thô để không đổi updatedAt: admin dùng updatedAt để biết tin có bị sửa từ lúc mở không
    if (row.kind === 'LISTING') {
      await aiReviewRepository.saveListingReview(row.id, review);
    } else {
      await aiReviewRepository.saveRevisionReview(row.id, review);
    }
    // AI bị chặn không xem được (blocked) thì không tính là AI đã kết luận hàng cấm
    if (await autoRefuse(row, !!result?.prohibited && !result.blocked, review.reason)) continue;
    // Chỉ tự duyệt khi AI xem được mọi ảnh đã gửi (ảnh không đọc được thì để admin xem)
    if (review.verdict === 'OK' && images.length > 0 && images.length === Math.min(row.images.length, AI_MAX_IMAGES)) {
      await autoApprove(row);
    }
  }
  return rows.length;
}
