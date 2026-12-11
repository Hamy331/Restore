import assert from 'node:assert/strict';
import test from 'node:test';
import { Prisma } from '@prisma/client';
import { prisma } from '../../../../src/lib/prisma.js';
import { draftInput } from '../../../../src/features/listings/listing.validator.js';
import { updateListing } from '../../../../src/features/listings/services/listing.service.js';

test('older apps that still send a listing video have it ignored, the edit itself goes to review', async () => {
  const newVideo = '/api/v1/media/listing-videos/seller_22345678-1234-1234-1234-123456789012.mp4';
  const current = { id: 'listing', ownerId: 'seller', categoryId: 'other', subcategoryId: null,
    title: 'Tủ gỗ cũ', description: '', price: new Prisma.Decimal(1000), status: 'AVAILABLE', condition: 'USED_GOOD',
    images: ['image.jpg'], attributes: {}, location: null, revision: null,
    owner: { id: 'seller', fullName: 'Chủ tin', _count: { listings: 0 }, storeSubscription: null, shop: null }, category: null,
  };
  let revision: any;
  const db = {
    listing: { findFirst: async () => current, findUniqueOrThrow: async () => ({ ...current, revision }) },
    listingRevision: { upsert: async ({ create }: any) => { revision = { ...create, price: new Prisma.Decimal(create.price), updatedAt: new Date() }; } },
    category: { findFirst: async () => ({ id: 'other', metadata: {} }) },
    conditionPolicy: { findUnique: async () => ({ active: true }) },
    professionalSubscription: { findUnique: async () => ({ paidUntil: new Date('2099-01-01') }) },
    shop: { findUnique: async () => ({ status: 'APPROVED', verificationType: null }) },
  };
  const transaction = prisma.$transaction;
  prisma.$transaction = (async (work: any) => work(db)) as never;
  try {
    const data = draftInput({ title: 'Tủ gỗ mới', price: '1000', categoryId: 'other', condition: 'USED_GOOD', videoUrl: newVideo });
    assert.equal('videoUrl' in data, false);
    const result = await updateListing('seller', 'listing', data as never);
    assert.equal(result.pendingEdit?.title, 'Tủ gỗ mới');
    assert.equal('videoUrl' in result, false);
    assert.equal('videoUrl' in (result.pendingEdit ?? {}), false);
    assert.equal('videoUrl' in revision, false);
  } finally { prisma.$transaction = transaction; }
});
