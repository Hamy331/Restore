import assert from 'node:assert/strict';
import test from 'node:test';
import { PROFESSIONAL_MONTH_MS, professionalAmount, professionalPeriod, professionalStatus } from '../../../../src/modules/commerce/professional.js';

const now = new Date('2026-11-15T00:00:00Z');
const at = (days: number) => new Date(now.getTime() + days * 86_400_000);

test('status: trial, paid, expired, none', () => {
  assert.deepEqual(professionalStatus(null, now), { status: 'NONE', active: false, endsAt: null, trialUsed: false });
  const trial = professionalStatus({ trialStartsAt: at(-10), trialEndsAt: at(20), paidUntil: null }, now);
  assert.deepEqual([trial.status, trial.active, trial.endsAt?.getTime(), trial.trialUsed], ['TRIAL', true, at(20).getTime(), true]);
  const paid = professionalStatus({ trialStartsAt: at(-40), trialEndsAt: at(-10), paidUntil: at(80) }, now);
  assert.deepEqual([paid.status, paid.active], ['PAID', true]);
  const expired = professionalStatus({ trialStartsAt: at(-40), trialEndsAt: at(-10), paidUntil: null }, now);
  assert.deepEqual([expired.status, expired.active, expired.trialUsed], ['EXPIRED', false, true]);
});

test('paid period starts after the trial or the current paid end, never earlier than now', () => {
  const afterTrial = professionalPeriod({ trialStartsAt: at(-10), trialEndsAt: at(20), paidUntil: null }, 3, now);
  assert.deepEqual([afterTrial.startsAt, afterTrial.endsAt], [at(20), new Date(at(20).getTime() + 3 * PROFESSIONAL_MONTH_MS)]);
  const renew = professionalPeriod({ trialStartsAt: at(-100), trialEndsAt: at(-70), paidUntil: at(5) }, 3, now);
  assert.equal(renew.startsAt.getTime(), at(5).getTime());
  const lapsed = professionalPeriod({ trialStartsAt: at(-100), trialEndsAt: at(-70), paidUntil: at(-1) }, 3, now);
  assert.equal(lapsed.startsAt.getTime(), now.getTime());
});

test('price: 99.000đ/month, minimum 3 months = 297 xu', () => {
  assert.equal(professionalAmount(99000, 3), 297);
  assert.equal(professionalAmount(99000, 12), 1188);
});
