import * as repository from '../repositories/feed.repository.js';
import { AppError } from '../../../common/errors/app-error.js';
import { id, input, page, searchQuery } from '../feed.validator.js';
import { setPostLike } from '../repositories/feed.repository.js';
import { serialize, slice } from '../feed.dto.js';
import { emit } from '../../../common/events/domain-events.js';
import { feedDailyLimitOf, vnDayStart } from '../../partners/index.js';
import { assertFeedVideo } from '../../media/services/feed-video.service.js';
export { slice } from '../feed.dto.js';
export { followingFilter, setPostLike } from '../repositories/feed.repository.js';

export async function post(postId: string) {
  const existing = await repository.findPost(id(postId));
  if (!existing) throw new AppError(404, 'POST_NOT_FOUND', 'Post unavailable');
  return existing;
}
export async function listPosts(userId: string, query: Record<string, unknown>) {
  if (query.tab !== undefined && !['for-you', 'following'].includes(String(query.tab))) throw new AppError(400, 'INVALID_TAB', 'Invalid tab');
  const { limit, after } = page(query);
  const authorId = query.authorId === undefined ? undefined : id(query.authorId);
  const rows = await repository.findPosts(userId, limit, after, authorId, query.tab, searchQuery(query.q));
  const result = slice(rows, limit);
  return { ...result, items: result.items.map(item => serialize(item, userId)) };
}

/** Một bài (mở từ thông báo bình luận / thích) */
export async function getPost(userId: string, postId: string) {
  const row = await repository.findPostDetail(id(postId), userId);
  if (!row) throw new AppError(404, 'POST_NOT_FOUND', 'Post unavailable');
  return serialize(row, userId);
}

/** Chỉ nhận tài khoản từ phiên đăng nhập, không nhận userId trong body. */
export async function recordPostReach(userId: string, postId: string) {
  const existing = await post(postId);
  await repository.recordReach(existing.id, userId);
  return { recorded: true };
}

/**
 * Đăng bài (chữ, kèm tối đa 10 ảnh / video): mỗi ngày theo giờ Việt Nam Cá nhân 1 bài, Professional / Đối tác 3 bài, admin không giới hạn.
 * Hết lượt thì 429 FEED_DAILY_LIMIT (details: limit, resetsAt). Mỗi video phải do chính người đăng tải lên (400 INVALID_VIDEO).
 */
export async function createPost(userId: string, body: unknown) {
  const rest = input(body);
  if (rest.listingId && !await repository.findVisibleListing(rest.listingId)) {
    throw new AppError(404, 'LISTING_NOT_FOUND', 'Listing unavailable');
  }
  const now = new Date();
  const limit = await feedDailyLimitOf(userId, now);
  const created = await repository.createPost(rest, userId, async (tx) => {
    if (limit !== null && await repository.countPostsSince(tx, userId, vnDayStart(now)) >= limit) {
      const resetsAt = new Date(vnDayStart(now).getTime() + 86_400_000);
      throw new AppError(429, 'FEED_DAILY_LIMIT', `Bạn đã đăng đủ ${limit} bài hôm nay. Quay lại sau 0 giờ nhé.`, undefined,
        { limit, resetsAt: resetsAt.toISOString() });
    }
    for (const item of rest.media) if (item.type === 'VIDEO') await assertFeedVideo(tx, userId, item.url);
  });
  return serialize(created, userId);
}

export async function deletePost(userId: string, postId: string) {
  const existing = await post(postId);
  if (existing.authorId !== userId) {
    throw new AppError(403, 'NOT_POST_AUTHOR', 'Only the author can delete this post');
  }
  await repository.deletePost(existing.id);
  return { deleted: true };
}

export async function listComments(userId: string, postId: string, query: Record<string, unknown>) {
  await post(postId);
  const { limit, after } = page(query);
  const rows = await repository.findComments(postId, userId, limit, after);
  const result = slice(rows, limit);
  return {
    ...result,
    items: result.items.map(comment => ({
      id: comment.id,
      postId: comment.postId,
      author: comment.author,
      text: comment.text,
      imageUrl: comment.imageUrl,
      parentId: comment.parentId,
      createdAt: comment.createdAt,
      likedByMe: !!comment.likes.length,
      likeCount: comment._count.likes,
    })),
  };
}

export async function createComment(userId: string, postId: string, body: unknown) {
  await post(postId);
  const data = input(body, true);
  const parentId = data.parentId ?? null;
  if (parentId) {
    const parent = await repository.findParent(postId, parentId);
    if (!parent || parent.parentId) {
      throw new AppError(404, 'COMMENT_NOT_FOUND', 'Reply to an available top-level comment');
    }
  }
  const comment = await repository.createComment(postId, userId, data, parentId);
  await emit('feed.commented', { userId, postId: comment.postId, commentId: comment.id, parentId, text: comment.text });
  return { ...comment, likedByMe: false, likeCount: 0 };
}

export async function likePost(userId: string, postId: string, like: boolean) {
  const existing = await post(postId);
  const result = await setPostLike(existing.id, userId, like);
  if (like) await emit('feed.postLiked', { userId, postId: existing.id });
  return result;
}

export async function likeComment(userId: string, commentId: string, like: boolean) {
  const comment = await repository.findComment(id(commentId));
  if (!comment) throw new AppError(404, 'COMMENT_NOT_FOUND', 'Comment unavailable');
  if (like) {
    await repository.addCommentLike(comment.id, userId);
    await emit('feed.commentLiked', { userId, commentId: comment.id });
  }
  else await repository.removeCommentLike(comment.id, userId);
  return { likedByMe: like, likeCount: await repository.countCommentLikes(comment.id) };
}
