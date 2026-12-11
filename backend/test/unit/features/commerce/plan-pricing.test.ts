import assert from 'node:assert/strict';
import test from 'node:test';
import { PLAN_PERIOD_MS, planPriceCredits, quotePlan, YEAR_PERIOD_MS } from '../../../../src/features/commerce/plan-pricing.js';

const now = new Date('2026-11-11T00:00:00Z');
const growing = { packageId: 'growing', priorityLevel: 2, priceCredits: 99, periodMonths: 1 };
const pro = { packageId: 'pro', priorityLevel: 3, priceCredits: 179, periodMonths: 1 };
const at = (days: number) => new Date(now.getTime() + days * 86_400_000);

test('plan price: 1 xu = 1 đ, rounded up, with the Professional / Đối tác discount', () => {
  assert.equal(planPriceCredits(99000), 99000);
  assert.equal(planPriceCredits('299500'), 299500);
  assert.equal(planPriceCredits(179000, 7), 166470, '179.000đ giảm 7% = 166.470 xu');
  assert.equal(planPriceCredits(49000, 10), 44100);
  assert.equal(planPriceCredits(99999, 7), 93000, '92.999,07đ làm tròn lên 93.000 xu');
});

test('new plan and expired plan pay full price for one period', () => {
  assert.deepEqual(quotePlan(growing, null, now),
    { mode: 'NEW', price: 99, periodMonths: 1, credit: 0, amount: 99, endsAt: new Date(now.getTime() + PLAN_PERIOD_MS) });
  assert.equal(quotePlan(growing, { ...pro, endsAt: at(-1) }, now)!.mode, 'NEW');
  const yearly = quotePlan({ ...growing, priceCredits: 990, periodMonths: 12 }, null, now)!;
  assert.equal(yearly.endsAt.getTime(), now.getTime() + YEAR_PERIOD_MS);
});

test('renew adds one period after the current end, monthly or yearly', () => {
  const quote = quotePlan(growing, { ...growing, endsAt: at(10) }, now)!;
  assert.deepEqual([quote.mode, quote.amount, quote.endsAt.getTime()], ['RENEW', 99, at(40).getTime()]);
  const yearly = quotePlan({ ...growing, priceCredits: 990, periodMonths: 12 }, { ...growing, endsAt: at(10) }, now)!;
  assert.deepEqual([yearly.mode, yearly.amount, yearly.endsAt.getTime()], ['RENEW', 990, at(375).getTime()]);
});

test('upgrade credits the unused part of the old plan', () => {
  // Growing 99 xu còn 15/30 ngày = 49 xu, lên Pro 179 xu trả thêm 130 xu
  const quote = quotePlan(pro, { ...growing, endsAt: at(15) }, now)!;
  assert.deepEqual([quote.mode, quote.credit, quote.amount], ['UPGRADE', 49, 130]);
  // Gói năm còn nửa năm được trừ theo 365 ngày
  const fromYear = quotePlan({ ...pro, priceCredits: 1790, periodMonths: 12 },
    { ...growing, priceCredits: 990, periodMonths: 12, endsAt: at(182.5) }, now)!;
  assert.deepEqual([fromYear.credit, fromYear.amount], [495, 1295]);
});

test('downgrade waits until the higher plan ends', () => {
  assert.equal(quotePlan(growing, { ...pro, endsAt: at(5) }, now), null);
});
