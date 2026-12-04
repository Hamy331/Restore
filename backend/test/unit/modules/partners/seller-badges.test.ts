import assert from 'node:assert/strict';
import { test } from 'node:test';
import { sellerBadges } from '../../../../src/modules/partners/seller-badges.js';

const now = new Date('2026-12-04T03:00:00Z');
const approvedAt = new Date('2026-10-01T00:00:00Z');
const application = { status: 'APPROVED' as const, warrantyMonths: 6, returnDays: 15, approvedAt };

test('personal sellers have no badges', () => {
  assert.deepEqual(sellerBadges({ professionalSubscription: null, partnerApplication: null }, now),
    { isProfessional: false, isPartner: false, partnerPolicy: null, partnerSince: null });
  assert.equal(sellerBadges(null, now).isProfessional, false);
});

test('Professional comes from a paid period that has not ended', () => {
  assert.equal(sellerBadges({ professionalSubscription: { paidUntil: new Date('2027-01-01') } }, now).isProfessional, true);
  assert.equal(sellerBadges({ professionalSubscription: { paidUntil: now } }, now).isProfessional, false);
  assert.equal(sellerBadges({ professionalSubscription: { paidUntil: null } }, now).isProfessional, false);
});

test('Đối tác needs an approved application and an active Professional period', () => {
  const active = { professionalSubscription: { paidUntil: new Date('2027-01-01') } };
  assert.deepEqual(sellerBadges({ ...active, partnerApplication: application }, now), {
    isProfessional: true, isPartner: true, partnerPolicy: { warrantyMonths: 6, returnDays: 15 }, partnerSince: approvedAt,
  });
  for (const status of ['PENDING', 'REJECTED', 'EXPIRED'] as const) {
    assert.equal(sellerBadges({ ...active, partnerApplication: { ...application, status } }, now).isPartner, false, status);
  }
  // Professional hết hạn: ẩn cả nhãn Đối tác và chính sách
  const lapsed = sellerBadges({ professionalSubscription: { paidUntil: new Date('2026-12-01') }, partnerApplication: application }, now);
  assert.deepEqual(lapsed, { isProfessional: false, isPartner: false, partnerPolicy: null, partnerSince: null });
});
