import { Router, raw, Response, NextFunction } from 'express';
import { hasPermission, PERMISSION } from '../../../common/auth/permissions.js';
import { AppError } from '../../../common/errors/app-error.js';
import { created, ok } from '../../../common/http/response.js';
import { AuthRequest, verifyToken } from '../../../middlewares/auth.middleware.js';
import { MemoryRateStore, rateLimit } from '../../../middlewares/rate-limit.middleware.js';
import { sendStored } from '../../../common/http/stored-file.js';
import { thumbWidth } from '../../../services/storage.service.js';
import { MEDIA_AREAS, mediaPurpose, PRIVATE_AREAS, readMedia, readPrivateMedia, uploadMedia } from '../services/media.service.js';
import {
  confirmVideoUpload, createVideoUploadTicket, readFeedVideo, readFeedVideoPoster, uploadFeedVideo, VIDEO_AREA, VIDEO_MAX_BYTES,
} from '../services/feed-video.service.js';
import { videoRange } from '../video-range.js';

/** /api/v1/media: ảnh và video bài viết bảng tin, ảnh đại diện (lưu qua storage.service) */
export const mediaRouter = Router();

/**
 * Tải video bài Bảng tin. Body là byte video MP4 / MOV / WebM, tối đa 60 giây, 100 MB.
 * Trả về: 201 { videoUrl: "/api/v1/media/feed-videos/<userId>_<uuid>.<ext>", durationSeconds, bytes }.
 */
mediaRouter.post('/videos', verifyToken,
  raw({ type: ['video/mp4', 'video/quicktime', 'video/webm', 'application/octet-stream'], limit: VIDEO_MAX_BYTES }),
  async (req: AuthRequest, res, next) => {
    try { created(res, await uploadFeedVideo(req.user!.userId, req.body)); }
    catch (error) { next(error); }
  });

/** Video bài Bảng tin. Cloudinary: chuyển hướng tới bản nén ≤720p (bản gốc khi bản nén chưa xong, cache ngắn) */
/** Giấy phép tải thẳng chốt chỗ trên CDN: 40 lần / giờ cho mỗi người (một bài tối đa 10 ảnh / video) */
const ticketStore = new MemoryRateStore();
setInterval(() => ticketStore.sweep(), 10 * 60_000).unref();
const ticketLimit = rateLimit([{
  name: 'video-upload-ticket', limit: 40, windowMs: 60 * 60_000, key: (req) => (req as AuthRequest).user?.userId,
  message: 'Bạn đã tải lên quá nhiều video.',
}], ticketStore);

/**
 * Tải video thẳng lên CDN, bước 1: xin giấy phép. Body: { extension: "mp4" | "mov" | "webm" }.
 * Trả về: 201 { videoUrl, uploadUrl, fields, maxBytes, maxSeconds }: app gửi multipart tới uploadUrl gồm mọi
 * fields và trường file, rồi gọi bước 2. Lưu trên disk thì 409 DIRECT_UPLOAD_UNAVAILABLE: gửi qua POST /videos.
 */
mediaRouter.post('/videos/direct', verifyToken, ticketLimit, (req: AuthRequest, res, next) => {
  try { created(res, createVideoUploadTicket(req.user!.userId, (req.body as { extension?: unknown } | undefined)?.extension)); }
  catch (error) { next(error); }
});

/**
 * Tải video thẳng lên CDN, bước 2: báo đã gửi xong. Body: { videoUrl } (từ bước 1).
 * Server kiểm tra thời lượng / dung lượng trên CDN; sai thì xoá file và báo VIDEO_TOO_LONG / VIDEO_TOO_LARGE /
 * INVALID_VIDEO; chưa thấy file thì 409 VIDEO_NOT_UPLOADED. Trả về: 200 { videoUrl, durationSeconds, bytes }.
 */
mediaRouter.post('/videos/direct/confirm', verifyToken, async (req: AuthRequest, res, next) => {
  try { ok(res, await confirmVideoUpload(req.user!.userId, (req.body as { videoUrl?: unknown } | undefined)?.videoUrl)); }
  catch (error) { next(error); }
});

