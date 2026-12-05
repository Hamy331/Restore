import { z } from 'zod';
import { version } from '../../common/validation/admin-input.js';
import { oneOf, optionalIsoDate, optionalStr, str, strictBody } from '../../common/validation/schemas.js';
import { POSTER_RULES, REJECT_REASONS, type PosterPackageDays } from './poster.rules.js';

/** Gói thuê: 3, 7 hoặc 14 ngày */
const packageDays = z.unknown().transform((value, ctx): PosterPackageDays => {
  const days = Number(value);
  if ((POSTER_RULES.packages as readonly number[]).includes(days)) return days as PosterPackageDays;
  ctx.addIssue({ code: 'custom', message: `Gói poster ${POSTER_RULES.packages.join(', ')} ngày.`, params: { field: 'days' } });
  return z.NEVER;
});

/** Liên kết tin: không gửi = giữ nguyên, null hoặc rỗng = mở trang cá nhân của Đối tác */
const listingId = z.unknown().optional().transform((value, ctx): string | null | undefined => {
  if (value === undefined) return undefined;
  if (value === null || value === '') return null;
  if (typeof value !== 'string' || value.trim().length > 64) {
    ctx.addIssue({ code: 'custom', message: 'listingId phải là chuỗi tối đa 64 ký tự.', params: { field: 'listingId' } });
    return z.NEVER;
  }
  return value.trim();
});

/** Thuê poster: title, imageUrl (ảnh tải lên qua /media/images?purpose=poster), listingId?, startsAt? (mặc định bây giờ), days (3 | 7 | 14) */
export const posterCreateBody = strictBody({
  title: str('title', { max: 80 }),
  imageUrl: str('imageUrl', { max: 300 }),
  listingId,
  startsAt: optionalIsoDate('startsAt'),
  days: packageDays,
});

/** Sửa poster đang chờ duyệt: title?, imageUrl?, listingId? (ngày chạy và gói không đổi được vì đã giữ chỗ và trả xu) */
export const posterUpdateBody = strictBody({
  title: optionalStr('title', { max: 80 }),
  imageUrl: optionalStr('imageUrl', { max: 300 }),
  listingId,
});

/** Kiểm tra chỗ trống: startsAt? (mặc định bây giờ), days (3 | 7 | 14) */
export const posterAvailabilityQuery = z.object({ startsAt: optionalIsoDate('startsAt'), days: packageDays });

/** Query danh sách duyệt của admin: status (mặc định PENDING) */
export const adminPosterQuery = z.object({
  status: oneOf('status', ['PENDING', 'APPROVED', 'REJECTED', 'STOPPED', 'ALL'] as const, 'PENDING'),
});

/** updatedAt lúc admin đọc poster: Đối tác sửa poster sau đó thì 409 ADMIN_STALE, không duyệt nhầm bản admin chưa xem */
const posterVersion = z.unknown().transform((value) => version(value));

/** Admin duyệt: updatedAt */
export const posterApproveBody = strictBody({ updatedAt: posterVersion });

/** Admin từ chối: reason (bắt buộc), note (bắt buộc khi reason = OTHER), updatedAt */
export const posterRejectBody = strictBody({
  reason: oneOf('reason', REJECT_REASONS),
  note: optionalStr('note', { max: 300 }),
  updatedAt: posterVersion,
});

export type PosterCreateBody = z.infer<typeof posterCreateBody>;
export type PosterUpdateBody = z.infer<typeof posterUpdateBody>;
export type PosterAvailabilityQuery = z.infer<typeof posterAvailabilityQuery>;
export type AdminPosterQuery = z.infer<typeof adminPosterQuery>;
export type PosterApproveBody = z.infer<typeof posterApproveBody>;
export type PosterRejectBody = z.infer<typeof posterRejectBody>;
