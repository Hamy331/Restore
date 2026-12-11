import { Prisma } from '@prisma/client';
import { prisma } from '../../../lib/prisma.js';
import { vietnamDay } from '../../listings/insight-period.js';
import { sellerBadgeSelect } from '../../partners/seller-badges.js';
import type { FeedMedia } from '../feed.validator.js';

/** Ghi nhận theo tài khoản và ngày; gửi lặp không tăng số tiếp cận. */
export const recordReach = (postId: string, userId: string, now = new Date()) =>
  prisma.feedPostReach.createMany({
    data: [{ postId, userId, day: new Date(`${vietnamDay(now)}T00:00:00Z`) }],
    skipDuplicates: true,
  });

export const author = { id: true, fullName: true, avatarUrl: true } as const;
export const available = { author: { status: 'ACTIVE' as const } };
export const postInclude = (userId: string) => ({
  author: {
    select: {
      ...author,
      // nhãn tác giả: Professional / Đối tác hoặc admin RoundStore
      role: true,
      ...sellerBadgeSelect,
      followers: { where: { followerId: userId }, select: { followerId: true } },
    },
  },
  likes: { where: { userId }, select: { userId: true } },
  _count: { select: { likes: true, comments: { where: available } } },
}) satisfies Prisma.FeedPostInclude;
export async function setPostLike(postId: string, userId: string, like: boolean, db = prisma.feedPostLike) {
  if (like) await db.createMany({ data: [{ postId, userId }], skipDuplicates: true });
  else await db.deleteMany({ where: { postId, userId } });
  return { likedByMe: like, likeCount: await db.count({ where: { postId } }) };
}


export function followingFilter(userId: string) {
  return { author: { status: 'ACTIVE' as const, followers: { some: { followerId: userId } } } };
}

export const findPost = (postId: string) =>
  prisma.feedPost.findFirst({ where: { id: postId, ...available } });

export const findReportablePost = (db: Prisma.TransactionClient, postId: string) =>
  db.feedPost.findFirst({
    where: { id: postId, author: { status: 'ACTIVE' } },
    select: { id: true, authorId: true },
  });

export const findAdminReportTarget = (postId: string) =>
  prisma.feedPost.findUnique({
    where: { id: postId },
    select: {
      id: true,
      text: true,
      media: true,
      createdAt: true,
      updatedAt: true,
      author: { select: { id: true, fullName: true, email: true, status: true } },
    },
  });

export const findPosts = (userId: string, limit: number, after: {createdAt: Date; id: string} | undefined, authorId: string | undefined, tab: unknown, query = '') =>
  prisma.feedPost.findMany({ where: { ...available,
    ...(tab === 'following' ? followingFilter(userId) : {}),
    ...(authorId ? { authorId } : {}),
    ...(query ? { text: { contains: query, mode: 'insensitive' as const } } : {}),
    ...(after ? { OR: [{ createdAt: { lt: after.createdAt } }, { createdAt: after.createdAt, id: { lt: after.id } }] } : {}) },
    orderBy: [{ createdAt: 'desc' }, { id: 'desc' }], take: limit + 1,
    include: postInclude(userId) });

export const findPostDetail = (postId: string, userId: string) =>
  prisma.feedPost.findFirst({ where: { id: postId, ...available }, include: postInclude(userId) });

/**
 * Đăng bài trong transaction, khoá theo người đăng để đếm số bài trong ngày đúng khi gửi đồng thời.
 * [check] chạy sau khi khoá (kiểm số bài trong ngày, video tải lên).
 */
export const createPost = (data: { text: string; media: FeedMedia[] }, userId: string,
  check: (tx: Prisma.TransactionClient) => Promise<void>) =>
  prisma.$transaction(async (tx) => {
    await tx.$executeRaw`SELECT pg_advisory_xact_lock(hashtext(${`feed-post:${userId}`}))`;
    await check(tx);
    return tx.feedPost.create({ data: { ...data, authorId: userId }, include: postInclude(userId) });
  });

/** Số bài người dùng đã đăng từ [since] */
export const countPostsSince = (tx: Prisma.TransactionClient, userId: string, since: Date) =>
  tx.feedPost.count({ where: { authorId: userId, createdAt: { gte: since } } });

export const deletePost = (postId: string) =>
  prisma.feedPost.delete({ where: { id: postId } });

export const findComments = (postId: string, userId: string, limit: number, after: {createdAt: Date; id: string} | undefined) =>
  prisma.feedComment.findMany({
    where: {
      postId,
      ...available,
      ...(after ? {
        OR: [
          { createdAt: { gt: after.createdAt } },
          { createdAt: after.createdAt, id: { gt: after.id } },
        ],
      } : {}),
    },
    orderBy: [{ createdAt: 'asc' }, { id: 'asc' }],
    take: limit + 1,
    include: {
      author: { select: author },
      likes: { where: { userId } },
      _count: { select: { likes: true } },
    },
  });

export const findParent = (postId: string, parentId: string) =>
  prisma.feedComment.findFirst({ where: { id: parentId, postId: postId, ...available } });

export const createComment = (postId: string, userId: string, data: Pick<Prisma.FeedCommentUncheckedCreateInput, 'text' | 'imageUrl'>, parentId: string | null) =>
  prisma.feedComment.create({ data: { postId: postId, authorId: userId, text: data.text, imageUrl: data.imageUrl, parentId }, include: {author: {select: author}} });

export const findComment = (commentId: string) =>
  prisma.feedComment.findFirst({ where: { id: commentId, ...available, post: available } });

export const addCommentLike = (commentId: string, userId: string) =>
  prisma.feedCommentLike.createMany({ data: [{ commentId: commentId, userId }], skipDuplicates: true });

export const removeCommentLike = (commentId: string, userId: string) =>
  prisma.feedCommentLike.deleteMany({ where: { commentId: commentId, userId } });

export const countCommentLikes = (commentId: string) =>
  prisma.feedCommentLike.count({ where: { commentId: commentId } });

/** Bản chụp bài viết trước khi admin gỡ (lưu vào AdminAudit) */
export const findPostSnapshot = (db: Prisma.TransactionClient, postId: string) =>
  db.feedPost.findUnique({
    where: { id: postId },
    select: {
      id: true,
      text: true,
      media: true,
      createdAt: true,
      updatedAt: true,
      author: { select: { id: true, fullName: true, status: true } },
    },
  });

/** Xoá bài viết nếu chưa đổi từ [updatedAt]; trả về số dòng đã xoá */
export const deletePostIfUnchanged = (db: Prisma.TransactionClient, postId: string, updatedAt: Date) =>
  db.feedPost.deleteMany({ where: { id: postId, updatedAt } });
