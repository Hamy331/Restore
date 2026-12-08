import assert from 'node:assert/strict';
import test from 'node:test';
import { insightCoverage, insightPeriod, vietnamDay } from '../../../../../src/modules/listings/insight-period.js';
import { getInsights } from '../../../../../src/modules/listings/services/insights.service.js';

const now = new Date('2026-11-29T17:00:00Z');
function database(active = true, since = new Date('2026-11-01T00:00:00Z')) {
  const queries: { text: string; values: unknown[] }[] = [];
  const db = {
    professionalSubscription: { findUnique: async () => active ? { paidUntil: new Date('2027-01-01') } : null },
    shop: { findUnique: async () => ({ status: 'APPROVED', verificationType: null }) },
    listing: { findMany: async (args: any) => {
      assert.equal(args.where.ownerId, 'seller');
      // Tin đã bán / ẩn vẫn phải đóng góp vào tổng và xếp hạng; chỉ bỏ tin nháp (chưa đăng, không có lượt mở).
      assert.deepEqual(args.where.status, { not: 'DRAFT' });
      return Array.from({ length: 7 }, (_, i) => ({ id: `l${i}`, title: `Tin ${i}`, images: [], price: 1000, viewCount: 100 + i,
        status: ['AVAILABLE', 'AVAILABLE', 'AVAILABLE', 'PENDING', 'HIDDEN', 'SOLD', 'EXCHANGED'][i],
        // l0 hết hạn sau 3 ngày, l1 sau 20 ngày, l2 đã quá hạn
        expiresAt: [new Date(+now + 3 * 86_400_000), new Date(+now + 20 * 86_400_000), new Date(+now - 1)][i] ?? null }));
    } },
    sellerInsightCoverage: { findUnique: async () => ({ startedAt: since }) },
    $queryRaw: async (strings: TemplateStringsArray, ...values: unknown[]) => {
      const text = strings.join('?'); queries.push({ text, values });
      if (text.includes('ListingViewDaily')) return [
        ...Array.from({ length: 7 }, (_, i) => ({ listingId: `l${i}`, day: '2026-11-29', views: i + 1 })),
        { listingId: 'l0', day: '2026-11-16', views: 999 },
      ].filter(row => row.day >= '2026-11-16');
      if (text.includes('ListingFavorite')) return [{ listingId: 'l6', day: '2026-11-29', count: 3 }, { listingId: 'l5', day: '2026-11-29', count: 1 },
        { listingId: 'l6', day: '2026-11-20', count: 2 }];
      if (text.includes('"Conversation"')) return [{ day: '2026-11-25', count: 3 }];
      if (text.includes('PromotionPackage')) return [{ kind: 'BUMP', count: 2 }];
      if (text.includes('SearchKeywordDaily')) return [{ normalized: 'ghe go', keyword: 'Ghế gỗ', users: 3, previousUsers: 1 }];
      return [{ id: 'p1', text: 'Bài', reach: 2, likes: 7, comments: 4 }];
    },
  };
  return { db, queries };
}

test('periods close at Vietnam midnight and span month/year boundaries', () => {
  assert.deepEqual(insightPeriod(now), {
    periodStart: '2026-11-23', periodEnd: '2026-11-29', previousStart: '2026-11-16',
    previousEnd: '2026-11-22', untilDay: '2026-11-30', timezone: 'Asia/Ho_Chi_Minh',
  });
  assert.equal(insightPeriod(new Date(+now - 1)).periodEnd, '2026-11-28');
  assert.equal(vietnamDay(new Date('2026-12-31T17:00:00Z')), '2027-01-01');
  assert.equal(insightCoverage(new Date('2026-11-15T17:00:00Z'), now).comparisonAvailable, true);
  assert.equal(insightCoverage(new Date('2026-11-15T17:00:00.001Z'), now).comparisonAvailable, false);
});

test('Personal receives only lifetime opens per listing without querying Professional analytics', async () => {
  const { db, queries } = database(false);
  const result = await getInsights('seller', 7, now, db as never);
  assert.deepEqual(Object.keys(result).sort(), ['listingViews', 'professional']);
  assert.equal(result.listingViews.length, 7);
  assert.equal(result.listingViews[6]?.totalViews, 106);
  assert.equal(queries.length, 0);
});

test('Professional totals include every listing, with top five and bounded distinct-account queries', async () => {
  const { db, queries } = database();
  const result = await getInsights('seller', 7, now, db as never);
  assert.ok(result.professional);
  assert.equal(result.totals.views, 28);
  assert.equal(result.totals.viewsPrev, 999);
  assert.deepEqual(result.top.map(row => row.id), ['l6', 'l5', 'l4', 'l3', 'l2']);
  assert.equal(result.daily.length, 7);
  assert.equal(result.daily[6]?.views, 28);
  assert.equal(result.keywords[0]?.growing, true);
  assert.equal(result.feeds[0]?.reach, 2);
  assert.ok(queries.filter(q => q.text.includes('ListingViewDaily') || q.text.includes('SearchKeywordDaily'))
    .every(q => q.values.includes('2026-11-30')));
  assert.deepEqual(result.daily.map(day => day.saves), [0, 0, 0, 0, 0, 0, 4]);
  assert.deepEqual([result.totals.saves, result.totals.savesPrev, result.totals.chats, result.totals.chatsPrev], [4, 2, 3, 0]);
  assert.deepEqual(result.listings, { active: 3, pending: 1, hidden: 1, sold: 2, expiringSoon: 1 });
  assert.deepEqual(result.promotions, { boosts: 2, features: 0 });
  // Lượt lưu của từng tin chỉ tính trong kỳ này
  assert.deepEqual(result.top.slice(0, 2).map(row => row.saves), [3, 1]);
  assert.match(queries[1]!.text, /COUNT\(DISTINCT CASE/);
  assert.match(queries[2]!.text, /COUNT\(DISTINCT r\."userId"\)/);
});

test('new collections never advertise growth before both full periods are measured', async () => {
  const { db } = database(true, new Date('2026-11-25T03:00:00Z'));
  const result = await getInsights('seller', 7, now, db as never);
  assert.ok(result.professional);
  assert.equal(result.coverage.keywords.currentComplete, false);
  assert.equal(result.keywords[0]?.previousUsers, null);
  assert.equal(result.keywords[0]?.growing, false);
});
