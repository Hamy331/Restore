import assert from 'node:assert/strict';
import { test } from 'node:test';
import { partnerStatus, sellerBadges } from '../../../../src/features/partners/seller-badges.js';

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

const business = (endsAt: Date, tier = 'BASIC') => ({ startsAt: new Date('2026-11-01'), endsAt, package: { tier } });
const DAY = 86_400_000;

test('Đối tác needs an approved application, an active Professional period and a paid Business plan', () => {
  const active = { professionalSubscription: { paidUntil: new Date('2027-01-01') }, storeSubscription: business(new Date('2027-01-01')) };
  assert.deepEqual(sellerBadges({ ...active, partnerApplication: application }, now), {
    isProfessional: true, isPartner: true, partnerPolicy: { warrantyMonths: 6, returnDays: 15 }, partnerSince: approvedAt,
  });
  for (const status of ['PENDING', 'REJECTED', 'EXPIRED'] as const) {
    assert.equal(sellerBadges({ ...active, partnerApplication: { ...application, status } }, now).isPartner, false, status);
  }
  // Professional hết hạn: ẩn cả nhãn Đối tác và chính sách
  const lapsed = sellerBadges({ ...active, professionalSubscription: { paidUntil: new Date('2026-12-01') }, partnerApplication: application }, now);
  assert.deepEqual(lapsed, { isProfessional: false, isPartner: false, partnerPolicy: null, partnerSince: null });
  // Gói Business hết hạn, gói Miễn phí hoặc chưa có gói: vẫn Professional nhưng ẩn nhãn Đối tác
  for (const storeSubscription of [business(new Date('2026-12-01')), business(new Date('2027-01-01'), 'PERSONAL'), null]) {
    const badges = sellerBadges({ ...active, storeSubscription, partnerApplication: application }, now);
    assert.deepEqual([badges.isProfessional, badges.isPartner, badges.partnerPolicy], [true, false, null]);
  }
});

test('partner state: suspended for 14 days after the first fee lapses, then expired', () => {
  const later = new Date('2027-01-01');
  assert.deepEqual(partnerStatus(null, later, later, now), { state: 'NONE', graceEndsAt: null });
  assert.deepEqual(partnerStatus({ ...application, status: 'PENDING' }, later, later, now), { state: 'PENDING', graceEndsAt: null });
  assert.deepEqual(partnerStatus(application, later, later, now), { state: 'APPROVED', graceEndsAt: null });
  // Business hết 3 ngày trước: còn 11 ngày ân hạn
  const businessEnd = new Date(now.getTime() - 3 * DAY);
  assert.deepEqual(partnerStatus(application, later, businessEnd, now),
    { state: 'SUSPENDED', graceEndsAt: new Date(businessEnd.getTime() + 14 * DAY) });
  // Tính từ điều kiện hết sớm nhất
  const professionalEnd = new Date(now.getTime() - 5 * DAY);
  assert.equal(partnerStatus(application, professionalEnd, businessEnd, now).graceEndsAt?.getTime(), professionalEnd.getTime() + 14 * DAY);
  assert.equal(partnerStatus(application, later, new Date(now.getTime() - 15 * DAY), now).state, 'EXPIRED');
  // Chưa từng có gói Business: tính từ lúc duyệt (đã quá 14 ngày)
  assert.equal(partnerStatus(application, later, null, now).state, 'EXPIRED');
  const fresh = { ...application, approvedAt: new Date(now.getTime() - 2 * DAY) };
  assert.equal(partnerStatus(fresh, later, null, now).state, 'SUSPENDED');
});
