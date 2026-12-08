import { ListingStatus, Prisma } from '@prisma/client';
import { prisma } from '../../../lib/prisma.js';
import { professionalOf } from '../../commerce/services/professional.service.js';
import { insightCoverage, insightPeriod } from '../insight-period.js';

type Db = Prisma.TransactionClient;
type ViewRow = { listingId: string; day: string; views: number };
type KeywordRow = { normalized: string; keyword: string; users: number; previousUsers: number };
type FeedRow = { id: string; text: string; reach: number; likes: number; comments: number };
type DayCountRow = { day: string; count: number };
type SaveRow = DayCountRow & { listingId: string };
type KindRow = { kind: string; count: number };

const DAY_MS = 86_400_000;
const EXPIRING_DAYS = 7;
/** Nửa đêm giờ Việt Nam của một ngày 'YYYY-MM-DD'. */
const vnMidnight = (day: string) => new Date(`${day}T00:00:00+07:00`);

/** Cùng nguồn số liệu cho trang Thống kê và trợ lý; Personal chỉ nhận tổng lượt mở từng tin. */
export async function getInsights(ownerId: string, _days = 7, now = new Date(), db: Db = prisma) {
  const [professional, listings] = await Promise.all([
    professionalOf(db, ownerId, now),
    db.listing.findMany({ where: { ownerId, status: { not: ListingStatus.DRAFT } }, orderBy: [{ createdAt: 'desc' }, { id: 'asc' }],
      select: { id: true, title: true, price: true, images: true, viewCount: true, status: true, expiresAt: true } }),
  ]);
  const listingViews = listings.map(l => ({ id: l.id, title: l.title, totalViews: l.viewCount }));
  if (!professional.active) return { professional: false as const, listingViews };
  const period = insightPeriod(now);
  const { periodStart: from, previousStart: previous, untilDay: until } = period;
  const [coverageRow, views, keywords, feeds, saves, chats, running] = await Promise.all([
    db.sellerInsightCoverage.findUnique({ where: { id: 'default' } }),
    db.$queryRaw<ViewRow[]>`
      SELECT d."listingId", to_char(d.day, 'YYYY-MM-DD') AS day, d.views
      FROM "ListingViewDaily" d JOIN "Listing" l ON l.id = d."listingId"
      WHERE l."ownerId" = ${ownerId} AND d.day >= ${previous}::date AND d.day < ${until}::date`,
    db.$queryRaw<KeywordRow[]>`
      SELECT normalized, (array_agg(keyword ORDER BY day DESC, keyword))[1] AS keyword,
        COUNT(DISTINCT CASE WHEN day >= ${from}::date THEN "userId" END)::int AS users,
        COUNT(DISTINCT CASE WHEN day < ${from}::date THEN "userId" END)::int AS "previousUsers"
      FROM "SearchKeywordDaily" WHERE day >= ${previous}::date AND day < ${until}::date
      GROUP BY normalized HAVING COUNT(DISTINCT CASE WHEN day >= ${from}::date THEN "userId" END) > 0
      ORDER BY users DESC, normalized LIMIT 5`,
    db.$queryRaw<FeedRow[]>`
      SELECT p.id, p.text, COUNT(DISTINCT r."userId")::int AS reach,
        (SELECT COUNT(*)::int FROM "FeedPostLike" k WHERE k."postId" = p.id) AS likes,
        (SELECT COUNT(*)::int FROM "FeedComment" c JOIN "User" u ON u.id = c."authorId"
          WHERE c."postId" = p.id AND u.status = 'ACTIVE') AS comments
      FROM "FeedPost" p LEFT JOIN "FeedPostReach" r ON r."postId" = p.id
        AND r.day >= ${from}::date AND r.day < ${until}::date
      WHERE p."authorId" = ${ownerId} AND p."createdAt" < ${new Date(`${until}T00:00:00+07:00`)}
      GROUP BY p.id ORDER BY p."createdAt" DESC, p.id`,
    // Lượt lưu và cuộc chat về tin của người bán, gom theo ngày Việt Nam (createdAt lưu theo UTC)
    db.$queryRaw<SaveRow[]>`
      SELECT f."listingId", to_char(f."createdAt" + interval '7 hours', 'YYYY-MM-DD') AS day, COUNT(*)::int AS count
      FROM "ListingFavorite" f JOIN "Listing" l ON l.id = f."listingId"
      WHERE l."ownerId" = ${ownerId} AND f."createdAt" >= ${vnMidnight(previous)} AND f."createdAt" < ${vnMidnight(until)}
      GROUP BY 1, 2`,
    db.$queryRaw<DayCountRow[]>`
      SELECT to_char(c."createdAt" + interval '7 hours', 'YYYY-MM-DD') AS day, COUNT(*)::int AS count
      FROM "Conversation" c JOIN "Listing" l ON l.id = c."listingId"
      WHERE l."ownerId" = ${ownerId} AND c."createdAt" >= ${vnMidnight(previous)} AND c."createdAt" < ${vnMidnight(until)}
      GROUP BY 1`,
    db.$queryRaw<KindRow[]>`
      SELECT k.kind::text AS kind, COUNT(*)::int AS count
      FROM "Promotion" p JOIN "PromotionPackage" k ON k.id = p."packageId" JOIN "Listing" l ON l.id = p."listingId"
      WHERE l."ownerId" = ${ownerId} AND p."startsAt" <= ${now} AND p."endsAt" > ${now}
      GROUP BY 1`,
  ]);
  const coverage = {
    views: insightCoverage(new Date('2026-11-11T00:00:00+07:00'), now),
    keywords: insightCoverage(coverageRow?.startedAt ?? null, now),
    feeds: insightCoverage(coverageRow?.startedAt ?? null, now),
  };
  const current = views.filter(r => r.day >= from);
  const viewsTotal = current.reduce((sum, row) => sum + row.views, 0);
  const viewsPrev = views.filter(r => r.day < from).reduce((sum, row) => sum + row.views, 0);
  const countByListing = new Map<string, number>();
  for (const row of current) countByListing.set(row.listingId, (countByListing.get(row.listingId) ?? 0) + row.views);
  const top = listings.map(l => ({ id: l.id, title: l.title, price: l.price.toString(), image: l.images[0] ?? null,
    views: countByListing.get(l.id) ?? 0,
    saves: saves.filter(r => r.listingId === l.id && r.day >= from).reduce((total, row) => total + row.count, 0),
    totalViews: l.viewCount, location: `/listings/${l.id}` }))
    .filter(l => l.views > 0).sort((a,b) => b.views - a.views || a.id.localeCompare(b.id)).slice(0,5);
  const sum = (rows: DayCountRow[], inCurrent: boolean) =>
    rows.filter(r => (r.day >= from) === inCurrent).reduce((total, row) => total + row.count, 0);
  const daily = Array.from({ length: 7 }, (_, index) => {
    const date = new Date(`${from}T00:00:00Z`); date.setUTCDate(date.getUTCDate() + index);
    const day = date.toISOString().slice(0,10);
    return { date: day, views: current.filter(row => row.day === day).reduce((sum,row) => sum + row.views,0),
      saves: saves.filter(row => row.day === day).reduce((total, row) => total + row.count, 0) };
  });
  const count = (status: ListingStatus) => listings.filter(l => l.status === status).length;
  const soon = +now + EXPIRING_DAYS * DAY_MS;
  const promoted = (kind: string) => running.find(row => row.kind === kind)?.count ?? 0;
  return {
    professional: true as const, days: 7, ...period, listingViews,
    totals: { views: viewsTotal, viewsPrev, viewsChange: viewsTotal - viewsPrev,
      viewsChangePercent: viewsPrev === 0 || !coverage.views.comparisonAvailable ? null : Math.round((viewsTotal - viewsPrev) * 100 / viewsPrev),
      saves: sum(saves, true), savesPrev: sum(saves, false), chats: sum(chats, true), chatsPrev: sum(chats, false) },
    listings: { active: count(ListingStatus.AVAILABLE), pending: count(ListingStatus.PENDING),
      hidden: count(ListingStatus.HIDDEN), sold: count(ListingStatus.SOLD) + count(ListingStatus.EXCHANGED),
      expiringSoon: listings.filter(l => l.status === ListingStatus.AVAILABLE && l.expiresAt
        && +l.expiresAt > +now && +l.expiresAt <= soon).length },
    promotions: { boosts: promoted('BUMP'), features: promoted('FEATURED') },
    daily, top, coverage,
    keywords: keywords.map(row => ({ ...row,
      previousUsers: coverage.keywords.comparisonAvailable ? row.previousUsers : null,
      growing: coverage.keywords.comparisonAvailable && row.users > row.previousUsers })),
    feeds: feeds.map(row => ({ ...row, location: `/feeds?post=${row.id}` })),
  };
}
