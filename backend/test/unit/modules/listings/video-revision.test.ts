import assert from 'node:assert/strict';
import test from 'node:test';
import { Prisma } from '@prisma/client';
import { prisma } from '../../../../src/lib/prisma.js';
import { draftInput } from '../../../../src/modules/listings/listing.validator.js';
import { updateListing } from '../../../../src/modules/listings/services/listing.service.js';

test('editing an approved listing keeps the public video and stores its replacement in the pending revision', async () => {
  const oldVideo = '/api/v1/media/listing-videos/seller_12345678-1234-1234-1234-123456789012.mp4';
  const newVideo = '/api/v1/media/listing-videos/seller_22345678-1234-1234-1234-123456789012.mp4';
  const current = { id: 'listing', ownerId: 'seller', categoryId: 'other', subcategoryId: null,
    title: 'Tủ gỗ cũ', description: '', price: new Prisma.Decimal(1000), status: 'AVAILABLE', condition: 'USED_GOOD',
    images: ['image.jpg'], videoUrl: oldVideo, attributes: {}, location: null, revision: null,
    owner: { id: 'seller', fullName: 'Chủ tin', _count: { listings: 0 }, storeSubscription: null, shop: null }, category: null,
  };
  let revision: any;
  const db = {
    listing: { findFirst: async () => current, findUniqueOrThrow: async () => ({ ...current, revision }) },
    listingRevision: { upsert: async ({ create }: any) => { revision = { ...create, price: new Prisma.Decimal(create.price), updatedAt: new Date() }; } },
    category: { findFirst: async () => ({ id: 'other', metadata: {} }) },
    conditionPolicy: { findUnique: async () => ({ active: true }) },
    professionalSubscription: { findUnique: async () => ({ paidUntil: new Date('2099-01-01'), trialStartsAt: null, trialEndsAt: null }) },
    shop: { findUnique: async () => ({ status: 'APPROVED', verificationType: null }) },
    listingVideoUpload: { findUnique: async () => ({ ownerId: 'seller', bytes: 100, durationSeconds: 10 }) },
  };
  const transaction = prisma.$transaction;
  prisma.$transaction = (async (work: any) => work(db)) as never;
  try {
    const data = draftInput({ title: 'Tủ gỗ mới', price: '1000', categoryId: 'other', condition: 'USED_GOOD', videoUrl: newVideo });
    const result = await updateListing('seller', 'listing', data as never);
    assert.equal(result.videoUrl, oldVideo);
    assert.equal(result.pendingEdit?.videoUrl, newVideo);
    assert.equal(current.videoUrl, oldVideo);
    assert.equal(revision.videoUrl, newVideo);
  } finally { prisma.$transaction = transaction; }
});
