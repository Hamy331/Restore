import { Prisma } from '@prisma/client';
import { prisma } from '../../../lib/prisma.js';

type Db = Prisma.TransactionClient;

/* ---------------- Đề nghị giá ---------------- */

/** Hội thoại gốc (threadId) của một hội thoại theo tin */
export const findThreadId = (conversationId: string) =>
  prisma.conversation.findUnique({ where: { id: conversationId }, select: { threadId: true } });

/** Hai bên và tin của thỏa thuận trong hội thoại theo tin */
export const findTradeParties = (conversationId: string) =>
  prisma.listingTrade.findUnique({
    where: { conversationId }, select: { listingId: true, sellerId: true, buyerId: true },
  });

export const findOfferParties = (offerId: string) =>
  prisma.offer.findUnique({ where: { id: offerId }, select: { listingId: true, buyerId: true, sellerId: true } });

/** Khóa tin trong transaction: tuần tự hoá mọi quyết định trên cùng một tin */
export const lockListing = (tx: Db, listingId: string) =>
  tx.$queryRaw`SELECT id FROM "Listing" WHERE id = ${listingId} FOR UPDATE`;

export const findOfferForResponse = (tx: Db, offerId: string) =>
  tx.offer.findUniqueOrThrow({
    where: { id: offerId },
    include: { conversation: { select: { threadId: true } }, listing: { select: { id: true, ownerId: true, title: true, price: true, images: true, status: true, allowSale: true } } },
  });

export const updateOffer = (tx: Db, id: string, data: Prisma.OfferUncheckedUpdateInput) =>
  tx.offer.update({ where: { id }, data });

export const hasTrade = async (tx: Db, conversationId: string) =>
  !!await tx.listingTrade.findUnique({ where: { conversationId }, select: { conversationId: true } });

export const createTrade = (tx: Db, data: Prisma.ListingTradeUncheckedCreateInput) => tx.listingTrade.create({ data });

/** Tin kết quả đề nghị trong khung chat */
export const createMessage = (tx: Db, data: Prisma.MessageUncheckedCreateInput) => tx.message.create({ data });

/** Đề nghị quá hạn hoặc tin không còn bán: chuyển EXPIRED, trả về hội thoại bị ảnh hưởng */
export const expireOffers = () =>
  prisma.$queryRaw<{ conversationId: string; buyerId: string; sellerId: string }[]>`
    UPDATE "Offer" o SET status = 'EXPIRED', "updatedAt" = now()
    FROM "Listing" l
    WHERE o."listingId" = l.id AND o.status = 'PENDING'
      AND (o."expiresAt" <= now() OR l.status <> 'AVAILABLE' OR l."allowSale" = false)
    RETURNING o."conversationId", o."buyerId", o."sellerId"`;

/* ---------------- Đánh giá ---------------- */

/** Khóa thỏa thuận trong transaction */
export const lockTrade = (tx: Db, conversationId: string) =>
  tx.$queryRaw`SELECT "conversationId" FROM "ListingTrade" WHERE "conversationId" = ${conversationId} FOR UPDATE`;

export const findTradeWithReviews = (tx: Db, conversationId: string) =>
  tx.listingTrade.findUnique({ where: { conversationId }, include: { reviews: true } });

export const findTrade = (tx: Db, conversationId: string) => tx.listingTrade.findUnique({ where: { conversationId } });

export const updateTrade = (tx: Db, conversationId: string, data: Prisma.ListingTradeUncheckedUpdateInput) =>
  tx.listingTrade.update({ where: { conversationId }, data });

export const updateReview = (tx: Db, id: string, data: Prisma.TradeReviewUncheckedUpdateInput) =>
  tx.tradeReview.update({ where: { id }, data });

export const createReview = (tx: Db, data: Prisma.TradeReviewUncheckedCreateInput) => tx.tradeReview.create({ data });

/** Công khai mọi đánh giá chưa công khai của thỏa thuận */
export const publishReviews = (tx: Db, conversationId: string, now: Date) =>
  tx.tradeReview.updateMany({ where: { conversationId, publishedAt: null }, data: { publishedAt: now } });

export const findUserName = (tx: Db, id: string) =>
  tx.user.findUniqueOrThrow({ where: { id }, select: { fullName: true } });

/** Thỏa thuận đã tới lúc công khai đánh giá */
export const findDueReveals = (now: Date, take: number) =>
  prisma.listingTrade.findMany({
    where: { closedAt: null, revealAt: { lte: now } },
    select: { conversationId: true },
    take,
  });

/** Không ai đánh giá trong hạn: đóng quyền đánh giá */
export const closeLapsedTrades = (now: Date) =>
  prisma.listingTrade.updateMany({
    where: { closedAt: null, revealAt: null, reviewDeadline: { lte: now } },
    data: { closedAt: now },
  });

/**
 * Thỏa thuận cần nhắc đánh giá: chấp nhận từ trước [acceptedBefore] mà chưa ai đánh giá,
 * hoặc hạn chờ bên kia kết thúc trong khoảng (now, lastCallBefore]
 */
export const findReminderTrades = (now: Date, acceptedBefore: Date, lastCallBefore: Date, take: number) =>
  prisma.listingTrade.findMany({
    where: {
      closedAt: null,
      OR: [
        { revealAt: null, acceptedAt: { lte: acceptedBefore }, reviewDeadline: { gt: now } },
        { revealAt: { gt: now, lte: lastCallBefore } },
      ],
    },
    select: { conversationId: true, sellerId: true, buyerId: true, title: true, image: true, revealAt: true, reviews: { select: { authorId: true } } },
    orderBy: { acceptedAt: 'asc' },
    take,
  });

