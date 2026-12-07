import { Prisma } from '@prisma/client';
import { postInclude } from './repositories/feed.repository.js';
import { sellerBadges } from '../partners/seller-badges.js';
import type { FeedMedia } from './feed.validator.js';
import { feedVideoPosterUrl } from '../media/services/feed-video.service.js';
type PostRow = Prisma.FeedPostGetPayload<{ include: ReturnType<typeof postInclude> }>;
/** Tác giả bài viết: nhãn isProfessional / isPartner như trên tin, isAdmin khi là admin RoundStore */
function toAuthor({ id, fullName, avatarUrl, role, professionalSubscription, partnerApplication, storeSubscription }: PostRow['author']) {
  const { isProfessional, isPartner } = sellerBadges({ professionalSubscription, partnerApplication, storeSubscription });
  return { id, fullName, avatarUrl, isProfessional, isPartner, isAdmin: role === 'ADMIN' };
}
/** Danh sách ảnh / video đã lưu của bài (cột JSON) */
export const postMedia = (value: Prisma.JsonValue): FeedMedia[] =>
  Array.isArray(value) ? (value as FeedMedia[]).filter((item) => item && (item.type === 'IMAGE' || item.type === 'VIDEO')) : [];

/** Media trả cho app: video có thêm posterUrl (ảnh bìa) khi lưu trên Cloudinary */
const withPoster = (item: FeedMedia) => {
  const posterUrl = item.type === 'VIDEO' ? feedVideoPosterUrl(item.url) : null;
  return posterUrl ? { ...item, posterUrl } : item;
};

/**
 * Bài viết: media [{ type, url, posterUrl? }] theo thứ tự hiển thị; imageUrl / videoUrl (ảnh / video đầu tiên) giữ cho app cũ
 * chỉ hiện một
 */
export function serialize(p: PostRow, userId: string) {
  const media = postMedia(p.media).map(withPoster);
  const first = (type: FeedMedia['type']) => media.find((item) => item.type === type)?.url ?? null;
  return { id: p.id, text: p.text, media, imageUrl: first('IMAGE'), videoUrl: first('VIDEO'), createdAt: p.createdAt, author: toAuthor(p.author), isMine: p.authorId === userId, isFollowingAuthor: !!p.author.followers.length, likedByMe: !!p.likes.length, likeCount: p._count.likes, commentCount: p._count.comments, listing: p.listing?.status === 'AVAILABLE' && p.listing.owner.status === 'ACTIVE' ? { id: p.listing.id, title: p.listing.title, price: p.listing.price.toString(), imageUrl: p.listing.images[0] ?? null } : null };
}
export function slice<T extends { id: string; createdAt: Date }>(rows: T[], limit: number) {
  const items = rows.slice(0, limit), last = items.at(-1);
  return { items, nextCursor: rows.length > limit && last ? Buffer.from(JSON.stringify({ id: last.id, createdAt: last.createdAt })).toString('base64url') : null };
}
