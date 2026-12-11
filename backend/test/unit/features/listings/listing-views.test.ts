import assert from 'node:assert/strict';
import test from 'node:test';
import { prisma } from '../../../../src/lib/prisma.js';
import { viewListing } from '../../../../src/features/listings/services/listing.service.js';

/**
 * Ghi lại cờ "không cộng lượt" gửi vào câu UPDATE lượt xem. Người bán không
 * tìm thấy nên viewListing dừng (404) ngay sau bước đếm, không cần dựng đủ DTO.
 */
async function countedWith(viewer: Parameters<typeof viewListing>[0], options: { refresh?: boolean; seenToday?: boolean } = {}) {
  const skips: boolean[] = [];
  const raw = prisma as unknown as Record<string, unknown>;
  const saved = { queryRaw: raw.$queryRaw, transaction: raw.$transaction, listing: raw.listing, user: raw.user, category: raw.category, listingFavorite: raw.listingFavorite, listingRecentView: raw.listingRecentView, executeRaw: raw.$executeRaw };
  raw.$queryRaw = async (strings: TemplateStringsArray, ...values: unknown[]) => {
    const sql = strings.join('?');
    if (sql.includes('"ListingRecentView"')) return [{ seen: options.seenToday ?? false }];
    skips.push(values[0] as boolean);
    return [{ viewCount: 1 }];
  };
  raw.$transaction = async (work: unknown) => (Array.isArray(work) ? Promise.all(work) : work);
  raw.listing = { findFirst: async () => ({ id: 'l1', ownerId: 'seller', categoryId: null }), count: async () => 0 };
  raw.user = { findUnique: async () => null };
  raw.category = { findUnique: async () => null };
  raw.listingFavorite = { findUnique: async () => null };
  raw.listingRecentView = { upsert: async () => ({}) };
  raw.$executeRaw = async () => 0;
  try {
    await assert.rejects(viewListing(viewer, 'l1', { refresh: options.refresh }), { code: 'LISTING_NOT_FOUND' });
  } finally {
    Object.assign(raw, { $queryRaw: saved.queryRaw, $transaction: saved.transaction, listing: saved.listing, user: saved.user, category: saved.category, listingFavorite: saved.listingFavorite, listingRecentView: saved.listingRecentView, $executeRaw: saved.executeRaw });
  }
  assert.equal(skips.length, 1);
  return !skips[0];
}

const buyer = { userId: 'buyer', role: 'USER' } as Parameters<typeof viewListing>[0];

test('a first visit counts one view, for guests and signed-in buyers', async () => {
  assert.equal(await countedWith(undefined), true);
  assert.equal(await countedWith(buyer), true);
});

test('background refreshes of an open listing never count as views', async () => {
  assert.equal(await countedWith(undefined, { refresh: true }), false);
  assert.equal(await countedWith(buyer, { refresh: true }), false);
});

test('a buyer who already viewed the listing today is not counted again', async () => {
  assert.equal(await countedWith(buyer, { seenToday: true }), false);
});
