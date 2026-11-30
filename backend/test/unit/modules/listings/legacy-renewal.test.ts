import assert from 'node:assert/strict';
import test from 'node:test';
import { prisma } from '../../../../src/lib/prisma.js';
import { autoExtendDueListings } from '../../../../src/modules/listings/services/listing-lifecycle.service.js';

// Dọn cờ cũ trên mọi trạng thái, không kéo dài ngày hoặc tạo giao dịch xu.
test('legacy auto-renewal clears old flags without charging or extending listings', async () => {
  const rows = [
    { autoExtend: true, status: 'AVAILABLE', expiresAt: '2026-12-01' },
    { autoExtend: true, status: 'HIDDEN', expiresAt: '2026-12-02' },
    { autoExtend: false, status: 'DRAFT', expiresAt: null },
  ];
  const original = prisma.listing.updateMany;
  const transaction = prisma.$transaction;
  prisma.listing.updateMany = (async ({ where, data }: any) => {
    assert.deepEqual(where, { autoExtend: true });
    assert.deepEqual(data, { autoExtend: false });
    const changed = rows.filter(row => row.autoExtend);
    changed.forEach(row => { row.autoExtend = false; });
    return { count: changed.length };
  }) as never;
  prisma.$transaction = (async () => { throw new Error('Unexpected billing transaction'); }) as never;
  try {
    assert.equal(await autoExtendDueListings(), 0);
    assert.equal(await autoExtendDueListings(), 0);
    assert.deepEqual(rows.map(row => row.autoExtend), [false, false, false]);
    assert.deepEqual(rows.map(row => row.expiresAt), ['2026-12-01', '2026-12-02', null]);
  } finally {
    prisma.listing.updateMany = original;
    prisma.$transaction = transaction;
  }
});