mediaRouter.get(`/${VIDEO_AREA}/:name`, async (req, res, next) => {
  try {
    const { file, final } = await readFeedVideo(String(req.params.name));
    if ('url' in file) { sendStored(req, res, file, final ? 'public, max-age=31536000, immutable' : 'public, max-age=60'); return; }
    res.setHeader('Accept-Ranges', 'bytes');
    res.setHeader('Cache-Control', 'public, max-age=31536000, immutable');
    if (!req.headers.range) { res.type(file.contentType).send(file.bytes); return; }
    const range = videoRange(req.headers.range, file.bytes.length);
    if (!range) { res.setHeader('Content-Range', `bytes */${file.bytes.length}`); res.sendStatus(416); return; }
    res.setHeader('Content-Range', `bytes ${range.start}-${range.end}/${file.bytes.length}`);
    res.status(206).type(file.contentType).send(file.bytes.subarray(range.start, range.end + 1));
  } catch (error) { next(error); }
});

/** Ảnh bìa video (khung hình Cloudinary tự chọn, JPG ≤720px): chỉ có khi lưu trên Cloudinary, disk thì 404 */
mediaRouter.get(`/${VIDEO_AREA}/:name/poster`, (req, res, next) => {
  try {
    const url = readFeedVideoPoster(String(req.params.name));
    if (!url) throw new AppError(404, 'MEDIA_NOT_FOUND', 'Không tìm thấy ảnh bìa.');
    sendStored(req, res, { url }, 'public, max-age=31536000, immutable');
  } catch (error) { next(error); }
});

/**
 * Tải ảnh lên. Body là byte ảnh JPEG/PNG/WebP, tối đa 5 MB.
 *
 * Query: purpose = feed (mặc định) | avatar | cover (ảnh bìa trang cá nhân) | verification (giấy tờ hồ sơ Đối tác, khu riêng)
 *   | support (ảnh đính kèm yêu cầu hỗ trợ, khu riêng)
 *
 * Trả về: 201 { imageUrl: "/api/v1/media/<feeds|avatars|covers|verifications|support>/<userId>_<uuid>.<ext>" }
 */
mediaRouter.post('/images', verifyToken, raw({ type: ['image/jpeg', 'image/png', 'image/webp'], limit: '5mb' }),
  async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const imageUrl = await uploadMedia(req.user!.userId, mediaPurpose(req.query.purpose), req.body);
      created(res, { imageUrl });
    } catch (error) { next(error); }
  });

/** Khu riêng và quyền admin được xem: giấy tờ hồ sơ Đối tác (admin duyệt tin), ảnh đính kèm hỗ trợ (admin hỗ trợ) */
const PRIVATE_VIEWERS = {
  [MEDIA_AREAS.verification]: PERMISSION.LISTING_MODERATE,
  [MEDIA_AREAS.support]: PERMISSION.SUPPORT_TICKET,
} as const;

/**
 * Ảnh khu riêng: chỉ chủ ảnh (tên file bắt đầu bằng userId) hoặc admin có quyền của khu đó xem được, không cache.
 * Người khác nhận 404 như ảnh không tồn tại.
 */
for (const [area, permission] of Object.entries(PRIVATE_VIEWERS)) {
  mediaRouter.get(`/${area}/:name`, verifyToken, async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { userId, role } = req.user!;
      const name = String(req.params.name);
      if (!name.startsWith(`${userId}_`) && !hasPermission(role, permission)) {
        throw new AppError(404, 'MEDIA_NOT_FOUND', 'Không tìm thấy ảnh.');
      }
      const { bytes, contentType } = await readPrivateMedia(area, name);
      res.setHeader('Cache-Control', 'private, no-store');
      res.type(contentType).send(bytes);
    } catch (error) { next(error); }
  });
}

/**
 * File ảnh. Ảnh bài viết, ảnh đại diện, ảnh bìa, ảnh banner cũ (posters) ai cũng xem được; tên file là UUID
 * nên không đoán được và có thể cache lâu. Lưu trên Cloudinary thì chuyển hướng 302 sang CDN.
 *
 * Query: w? = bề ngang cần hiển thị; trả bản thu nhỏ cỡ 240 | 480 | 960 nhỏ nhất đủ rộng
 * (lớn hơn 960 hoặc không gửi: ảnh gốc); as=url: lưu trên CDN thì trả { url } thay cho 302 (admin web)
 */
mediaRouter.get('/:area/:name', async (req, res, next) => {
  try {
    if (PRIVATE_AREAS.includes(req.params.area)) throw new AppError(404, 'MEDIA_NOT_FOUND', 'Không tìm thấy ảnh.');
    const file = await readMedia(req.params.area, req.params.name, thumbWidth(req.query.w));
    sendStored(req, res, file, 'public, max-age=31536000, immutable');
  } catch (error) { next(error); }
});
