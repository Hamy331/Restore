import assert from 'node:assert/strict';
import test, { type TestContext } from 'node:test';
import { prisma } from '../../../../src/lib/prisma.js';
import { createPoster, getMyPosters, stopPoster, updatePoster } from '../../../../src/modules/shops/services/poster.service.js';

// Delegate Prisma là Proxy; thay hàm trực tiếp và hoàn nguyên sau test.
function patch(t: TestContext, target: any, key: string, implementation: any) {
  const original = target[key];
  target[key] = implementation;
  t.after(() => { target[key] = original; });
}

const now = new Date('2026-11-30T03:00:00Z');
const imageUrl = '/api/v1/media/posters/seller_11111111-2222-4333-8444-555555555555.png';
const body = { title: 'Sale cuối tuần', imageUrl, days: 7 };

function database(options: { trial?: boolean; paid?: boolean; approved?: boolean; activeLimit?: number; monthlyLimit?: number; used?: number; overlapping?: number } = {}) {
  const row = {
    id: 'poster', shopId: 'shop', title: body.title, imageUrl, status: 'APPROVED',
    startsAt: new Date('2026-11-29'), endsAt: new Date('2026-12-05'), listingId: null, listing: null,
    rejectReason: null, rejectNote: null, reviewedAt: now, createdAt: now, updatedAt: now,
  };
  const writes: any[] = [];
  const config = { monthlyPrice: 99000, posterActiveLimit: options.activeLimit ?? 2, posterMonthlyLimit: options.monthlyLimit ?? 4 };
  const db = {
    shop: { findUnique: async () => ({ id: 'shop', name: 'Shop', logoUrl: null,
      status: options.approved === false ? 'PENDING' : 'APPROVED', verificationType: null, owner: { fullName: 'Chủ shop' } }) },
    professionalSubscription: { findUnique: async () => ({
      trialStartsAt: new Date('2026-11-01'), trialEndsAt: options.trial ? new Date('2026-12-01') : now,
      paidUntil: options.paid ? new Date('2027-01-01') : null,
    }) },
    professionalConfig: { findUnique: async () => config },
    shopBanner: {
      count: async ({ where }: any) => where.createdAt ? options.used ?? 0 : options.overlapping ?? 0,
      findMany: async () => [row], findFirst: async () => row,
      create: async ({ data }: any) => { writes.push(data); return { ...row, ...data }; },
      update: async ({ data }: any) => { writes.push(data); return { ...row, ...data }; },
    },
    $executeRaw: async () => 1, $queryRaw: async () => [],
  };
  return { db, writes, row, config };
}

test('poster submissions require an active trial or paid Professional, independently of Business plans', async (t) => {
  for (const options of [{}, { trial: true }, { paid: true }, { paid: true, approved: false }]) {
    const { db, writes } = database(options);
    t.mock.method(prisma, '$transaction', async (work: any) => work(db));
    if ((options.trial || options.paid) && options.approved !== false) {
      assert.equal((await createPoster('seller', body as never, now)).state, 'PENDING');
      assert.equal(writes.length, 1);
    } else {
      await assert.rejects(createPoster('seller', body as never, now), { code: 'PROFESSIONAL_REQUIRED' });
      await assert.rejects(updatePoster('seller', 'poster', { title: 'Gửi lại' } as never, now), { code: 'PROFESSIONAL_REQUIRED' });
      assert.equal(writes.length, 0);
    }
  }
});

test('poster submissions use current admin limits, including disabling submissions with zero', async (t) => {
  for (const [options, code] of [
    [{ activeLimit: 0 }, 'POSTER_DISABLED'], [{ monthlyLimit: 0 }, 'POSTER_DISABLED'],
    [{ activeLimit: 1, overlapping: 1 }, 'POSTER_SLOT_FULL'],
    [{ monthlyLimit: 1, used: 1 }, 'POSTER_MONTHLY_LIMIT'],
  ] as const) {
    const { db, writes } = database({ paid: true, ...options });
    t.mock.method(prisma, '$transaction', async (work: any) => work(db));
    await assert.rejects(createPoster('seller', body as never, now), { code });
    assert.equal(writes.length, 0);
  }
  const { db } = database({ paid: true, activeLimit: 3, monthlyLimit: 8, used: 4, overlapping: 2 });
  t.mock.method(prisma, '$transaction', async (work: any) => work(db));
  assert.equal((await createPoster('seller', body as never, now)).state, 'PENDING');
});

test('expired Professional retains approved schedules and history and can still stop a poster', async (t) => {
  const { db, row, writes } = database();
  for (const name of ['shop', 'professionalSubscription', 'professionalConfig', 'shopBanner'] as const) {
    for (const [method, fn] of Object.entries(db[name])) patch(t, (prisma as any)[name], method, fn);
  }
  t.mock.method(prisma, '$queryRaw', db.$queryRaw);
  t.mock.method(prisma, '$transaction', async (work: any) => work(db));
  const overview = await getMyPosters('seller', now);
  assert.equal(overview.professionalActive, false);
  assert.deepEqual(overview.limits.activeLimit, 0);
  assert.equal(overview.posters[0]?.state, 'RUNNING');
  assert.equal(overview.posters[0]?.endsAt, row.endsAt);
  assert.equal(writes.length, 0);
  assert.equal((await stopPoster('seller', 'poster', now)).state, 'STOPPED');
  assert.deepEqual(writes, [{ status: 'STOPPED', endsAt: now }]);
});
