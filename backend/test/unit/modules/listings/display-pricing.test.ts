import assert from 'node:assert/strict';
import { test } from 'node:test';
import { extraDaysCredits, freeDaysFor, legacyPacks, postingDisplayQuote, suggestedPack } from '../../../../src/modules/listings/display-pricing.js';

const free = { freeDaysPercent: 100, extendDiscountPercent: 0 };
const growing = { freeDaysPercent: 110, extendDiscountPercent: 7 };
const pro = { freeDaysPercent: 120, extendDiscountPercent: 8 };
const vehicles = { displayDays: 30, maxDisplayDays: 180, dayPrices: [{ days: 30, vnd: 15000 }, { days: 60, vnd: 27000 }] };
const electronics = { displayDays: 45, maxDisplayDays: 180, dayPrices: [{ days: 30, vnd: 12000 }, { days: 60, vnd: 21000 }] };
const other = { displayDays: 45, maxDisplayDays: 120, dayPrices: [{ days: 60, vnd: 10000 }, { days: 30, vnd: 6000 }] };

test('packs cost the table price, odd days use the 30-day daily price', () => {
  assert.deepEqual([30, 60].map((days) => extraDaysCredits(days, vehicles, free)), [15, 27]);
  assert.deepEqual([30, 60].map((days) => extraDaysCredits(days, other, free)), [6, 10]);
  assert.equal(extraDaysCredits(7, vehicles, free), 4, '7 x 15.000 / 30 = 3.500đ, làm tròn lên 4 xu');
  assert.equal(extraDaysCredits(1, other, free), 1, 'ít nhất 1 xu');
  assert.equal(extraDaysCredits(0, vehicles, free), 0);
  assert.equal(extraDaysCredits(30, { dayPrices: [] }, free), 0, 'chưa có bảng giá thì không tính');
});

test('Business discounts apply before converting to points', () => {
  assert.equal(extraDaysCredits(60, electronics, growing), 20, '21.000đ giảm 7% = 19.530đ');
  assert.equal(extraDaysCredits(30, vehicles, pro), 14, '15.000đ giảm 8% = 13.800đ');
});

test('Growing adds 10% and Pro 20% free days, rounded down, capped at the maximum', () => {
  assert.deepEqual([free, growing, pro].map((plan) => freeDaysFor(vehicles, plan)), [30, 33, 36]);
  assert.deepEqual([free, growing, pro].map((plan) => freeDaysFor(electronics, plan)), [45, 49, 54]);
  assert.equal(freeDaysFor({ displayDays: 45, maxDisplayDays: 50 }, pro), 50);
});

test('suggests a pack when it costs the same or less', () => {
  assert.deepEqual(suggestedPack(55, 180, vehicles, free), { days: 60, credits: 27 });
  assert.equal(suggestedPack(10, 180, vehicles, free), null);
  assert.equal(suggestedPack(30, 180, vehicles, free), null);
  assert.equal(suggestedPack(55, 50, vehicles, free), null, 'mốc vượt tối đa thì không gợi ý');
});

test('posting quote charges only the days above the free ones', () => {
  assert.deepEqual(postingDisplayQuote(null, vehicles, free), { freeDays: 30, displayDays: 30, paidDays: 0, credits: 0 });
  assert.deepEqual(postingDisplayQuote(60, vehicles, free), { freeDays: 30, displayDays: 60, paidDays: 30, credits: 15 });
});

test('legacy packs for older app builds', () => {
  assert.deepEqual(legacyPacks(vehicles), { dayPackCredits: 15, packs: [{ days: 30, discountPercent: 0, vnd: 15000 }, { days: 60, discountPercent: 10, vnd: 27000 }] });
  assert.deepEqual(legacyPacks(other).packs.map((item) => item.discountPercent), [0, 17]);
});

test('app day packs preserve exact VND prices configured by admin', () => {
  const rule = { dayPrices: [{ days: 60, vnd: 20555 }, { days: 30, vnd: 12345 }] };
  const payload = legacyPacks(rule);
  assert.equal(payload.dayPackCredits, 13);
  assert.deepEqual(payload.packs.map(({ days, vnd }) => ({ days, vnd })), [
    { days: 30, vnd: 12345 }, { days: 60, vnd: 20555 },
  ]);
  assert.deepEqual(legacyPacks({ dayPrices: [] }), { dayPackCredits: 0, packs: [] });
});
