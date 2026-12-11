import assert from 'node:assert/strict';
import test from 'node:test';
import { StoreTier } from '@prisma/client';
import { prisma } from '../../../../src/lib/prisma.js';
import { listPackages } from '../../../../src/features/commerce/services/store.service.js';

test('package comparison optionally includes free plan settings without changing the legacy catalog', async (t) => {
  const free = { id: 'free', tier: StoreTier.PERSONAL, monthlyPrice: 0, yearlyPrice: 0, draftLimit: 7 };
  const basic = { id: 'basic', tier: StoreTier.BASIC, monthlyPrice: 49500, yearlyPrice: 491500 };
  const requested: unknown[] = [];
  const original = prisma.storePackage.findMany;
  prisma.storePackage.findMany = (async (query: { where: { tier: { in: StoreTier[] } } }) => {
    requested.push(query);
    return query.where.tier.in.includes(StoreTier.PERSONAL) ? [free, basic] : [basic];
  }) as unknown as typeof prisma.storePackage.findMany;
  t.after(() => { prisma.storePackage.findMany = original; });
  const legacy = await listPackages();
  assert.deepEqual(legacy.map((item) => item.id), ['basic']);
  assert.equal(legacy[0]!.priceCredits, 49500);
  assert.equal(legacy[0]!.yearlyPriceCredits, 491500);
  const comparison = await listPackages(true);
  assert.deepEqual(comparison.map((item) => item.id), ['free', 'basic']);
  assert.equal(comparison[0]!.draftLimit, 7);
  assert.equal(comparison[0]!.priceCredits, 0);
  assert.equal(comparison[0]!.yearlyPriceCredits, 0);
  assert.deepEqual(requested, [
    { where: { tier: { in: [StoreTier.BASIC, StoreTier.GROWING, StoreTier.PRO] }, active: true }, orderBy: { priorityLevel: 'asc' } },
    { where: { tier: { in: [StoreTier.PERSONAL, StoreTier.BASIC, StoreTier.GROWING, StoreTier.PRO] }, active: true }, orderBy: { priorityLevel: 'asc' } },
  ]);
});
