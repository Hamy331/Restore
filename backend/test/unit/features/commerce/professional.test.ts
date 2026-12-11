import assert from 'node:assert/strict';
import test from 'node:test';
import { PROFESSIONAL_MONTH_MS, professionalAmount, professionalPeriod, professionalStatus } from '../../../../src/features/commerce/professional.js';

const now = new Date('2026-11-15T00:00:00Z');
const at = (days: number) => new Date(now.getTime() + days * 86_400_000);

test('status: active while paid, expired after the paid end, none before the first payment', () => {
  assert.deepEqual(professionalStatus(null, now), { status: 'NONE', active: false, endsAt: null });
  assert.deepEqual(professionalStatus({ paidUntil: null }, now), { status: 'NONE', active: false, endsAt: null });
  assert.deepEqual(professionalStatus({ paidUntil: at(80) }, now), { status: 'ACTIVE', active: true, endsAt: at(80) });
  assert.deepEqual(professionalStatus({ paidUntil: at(-1) }, now), { status: 'EXPIRED', active: false, endsAt: null });
  assert.equal(professionalStatus({ paidUntil: now }, now).active, false);
});

test('paid period starts now or after the current paid end, never earlier than now', () => {
  const first = professionalPeriod(null, 3, now);
  assert.deepEqual([first.startsAt, first.endsAt], [now, new Date(now.getTime() + 3 * PROFESSIONAL_MONTH_MS)]);
  const renew = professionalPeriod({ paidUntil: at(5) }, 3, now);
  assert.equal(renew.startsAt.getTime(), at(5).getTime());
  const lapsed = professionalPeriod({ paidUntil: at(-1) }, 3, now);
  assert.equal(lapsed.startsAt.getTime(), now.getTime());
});

test('price: 59.000 xu/month (1 xu = 1 đ), 1 to 12 months', () => {
  assert.equal(professionalAmount(59000, 1), 59000);
  assert.equal(professionalAmount(59000, 12), 708000);
});
