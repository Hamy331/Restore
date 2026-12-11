import { ListingStatus, Prisma } from '@prisma/client';
import { prisma } from '../../../lib/prisma.js';
import { professionalOf } from '../../commerce/services/professional.service.js';
import { insightCoverage, insightPeriod } from '../insight-period.js';
import * as repository from '../repositories/insights.repository.js';
import type { DayCountRow } from '../repositories/insights.repository.js';

type Db = Prisma.TransactionClient;

const DAY_MS = 86_400_000;
const EXPIRING_DAYS = 7;
/** Nửa đêm giờ Việt Nam của một ngày 'YYYY-MM-DD'. */
const vnMidnight = (day: string) => new Date(`${day}T00:00:00+07:00`);

/** Cùng nguồn số liệu cho trang Thống kê và trợ lý; Personal chỉ nhận tổng lượt mở từng tin. */
export async function getInsights(ownerId: string, _days = 7, now = new Date(), db: Db = prisma) {
  const [professional, listings] = await Promise.all([
    professionalOf(db, ownerId, now),
    repository.findOwnListings(db, ownerId),
  ]);
  const listingViews = listings.map(l => ({ id: l.id, title: l.title, totalViews: l.viewCount }));
  if (!professional.active) return { professional: false as const, listingViews };
  const period = insightPeriod(now);
  const { periodStart: from, previousStart: previous, untilDay: until } = period;
  const [coverageRow, views, keywords, feeds, saves, chats, running] = await Promise.all([
    repository.findCoverage(db),
    repository.viewsByDay(db, ownerId, previous, until),
    repository.topKeywords(db, previous, from, until),
    repository.feedStats(db, ownerId, from, until),
    repository.savesByDay(db, ownerId, vnMidnight(previous), vnMidnight(until)),
    repository.chatsByDay(db, ownerId, vnMidnight(previous), vnMidnight(until)),
    repository.runningPromotionKinds(db, ownerId, now),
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
