import assert from 'node:assert/strict';
import test from 'node:test';
import { splitSpend } from '../../../../src/modules/credits/credit.hold.js';
import { cycleWindow, earliestCycleStart, groupFor, groupQuotas, quotaLimit, serviceCredits } from '../../../../src/modules/commerce/seller-pricing.js';
import { categorySummaries } from '../../../../src/modules/listings/posting-quota.js';

const member = (subcategoryId: string, attributeKey = '', attributeValue = '') => ({ subcategoryId, attributeKey, attributeValue });
const groups = [
  { id: 'vehicles-main', name: 'Ô tô · Xe máy', baseLimit: 1, cycleMonths: 1, members: [member('o-to'), member('xe-may')] },
  { id: 'car-parts', name: 'Phụ tùng ô tô', baseLimit: 25, cycleMonths: 1, members: [member('phu-tung-xe', 'part_type', 'car')] },
  { id: 'other-parts', name: 'Phụ tùng xe còn lại', baseLimit: 12, cycleMonths: 3, members: [member('phu-tung-xe')] },
  { id: 'phones', name: 'Điện thoại', baseLimit: 2, cycleMonths: 1, members: [member('dien-thoai')] },
];
// 15/11/2026 10:00 giờ Việt Nam
const now = new Date('2026-11-15T03:00:00Z');
const posted = (subcategoryId: string, iso: string, attributes: unknown = {}) => ({ subcategoryId, attributes, publishedAt: new Date(iso) });

test('limit = base x Business multiplier, rounded down', () => {
  assert.deepEqual([100, 150, 200, 300].map((m) => quotaLimit(1, m)), [1, 1, 2, 3]);
  assert.deepEqual([100, 150, 200, 300].map((m) => quotaLimit(25, m)), [25, 37, 50, 75]);
  assert.deepEqual([100, 150, 200, 300].map((m) => quotaLimit(15, m)), [15, 22, 30, 45]);
});

test('cycles follow Vietnam time: calendar month, or quarter for 3-month groups', () => {
  assert.deepEqual(cycleWindow(now, 1), { start: new Date('2026-10-31T17:00:00Z'), end: new Date('2026-11-30T17:00:00Z') });
  assert.deepEqual(cycleWindow(now, 3), { start: new Date('2026-09-30T17:00:00Z'), end: new Date('2026-12-31T17:00:00Z') });
  // 23:30 ngày 31/10 UTC đã là ngày 1/11 ở Việt Nam
  assert.equal(cycleWindow(new Date('2026-10-31T17:30:00Z'), 1).start.toISOString(), '2026-10-31T17:00:00.000Z');
  assert.equal(earliestCycleStart(groups, now).toISOString(), '2026-09-30T17:00:00.000Z');
});

test('a part matching an attribute goes to its own group, other parts to the general one', () => {
  assert.equal(groupFor(groups, 'phu-tung-xe', { part_type: 'car' })?.id, 'car-parts');
  assert.equal(groupFor(groups, 'phu-tung-xe', { part_type: 'motorbike' })?.id, 'other-parts');
  assert.equal(groupFor(groups, 'phu-tung-xe', null)?.id, 'other-parts');
  assert.equal(groupFor(groups, 'sach', {}), null);
  assert.equal(groupFor(groups, null, {}), null);
});

test('posts in the current cycle use the group quota; older posts do not', () => {
  const listings = [
    posted('o-to', '2026-11-02T00:00:00Z'),
    posted('xe-may', '2026-10-20T00:00:00Z'), // tháng trước
    posted('phu-tung-xe', '2026-10-05T00:00:00Z', { part_type: 'truck' }), // cùng quý
    posted('phu-tung-xe', '2026-11-03T00:00:00Z', { part_type: 'car' }),
  ];
  const free = groupQuotas(groups, listings, 100, now);
  const byId = Object.fromEntries(free.map((item) => [item.groupId, item]));
  assert.deepEqual([byId['vehicles-main'].used, byId['vehicles-main'].limit, byId['vehicles-main'].freeAvailable], [1, 1, false]);
  assert.deepEqual([byId['car-parts'].used, byId['other-parts'].used, byId['other-parts'].cycleMonths], [1, 1, 3]);
  const pro = groupQuotas(groups, listings, 300, now);
  assert.equal(pro.find((item) => item.groupId === 'vehicles-main')!.freeAvailable, true, 'Pro có 3 lượt');
});

test('category summary adds up its groups and stays open while any group has room', () => {
  const quotas = groupQuotas(groups, [posted('o-to', '2026-11-02T00:00:00Z')], 100, now);
  const [vehicles, books] = categorySummaries(
    [{ id: 'vehicles', subcategoryIds: ['o-to', 'xe-may', 'phu-tung-xe'] }, { id: 'books', subcategoryIds: ['sach'] }], groups, quotas);
  assert.deepEqual([vehicles.used, vehicles.limit, vehicles.freeAvailable, vehicles.groupIds],
    [1, 38, true, ['vehicles-main', 'car-parts', 'other-parts']]);
  assert.deepEqual([books.limit, books.freeAvailable, books.blockedBy], [0, true, null], 'không thuộc nhóm nào thì không giới hạn');
});

test('service price: 1 xu = 1 đ after the Business discount, rounded up, at least 1 xu', () => {
  assert.equal(serviceCredits(20000), 20000);
  assert.equal(serviceCredits(13000, 5), 12350);
  assert.equal(serviceCredits(9000, 7), 8370);
  assert.equal(serviceCredits(259, 7), 241, '240,87đ làm tròn lên 241 xu');
  assert.equal(serviceCredits(1, 10), 1);
  assert.equal(serviceCredits(0, 5), 0);
});

test('spending takes bonus credits first', () => {
  assert.deepEqual(splitSpend(15, 10), { bonusAmount: 10, paidAmount: 5 });
  assert.deepEqual(splitSpend(5, 30), { bonusAmount: 5, paidAmount: 0 });
  assert.deepEqual(splitSpend(5, 0), { bonusAmount: 0, paidAmount: 5 });
});
