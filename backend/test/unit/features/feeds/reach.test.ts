import assert from 'node:assert/strict';
import test from 'node:test';
import { prisma } from '../../../../src/lib/prisma.js';
import { recordPostReach } from '../../../../src/features/feeds/services/feed.service.js';
import { recordReach } from '../../../../src/features/feeds/repositories/feed.repository.js';

test('Feed reach uses the signed-in viewer, deduplicates by Vietnam day and rejects unavailable posts', async () => {
  const id = '12345678-1234-1234-1234-123456789012';
  const writes: any[] = [];
  const savedFind = prisma.feedPost.findFirst, savedCreate = prisma.feedPostReach.createMany;
  prisma.feedPost.findFirst = (async () => ({ id })) as never;
  prisma.feedPostReach.createMany = (async (args: any) => { writes.push(args); return { count: 1 }; }) as never;
  try {
  await recordPostReach('viewer', id);
  await recordReach(id, 'viewer', new Date('2026-11-29T17:00:00Z'));
  assert.equal(writes[0].data[0].userId, 'viewer');
  assert.equal(writes[1].data[0].day.toISOString(), '2026-11-30T00:00:00.000Z');
  assert.ok(writes.every(row => row.skipDuplicates));
  prisma.feedPost.findFirst = (async () => null) as never;
  await assert.rejects(recordPostReach('viewer', id), { code: 'POST_NOT_FOUND' });
  assert.equal(writes.length, 2);
  } finally {
    prisma.feedPost.findFirst = savedFind;
    prisma.feedPostReach.createMany = savedCreate;
  }
});
