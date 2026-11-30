import assert from 'node:assert/strict';
import test from 'node:test';
import { addableDays, addDays, approvalWindow, approvedExpiry, daysLeft, extendedExpiry, isExpired, normalizeTitle } from '../../../../src/modules/listings/listing-lifecycle.js';

const now = new Date('2026-11-11T00:00:00Z');

test('expiry: null never expires, past date does', () => {
  assert.equal(isExpired(null, now), false);
  assert.equal(isExpired(addDays(now, -1), now), true);
  assert.equal(isExpired(addDays(now, 1), now), false);
});

test('approval keeps a running expiry, otherwise starts a new period', () => {
  const running = addDays(now, 10);
  assert.equal(approvedExpiry(running, now, 30), running);
  assert.deepEqual(approvedExpiry(addDays(now, -2), now, 30), addDays(now, 30));
  assert.deepEqual(approvedExpiry(null, now, 60), addDays(now, 60));
});

test('approval starts on the scheduled day, or now when approved late', () => {
  assert.deepEqual(approvalWindow(null, addDays(now, 3), now, 30), { expiresAt: addDays(now, 33), startsAt: addDays(now, 3), scheduled: true });
  assert.deepEqual(approvalWindow(null, addDays(now, -1), now, 30), { expiresAt: addDays(now, 30), startsAt: null, scheduled: false });
  const running = addDays(now, 10);
  assert.deepEqual(approvalWindow(running, addDays(now, 3), now, 30), { expiresAt: running, startsAt: null, scheduled: false });
});

test('extend any number of days up to the category maximum', () => {
  assert.equal(addableDays(addDays(now, 30), now, 120), 90);
  assert.equal(addableDays(null, now, 60), 60);
  assert.equal(addableDays(addDays(now, 130), now, 120), 0);
  assert.deepEqual(extendedExpiry(addDays(now, 5), now, 30), addDays(now, 35));
  assert.deepEqual(extendedExpiry(addDays(now, -5), now, 30), addDays(now, 30));
  assert.equal(daysLeft(addDays(now, 4.2), now), 5);
});

test('titles match regardless of accents, case and punctuation', () => {
  assert.equal(normalizeTitle('Điện thoại  iPhone 13 - Pro!'), normalizeTitle('dien thoai iphone 13 pro'));
  assert.notEqual(normalizeTitle('iPhone 13'), normalizeTitle('iPhone 14'));
});
