import assert from 'node:assert/strict';
import test from 'node:test';
import { prisma } from '../../../../src/lib/prisma.js';
import { record } from '../../../../src/features/search/repositories/search.repository.js';

test('search history retains a separate daily account record before trimming recent history', async t => {
  const daily: any[] = [];
  const db = {
    searchHistory: { upsert: async () => ({}), findMany: async () => [], deleteMany: async () => assert.fail('nothing to trim') },
    searchKeywordDaily: { createMany: async (args: any) => { daily.push(args); } },
  };
  t.mock.method(prisma, '$transaction', async (work: any) => work(db));
  await record('viewer', 'Ghế gỗ', 'ghe go', new Date('2026-11-29T16:59:59Z'));
  await record('viewer', 'Ghế gỗ', 'ghe go', new Date('2026-11-29T17:00:00Z'));
  assert.deepEqual(daily.map(row => row.data[0].day.toISOString()), ['2026-11-29T00:00:00.000Z', '2026-11-30T00:00:00.000Z']);
  assert.ok(daily.every(row => row.skipDuplicates && row.data[0].userId === 'viewer'));
});
