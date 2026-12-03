import express, { Router } from 'express';
import { PERMISSION } from '../../../common/auth/permissions.js';
import { optionalAuth, requirePermission, type AuthRequest } from '../../../middlewares/auth.middleware.js';
import { MemoryRateStore, rateLimit } from '../../../middlewares/rate-limit.middleware.js';
import { validate } from '../../../middlewares/validate.middleware.js';
import * as imageController from '../controllers/image.controller.js';
import { aiComposeBody, composeIdParams, listingIdParams, mediaParams } from '../listing.validator.js';
import { requireAiFeature } from '../../ai/usage/ai-feature.middleware.js';
import { recordUserRateLimit } from '../../ai/usage/ai-usage.service.js';

/** Ảnh tin đăng, gắn tại /api/v1/listings */
const imageRouter = Router();
const manageOwn = requirePermission(PERMISSION.LISTING_MANAGE_OWN);

/** AI soạn tin tốn hạn mức Gemini: 20 lần / giờ cho mỗi người */
const composeStore = new MemoryRateStore();
setInterval(() => composeStore.sweep(), 10 * 60_000).unref();
const composeLimit = rateLimit([{
  name: 'ai-compose', limit: 20, windowMs: 60 * 60_000, key: (req) => (req as AuthRequest).user?.userId,
  message: 'Bạn đã dùng AI soạn tin quá nhiều lần.',
  // Admin xem ai chạm giới hạn nhiều trên trang AI
  onBlocked: (req) => recordUserRateLimit('compose', (req as AuthRequest).user?.userId),
}], composeStore);

/**
 * File ảnh tin. Tin đang hiển thị thì ai cũng xem được; tin khác chỉ chủ tin và người kiểm duyệt
 *
 * Path params:
 *  - filename: string - "<uuid>.jpg|png|webp"
 *
 * Query:
 *  - w?: number - bề ngang cần hiển thị; trả thumbnail WebP cỡ 240 | 480 | 960 nhỏ nhất đủ rộng
 *    (lớn hơn 960 hoặc không gửi: ảnh gốc)
 *  - as?: "url" - lưu trên CDN thì trả { url } (URL có chữ ký) thay cho 302; admin web dùng
 *
 * Trả về: file ảnh, hoặc 302 sang CDN (Cache-Control: private, max-age=604800, immutable)
 */
imageRouter.get('/media/:filename', optionalAuth, validate({ params: mediaParams }), imageController.read);

/**
 * Thêm ảnh vào cuối danh sách (tối đa 20 ảnh, 5 MB). Tin không phải nháp quay lại chờ duyệt
 *
 * Header: Content-Type: image/jpeg | image/png | image/webp, body là byte ảnh
 *
 * Path params:
 *  - id: string - mã tin
 *
 * Trả về: 201 { url }
 */
imageRouter.post(
  '/:id/images',
  manageOwn,
  express.raw({ type: () => true, limit: '5mb' }),
  validate({ params: listingIdParams }),
  imageController.add,
);

/**
 * AI soạn tiêu đề, mô tả và các trường dễ (chọn trong danh sách / chữ ngắn, trừ bảo hành và xuất xứ) của danh mục
 * con đã chọn, từ tối đa 3 ảnh và lời kể của người bán; xem món có phải hàng cấm không. Không lưu tin.
 * Chỉ là gợi ý cho người bán xem lại. 20 lần / giờ mỗi người, bấm lần nào tính lần đó.
 *
 * Body (JSON, tối đa 12 MB):
 *  - images: { mimeType: image/jpeg | image/png | image/webp, data: base64 }[] - 1 đến 3 ảnh, mỗi ảnh tối đa 5 MB;
 *    tổng quá 8 MB thì bỏ các ảnh sau
 *  - categoryId: string, subcategoryId?: string - danh mục đã chọn (bắt buộc chọn con khi danh mục có chia con)
 *  - note?: string - lời kể ngắn về món đồ; quá 300 ký tự thì cắt, có câu ra lệnh cho AI thì bỏ qua
 *
 * Trả về: { composeId, categoryMatch (false: ảnh không hợp danh mục, không có gợi ý), title, description,
 *   attributes: { [key]: { value, from: photo | note } }, prohibited (nghi hàng cấm: không có gợi ý),
 *   reason (lý do khi prohibited), noteIgnored (lời kể bị bỏ qua) }
 * Lỗi: 400 INVALID_IMAGE / INVALID_CATEGORY, 503 AI_DISABLED (admin tắt) / AI_NOT_CONFIGURED / AI_NO_ANSWER /
 *   AI_UNAVAILABLE / AI_PROVIDER_RATE_LIMIT, 429 khi dùng quá nhiều
 */
imageRouter.post(
  '/ai/compose',
  manageOwn,
  // Kiểm tra công tắc trước giới hạn: tính năng đang tắt thì không tính lượt
  requireAiFeature('compose'),
  composeLimit,
  // Đọc body sau khi qua giới hạn: người bị chặn không tốn công giải mã ảnh (app.ts bỏ qua JSON chung cho đường này)
  express.json({ limit: '12mb' }),
  validate({ body: aiComposeBody }),
  imageController.compose,
);

/**
 * Người bán bấm "Dùng" gợi ý của một lượt soạn (để admin đo tỉ lệ gợi ý được dùng)
 *
 * Path params:
 *  - id: string - composeId
 *
 * Trả về: { applied: true }. Lỗi 404 AI_COMPOSE_NOT_FOUND
 */
imageRouter.post('/ai/compose/:id/applied', manageOwn, validate({ params: composeIdParams }), imageController.composeApplied);

/**
 * Sắp xếp lại hoặc bỏ bớt ảnh (chỉ gồm ảnh đang có); file ảnh bị bỏ được xóa
 *
 * Path params:
 *  - id: string - mã tin
 *
 * Body:
 *  - images: string[] - URL ảnh theo thứ tự mới
 *
 * Trả về: { images }
 */
imageRouter.put('/:id/images', manageOwn, validate({ params: listingIdParams }), imageController.reorder);

export default imageRouter;
