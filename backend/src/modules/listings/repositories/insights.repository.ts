import { ListingStatus, Prisma } from '@prisma/client';

/*
 * Số liệu trang Thống kê của người bán. Mọi hàm nhận [db] để đọc chung transaction / client với nơi gọi.
 * Ngày dạng 'YYYY-MM-DD' theo giờ Việt Nam; [previous, from) là kỳ trước, [from, until) là kỳ này.
 */

type Db = Prisma.TransactionClient;
export type ViewRow = { listingId: string; day: string; views: number };
export type KeywordRow = { normalized: string; keyword: string; users: number; previousUsers: number };
export type FeedRow = { id: string; text: string; reach: number; likes: number; comments: number };
export type DayCountRow = { day: string; count: number };
export type SaveRow = DayCountRow & { listingId: string };
export type KindRow = { kind: string; count: number };

/** Tin (trừ nháp) của người bán, mới trước */
export const findOwnListings = (db: Db, ownerId: string) =>
  db.listing.findMany({ where: { ownerId, status: { not: ListingStatus.DRAFT } }, orderBy: [{ createdAt: 'desc' }, { id: 'asc' }],
    select: { id: true, title: true, price: true, images: true, viewCount: true, status: true, expiresAt: true } });

/** Mốc bắt đầu thu số liệu từ khoá / Bảng tin */
export const findCoverage = (db: Db) => db.sellerInsightCoverage.findUnique({ where: { id: 'default' } });

/** Lượt xem theo ngày của các tin của người bán trong [previous, until) */
export const viewsByDay = (db: Db, ownerId: string, previous: string, until: string) =>
  db.$queryRaw<ViewRow[]>`
      SELECT d."listingId", to_char(d.day, 'YYYY-MM-DD') AS day, d.views
      FROM "ListingViewDaily" d JOIN "Listing" l ON l.id = d."listingId"
      WHERE l."ownerId" = ${ownerId} AND d.day >= ${previous}::date AND d.day < ${until}::date`;

/** 5 từ khoá nhiều người tìm nhất kỳ này, kèm số người kỳ trước */
export const topKeywords = (db: Db, previous: string, from: string, until: string) =>
  db.$queryRaw<KeywordRow[]>`
      SELECT normalized, (array_agg(keyword ORDER BY day DESC, keyword))[1] AS keyword,
        COUNT(DISTINCT CASE WHEN day >= ${from}::date THEN "userId" END)::int AS users,
        COUNT(DISTINCT CASE WHEN day < ${from}::date THEN "userId" END)::int AS "previousUsers"
      FROM "SearchKeywordDaily" WHERE day >= ${previous}::date AND day < ${until}::date
      GROUP BY normalized HAVING COUNT(DISTINCT CASE WHEN day >= ${from}::date THEN "userId" END) > 0
      ORDER BY users DESC, normalized LIMIT 5`;

/** Bài Bảng tin của người bán đăng trước [until]: tiếp cận kỳ này, lượt thích, bình luận */
export const feedStats = (db: Db, ownerId: string, from: string, until: string) =>
  db.$queryRaw<FeedRow[]>`
      SELECT p.id, p.text, COUNT(DISTINCT r."userId")::int AS reach,
        (SELECT COUNT(*)::int FROM "FeedPostLike" k WHERE k."postId" = p.id) AS likes,
        (SELECT COUNT(*)::int FROM "FeedComment" c JOIN "User" u ON u.id = c."authorId"
          WHERE c."postId" = p.id AND u.status = 'ACTIVE') AS comments
      FROM "FeedPost" p LEFT JOIN "FeedPostReach" r ON r."postId" = p.id
        AND r.day >= ${from}::date AND r.day < ${until}::date
      WHERE p."authorId" = ${ownerId} AND p."createdAt" < ${new Date(`${until}T00:00:00+07:00`)}
      GROUP BY p.id ORDER BY p."createdAt" DESC, p.id`;

/** Lượt lưu tin của người bán theo tin và ngày Việt Nam (createdAt lưu theo UTC), trong [since, before) */
export const savesByDay = (db: Db, ownerId: string, since: Date, before: Date) =>
  db.$queryRaw<SaveRow[]>`
      SELECT f."listingId", to_char(f."createdAt" + interval '7 hours', 'YYYY-MM-DD') AS day, COUNT(*)::int AS count
      FROM "ListingFavorite" f JOIN "Listing" l ON l.id = f."listingId"
      WHERE l."ownerId" = ${ownerId} AND f."createdAt" >= ${since} AND f."createdAt" < ${before}
      GROUP BY 1, 2`;

/** Cuộc chat về tin của người bán theo ngày Việt Nam, trong [since, before) */
export const chatsByDay = (db: Db, ownerId: string, since: Date, before: Date) =>
  db.$queryRaw<DayCountRow[]>`
      SELECT to_char(c."createdAt" + interval '7 hours', 'YYYY-MM-DD') AS day, COUNT(*)::int AS count
      FROM "Conversation" c JOIN "Listing" l ON l.id = c."listingId"
      WHERE l."ownerId" = ${ownerId} AND c."createdAt" >= ${since} AND c."createdAt" < ${before}
      GROUP BY 1`;

/** Số gói quảng bá đang chạy trên tin của người bán theo loại */
export const runningPromotionKinds = (db: Db, ownerId: string, now: Date) =>
  db.$queryRaw<KindRow[]>`
      SELECT k.kind::text AS kind, COUNT(*)::int AS count
      FROM "Promotion" p JOIN "PromotionPackage" k ON k.id = p."packageId" JOIN "Listing" l ON l.id = p."listingId"
      WHERE l."ownerId" = ${ownerId} AND p."startsAt" <= ${now} AND p."endsAt" > ${now}
      GROUP BY 1`;
