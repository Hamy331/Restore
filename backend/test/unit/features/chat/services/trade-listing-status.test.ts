import assert from 'node:assert/strict';
import test from 'node:test';
import { prisma } from '../../../../../src/lib/prisma.js';
import { changeAgreedListingStatus } from '../../../../../src/features/chat/services/trade.service.js';

test('trade listing actions require membership, an agreement and the seller', async (t) => {
  const lookup = prisma.conversation.findFirst;
  const findTrade = prisma.listingTrade.findUnique;
  t.after(() => {
    prisma.conversation.findFirst = lookup;
    prisma.listingTrade.findUnique = findTrade;
  });
  await assert.rejects(changeAgreedListingStatus('buyer', 'context', 'REJECTED'), { code: 'INVALID_STATUS' });
  prisma.conversation.findFirst = (async () => null) as never;
  await assert.rejects(changeAgreedListingStatus('stranger', 'context', 'SOLD'), { code: 'CONVERSATION_NOT_FOUND' });
  prisma.conversation.findFirst = (async () => ({ id: 'context', threadId: 'thread' })) as never;
  prisma.listingTrade.findUnique = (async () => null) as never;
  await assert.rejects(changeAgreedListingStatus('seller', 'context', 'SOLD'), { code: 'TRADE_CHANGED' });
  prisma.listingTrade.findUnique = (async () => ({ sellerId: 'seller', buyerId: 'buyer', listingId: 'listing' })) as never;
  await assert.rejects(changeAgreedListingStatus('seller', 'context', 'RESERVED'), { code: 'INVALID_STATUS' });
  await assert.rejects(changeAgreedListingStatus('buyer', 'context', 'SOLD'), { code: 'TRADE_FORBIDDEN' });
});
