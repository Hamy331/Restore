import assert from 'node:assert/strict';
import test from 'node:test';
import { prisma } from '../../../../src/lib/prisma.js';
import { DAY } from '../../../../src/modules/partners/poster.rules.js';
import { createPoster, stopPoster } from '../../../../src/modules/partners/services/poster.service.js';

const now = new Date('2026-12-04T03:00:00Z');
const at = (days: number) => new Date(now.getTime() + days * DAY);
const imageUrl = '/api/v1/media/posters/seller_11111111-2222-4333-8444-555555555555.png';
const body = { title: 'Sale cuối tuần', imageUrl, days: 7 as const, listingId: undefined, startsAt: undefined };

type Options = {
  partner?: boolean; paidUntil?: Date; businessUntil?: Date | null; taken?: { startsAt: Date; endsAt: Date }[]; own?: number; used?: number;
  rejections?: Date[]; credits?: number; poster?: Record<string, unknown>;
};

/** Transaction giả: ghi lại các lần khóa, giữ xu, tạo / sửa poster */
function database(options: Options = {}) {
  const calls: string[] = [];
  const config = {
    id: 'default', monthlyPrice: 59000, posterActiveLimit: 2, posterMonthlyLimit: 4, posterHomeSlots: 5,
    posterPrice3d: 150000, posterPrice7d: 315000, posterPrice14d: 560000,
  };
  const row = (data: Record<string, unknown>) => ({
    id: 'poster', userId: 'seller', title: body.title, imageUrl, status: 'PENDING', startsAt: now, endsAt: at(7), days: 7,
    priceCredits: 315000, holdId: 'hold', listingId: null, listing: null, rejectReason: null, rejectNote: null, reviewedAt: null,
    createdAt: now, updatedAt: now, ...options.poster, ...data,
  });
  const db = {
    $executeRaw: async (strings: TemplateStringsArray) => { calls.push(strings.join('?').includes('poster-home-slots') ? 'lock:home' : 'lock:user'); return 1; },
    $queryRaw: async () => (options.rejections ?? []).map((createdAt) => ({ createdAt })),
    user: { findUnique: async () => ({
      professionalSubscription: { paidUntil: options.paidUntil ?? at(90) },
      storeSubscription: options.businessUntil === null ? null
        : { startsAt: at(-5), endsAt: options.businessUntil ?? at(60), package: { tier: 'BASIC' } },
      partnerApplication: options.partner === false ? null : { status: 'APPROVED', warrantyMonths: 3, returnDays: 7, approvedAt: at(-30) },
    }) },
    professionalConfig: { findUnique: async () => config },
    partnerPoster: {
      count: async ({ where }: any) => where.createdAt ? options.used ?? 0 : where.startsAt ? options.own ?? 0 : 0,
      findMany: async ({ where }: { where: { userId?: string } }) => where.userId
        ? Array.from({ length: options.own ?? 0 }, () => ({ startsAt: now, endsAt: at(7) })) : options.taken ?? [],
      findFirst: async () => row({}),
      create: async ({ data }: any) => { calls.push(`create:${data.priceCredits}:${data.holdId}`); return row(data); },
      update: async ({ data }: any) => { calls.push(`update:${data.status}`); return row(data); },
    },
    creditTransaction: {
      groupBy: async () => [{ bucket: 'PAID', _sum: { amount: options.credits ?? 1_000_000 } }],
      createMany: async ({ data }: any) => { calls.push(`txn:${data.map((item: any) => `${item.type}${item.amount}`).join(',')}`); },
    },
    creditHold: {
      create: async ({ data }: any) => { calls.push(`hold:${data.status}:${data.amount}`); return { id: 'hold', ...data }; },
      findUnique: async () => ({ id: 'hold', userId: 'seller', amount: 315000, bonusAmount: 0, paidAmount: 315000, status: 'CAPTURED' }),
      updateMany: async ({ data }: any) => { calls.push(`hold:${data.status}`); return { count: 1 }; },
    },
  };
  return { db, calls };
}

const run = (t: test.TestContext, options: Options = {}) => {
  const { db, calls } = database(options);
  t.mock.method(prisma, '$transaction', async (work: any) => work(db));
  return calls;
};

test('a poster takes the home slot lock before the seller lock, then holds the package price', async (t) => {
  const calls = run(t);
  const poster = await createPoster('seller', body, now);
  assert.equal(poster.state, 'PENDING');
  assert.deepEqual(calls, ['lock:home', 'lock:user', 'hold:HELD:315000', 'txn:SPEND-315000', 'create:315000:hold']);
});

test('only approved partners with active Professional and Business periods may book posters', async (t) => {
  for (const options of [{ partner: false }, { paidUntil: at(-1) }, { businessUntil: null }, { businessUntil: at(-1) }]) {
    const calls = run(t, options);
    await assert.rejects(createPoster('seller', body, now), { code: 'PARTNER_REQUIRED' });
    assert.ok(!calls.some((call) => call.startsWith('hold')));
  }
});

test('the loser of a full home slot gets the next free start and is not charged', async (t) => {
  const taken = [...Array.from({ length: 4 }, () => ({ startsAt: at(-1), endsAt: at(12) })), { startsAt: at(-2), endsAt: at(3) }];
  const calls = run(t, { taken });
  await assert.rejects(createPoster('seller', body, now), (error: any) => {
    assert.equal(error.code, 'POSTER_SLOT_FULL');
    assert.equal(error.details.nextStartsAt, at(3).toISOString());
    return true;
  });
  assert.ok(!calls.some((call) => call.startsWith('hold') || call.startsWith('create')));
});

test('booking limits: monthly quota, concurrent posters, Professional end, lead time and cooldown', async (t) => {
  const cases: [Options, unknown, string][] = [
    [{ used: 4 }, body, 'POSTER_MONTHLY_LIMIT'],
    [{ own: 2 }, body, 'POSTER_ACTIVE_LIMIT'],
    [{ paidUntil: at(5) }, body, 'POSTER_AFTER_PROFESSIONAL'],
    [{ businessUntil: at(5) }, body, 'POSTER_AFTER_PROFESSIONAL'],
    [{}, { ...body, startsAt: at(15) }, 'POSTER_START_TOO_LATE'],
    [{ rejections: [at(-1), at(-3), at(-10)] }, body, 'POSTER_COOLDOWN'],
    [{ credits: 100_000 }, body, 'NOT_ENOUGH_CREDITS'],
  ];
  for (const [options, input, code] of cases) {
    const calls = run(t, options);
    await assert.rejects(createPoster('seller', input as never, now), { code }, code);
    assert.ok(!calls.some((call) => call.startsWith('create')), code);
  }
});

test('cancelling before the start refunds the hold; stopping a running poster does not', async (t) => {
  let calls = run(t, { poster: { status: 'APPROVED', startsAt: at(2), endsAt: at(9) } });
  assert.equal((await stopPoster('seller', 'poster', now)).refunded, 315000);
  assert.ok(calls.includes('hold:RELEASED') && calls.includes('update:STOPPED'));

  calls = run(t, { poster: { status: 'APPROVED', startsAt: at(-1), endsAt: at(6) } });
  assert.equal((await stopPoster('seller', 'poster', now)).refunded, 0);
  assert.ok(!calls.some((call) => call.startsWith('hold')) && calls.includes('update:STOPPED'));

  run(t, { poster: { status: 'REJECTED' } });
  await assert.rejects(stopPoster('seller', 'poster', now), { code: 'POSTER_NOT_STOPPABLE' });
});