/** Phản hồi công khai một lần cho đánh giá đã công khai */
export const replyToReview = (reviewId: string, recipientId: string, text: string, at: Date) =>
  prisma.tradeReview.updateMany({
    where: { id: reviewId, recipientId, publishedAt: { not: null }, removedAt: null, reply: null },
    data: { reply: text, repliedAt: at },
  });

/*
 * Ba câu đọc cho trang đánh giá trên hồ sơ. Trả về PrismaPromise để service gom vào một
 * prisma.$transaction([...]) (cùng một ảnh chụp dữ liệu).
 */
export const groupReviewsByRole = (where: Prisma.TradeReviewWhereInput) =>
  prisma.tradeReview.groupBy({ by: ['fromSeller'], where, _count: true, _sum: { stars: true } });

export const countReviewTags = (recipientId: string) =>
  prisma.$queryRaw<{ tag: string, count: number }[]>`SELECT tag,count(*)::int AS count FROM "TradeReview", unnest(tags) AS tag
      WHERE "recipientId"=${recipientId} AND "publishedAt" IS NOT NULL AND "removedAt" IS NULL GROUP BY tag ORDER BY count DESC,tag`;

export const findReviewPage = (where: Prisma.TradeReviewWhereInput,
  orderBy: Prisma.TradeReviewOrderByWithRelationInput[], skip: number, take: number) =>
  prisma.tradeReview.findMany({ where, orderBy, skip, take,
    select: { id: true, stars: true, comment: true, tags: true, publishedAt: true, fromSeller: true, reply: true, repliedAt: true,
      author: { select: { id: true, fullName: true, username: true, avatarUrl: true } }, trade: { select: { title: true, price: true, image: true } } } });

/** Thỏa thuận của tôi (trang Đánh giá của tôi / Lịch sử giao dịch) */
export const findMyTrades = (where: Prisma.ListingTradeWhereInput, skip: number, take: number) =>
  prisma.listingTrade.findMany({
    where,
    orderBy: [{ acceptedAt: 'desc' }, { conversationId: 'desc' }],
    skip,
    take,
    select: {
      conversationId: true, sellerId: true, buyerId: true, title: true, price: true, listedPrice: true,
      image: true, acceptedAt: true, reviewDeadline: true, revealAt: true, closedAt: true,
      reviews: { select: { authorId: true, stars: true, comment: true, tags: true, createdAt: true, publishedAt: true, removedAt: true } },
    },
  });

export const findUserNames = (ids: string[]) =>
  prisma.user.findMany({
    where: { id: { in: ids } },
    select: { id: true, fullName: true },
  });

/* ---------------- Báo cáo / kiểm duyệt đánh giá ---------------- */

/** Đánh giá có thể bị báo cáo: đã công khai, chưa bị gỡ */
export const findReportableReview = (tx: Db, id: string) =>
  tx.tradeReview.findFirst({ where: { id, publishedAt: { not: null }, removedAt: null }, select: { id: true, authorId: true } });

/** Chi tiết đánh giá cho trang quản trị */
export const findAdminReview = (id: string) =>
  prisma.tradeReview.findUnique({
    where: { id },
    select: {
      id: true, stars: true, comment: true, tags: true, fromSeller: true, createdAt: true, updatedAt: true,
      publishedAt: true, removedAt: true, removedReason: true, reply: true,
      author: { select: { id: true, fullName: true, email: true, status: true } },
      recipient: { select: { id: true, fullName: true, email: true, status: true } },
      trade: { select: { title: true, price: true } },
    },
  });

/** Gỡ đánh giá nếu chưa đổi từ [updatedAt]; trả về số dòng đã gỡ */
export const removeReview = (tx: Db, id: string, reason: string, updatedAt: Date) =>
  tx.tradeReview.updateMany({
    where: { id, updatedAt, removedAt: null },
    data: { removedAt: new Date(), removedReason: reason },
  });

export const findReviewAuthor = (tx: Db, id: string) =>
  tx.tradeReview.findUniqueOrThrow({ where: { id }, select: { authorId: true, trade: { select: { title: true } } } });

/* ---------- Mở đề nghị giá (trade.rules.openOffer) ---------- */

/** Đề nghị còn chờ của hội thoại đã quá hạn: chuyển EXPIRED */
export const expireDueOffers = (tx: Db, conversationId: string, now: Date) =>
  tx.offer.updateMany({
    where: { conversationId, status: 'PENDING', expiresAt: { lte: now } },
    data: { status: 'EXPIRED' },
  });

export const hasPendingOffer = async (tx: Db, conversationId: string) =>
  !!await tx.offer.findFirst({ where: { conversationId, status: 'PENDING' }, select: { id: true } });

/** Số đề nghị của hội thoại tạo sau [since] */
export const countOffersSince = (tx: Db, conversationId: string, since: Date) =>
  tx.offer.count({
    where: { conversationId, createdAt: { gt: since } },
  });

export const createOffer = (tx: Db, data: Prisma.OfferUncheckedCreateInput) =>
  tx.offer.create({ data, select: { id: true } });
