import assert from 'node:assert/strict';
import test from 'node:test';
import { Prisma } from '@prisma/client';
import { openOffer } from '../../../../../src/features/chat/services/trade.rules.js';

const fakeTx = (created: unknown[]) =>
  ({
    listingTrade: { findUnique: async () => null },
    offer: {
      updateMany: async () => ({ count: 0 }),
      findFirst: async () => null,
      count: async () => 0,
      create: async ({ data }: any) => (created.push(data), { id: 'offer1' }),
    },
  }) as unknown as Prisma.TransactionClient;

const listing = (isNegotiable: boolean) => ({
  id: 'rice', ownerId: 'seller', price: new Prisma.Decimal(25_000), allowSale: true, status: 'AVAILABLE', isNegotiable,
});

test('fixed-price listings only accept a buy request at the listed price', async () => {
  const created: unknown[] = [];
  const tx = fakeTx(created);
  const input = { contextId: 'ctx', buyerId: 'buyer', listing: listing(false) };

  await assert.rejects(openOffer(tx, { ...input, amount: 22_000 }), { code: 'FIXED_PRICE' });
  await assert.rejects(openOffer(tx, { ...input, amount: 30_000 }), { code: 'INVALID_OFFER' });
  assert.equal(created.length, 0);

  assert.equal(await openOffer(tx, { ...input, amount: 25_000 }), 'offer1');
  assert.equal(created.length, 1);
});

test('negotiable listings still accept a lower offer', async () => {
  const created: unknown[] = [];
  const id = await openOffer(fakeTx(created), { contextId: 'ctx', buyerId: 'buyer', amount: 22_000, listing: listing(true) });
  assert.equal(id, 'offer1');
});
