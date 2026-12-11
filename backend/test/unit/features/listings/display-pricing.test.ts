import assert from 'node:assert/strict';
import { test } from 'node:test';
import { displayPacks, extendCredits, isDisplayPack } from '../../../../src/features/listings/display-pricing.js';

const vehicles = [{ days: 15, vnd: 9000 }, { days: 30, vnd: 15000 }];
const other = [{ days: 30, vnd: 6000 }, { days: 15, vnd: 4000 }];

test('only +15 and +30 days can be bought', () => {
  assert.deepEqual([15, 30, 7, 60, 0].map(isDisplayPack), [true, true, false, false, false]);
});

test('extension costs the table price (1 xu = 1 đ) after the Business discount, rounded up', () => {
  assert.deepEqual([15, 30].map((days) => extendCredits(days, vehicles, 0)), [9000, 15000]);
  assert.deepEqual([15, 30].map((days) => extendCredits(days, other, 0)), [4000, 6000]);
  assert.equal(extendCredits(30, vehicles, 10), 13500, 'Pro giảm 10%');
  assert.equal(extendCredits(15, [{ days: 15, vnd: 333 }], 7), 310, '309,69đ làm tròn lên 310 xu');
  assert.equal(extendCredits(60, vehicles, 0), null, 'không có mốc 60 ngày');
  assert.equal(extendCredits(15, [], 0), null, 'chưa có bảng giá');
});

test('app packs list both prices in order and skip missing ones', () => {
  assert.deepEqual(displayPacks(other, 5), [
    { days: 15, vnd: 4000, credits: 3800, discountPercent: 5 },
    { days: 30, vnd: 6000, credits: 5700, discountPercent: 5 },
  ]);
  assert.deepEqual(displayPacks([{ days: 30, vnd: 12000 }, { days: 15, vnd: 0 }], 0), [{ days: 30, vnd: 12000, credits: 12000, discountPercent: 0 }]);
});
