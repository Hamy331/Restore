import { isMediaUrl } from '../media/services/media.service.js';
import { isFeedVideoUrl } from '../media/services/feed-video.service.js';
import { AppError } from '../../common/errors/app-error.js';
export const id = (v: unknown): string => {
  if (typeof v !== 'string' || !/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(v)) throw new AppError(400, 'INVALID_ID', 'Invalid ID');
  return v;
};
export function searchQuery(value: unknown): string {
  if (value === undefined) return '';
  if (typeof value !== 'string' || value.trim().length > 200) {
    throw new AppError(400, 'INVALID_SEARCH', 'Search must contain at most 200 characters');
  }
  return value.trim();
}
export function page(q: Record<string, unknown>) {
  const limit = q.limit === undefined ? 20 : Number(q.limit);
  if (!Number.isInteger(limit) || limit < 1 || limit > 50) throw new AppError(400, 'INVALID_LIMIT', 'Limit must be 1–50');
  let after: { createdAt: Date; id: string } | undefined;
  if (q.cursor !== undefined) {
    try {
      if (typeof q.cursor !== 'string' || q.cursor.length > 300) throw Error();
      const c = JSON.parse(Buffer.from(q.cursor, 'base64url').toString());
      after = { id: id(c.id), createdAt: new Date(c.createdAt) };
      if (!Number.isFinite(after.createdAt.getTime())) throw Error();
    } catch { throw new AppError(400, 'INVALID_CURSOR', 'Invalid cursor'); }
  }
  return { limit, after };
}
/** Số ảnh / video tối đa của một bài viết */
export const MAX_POST_MEDIA = 10;

export type FeedMedia = { type: 'IMAGE' | 'VIDEO'; url: string };

function text(b: Record<string, unknown>) {
  const value = b.text ?? '';
  if (typeof value !== 'string' || value.length > 2000) throw new AppError(422, 'INVALID_TEXT', 'Text must contain at most 2000 characters');
  return value.trim();
}

function image(url: unknown) {
  if (!isMediaUrl(url, 'feed')) throw new AppError(422, 'INVALID_IMAGE', 'Invalid uploaded image');
  return url as string;
}

function video(url: unknown) {
  if (!isFeedVideoUrl(url)) throw new AppError(422, 'INVALID_VIDEO', 'Invalid uploaded video');
  return url as string;
}

/**
 * Ảnh / video của bài: media [{ type: IMAGE | VIDEO, url }] (tối đa MAX_POST_MEDIA, không trùng), hoặc imageUrl / videoUrl
 * của app cũ (một ảnh hoặc một video). Gửi cả hai kiểu thì 422 INVALID_FIELDS.
 */
function media(b: Record<string, unknown>): FeedMedia[] {
  const legacy = b.imageUrl != null || b.videoUrl != null;
  if (b.media === undefined) {
    if (b.imageUrl != null && b.videoUrl != null) throw new AppError(422, 'IMAGE_AND_VIDEO', 'Send several items in media');
    if (b.imageUrl != null) return [{ type: 'IMAGE', url: image(b.imageUrl) }];
    if (b.videoUrl != null) return [{ type: 'VIDEO', url: video(b.videoUrl) }];
    return [];
  }
  if (legacy) throw new AppError(422, 'INVALID_FIELDS', 'Send media or imageUrl / videoUrl, not both');
  if (!Array.isArray(b.media)) throw new AppError(422, 'INVALID_MEDIA', 'media must be a list');
  if (b.media.length > MAX_POST_MEDIA) {
    throw new AppError(422, 'TOO_MANY_MEDIA', `A post has at most ${MAX_POST_MEDIA} photos or videos`, 'media', { max: MAX_POST_MEDIA });
  }
  const items = b.media.map((item): FeedMedia => {
    const { type, url, ...extra } = (item && typeof item === 'object' ? item : {}) as Record<string, unknown>;
    if (Object.keys(extra).length) throw new AppError(422, 'INVALID_MEDIA', 'Unexpected media fields');
    if (type === 'IMAGE') return { type, url: image(url) };
    if (type === 'VIDEO') return { type, url: video(url) };
    throw new AppError(422, 'INVALID_MEDIA', 'Media type must be IMAGE or VIDEO');
  });
  if (new Set(items.map((item) => item.url)).size !== items.length) throw new AppError(422, 'DUPLICATE_MEDIA', 'Each photo or video once');
  return items;
}

const listing = (b: Record<string, unknown>) => (b.listingId == null ? null : id(b.listingId));

/** Body đăng bài: { text?, media? [{ type, url }] | imageUrl? | videoUrl? (app cũ), listingId? }; cần chữ hoặc media */
export function input(body: unknown): { text: string; media: FeedMedia[]; listingId: string | null };
/** Body bình luận: { text?, imageUrl?, parentId? }; cần chữ hoặc ảnh */
export function input(body: unknown, comment: true): { text: string; imageUrl: string | null; listingId: null; parentId: string | null };
export function input(body: unknown, comment = false) {
  if (!body || typeof body !== 'object' || Array.isArray(body)) throw new AppError(422, 'INVALID_BODY', 'Invalid body');
  const b = body as Record<string, unknown>;
  const keys = comment ? ['text', 'imageUrl', 'parentId'] : ['text', 'media', 'imageUrl', 'videoUrl', 'listingId'];
  if (Object.keys(b).some(k => !keys.includes(k))) throw new AppError(422, 'INVALID_FIELDS', 'Unexpected fields');
  if (comment) {
    const imageUrl = b.imageUrl == null ? null : image(b.imageUrl);
    const value = text(b);
    if (!value && !imageUrl) throw new AppError(422, 'EMPTY_POST', 'Text or image required');
    return { text: value, imageUrl, listingId: null, parentId: b.parentId == null ? null : id(b.parentId) };
  }
  const value = text(b);
  const items = media(b);
  if (!value && !items.length) throw new AppError(422, 'EMPTY_POST', 'Text, image or video required');
  return { text: value, media: items, listingId: listing(b) };
}
