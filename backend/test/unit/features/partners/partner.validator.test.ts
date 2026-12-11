import assert from 'node:assert/strict';
import { test } from 'node:test';
import { PARTNER_TERMS_VERSION, partnerApplicationBody, partnerPolicyBody } from '../../../../src/features/partners/partner.validator.js';

const body = {
  businessName: 'Hộ kinh doanh Minh Anh', taxCode: '0312345678', documentUrls: ['/api/v1/media/verifications/u_1.jpg'],
  warrantyMonths: 3, returnDays: 7, termsVersion: PARTNER_TERMS_VERSION,
};

test('partner applications accept a 10-digit tax code, with or without a branch suffix', () => {
  assert.equal(partnerApplicationBody.parse(body).taxCode, '0312345678');
  assert.equal(partnerApplicationBody.parse({ ...body, taxCode: '0312345678-001' }).taxCode, '0312345678-001');
  for (const taxCode of ['031234567', '03123456789', '0312345678-1', 'abcdefghij']) {
    assert.equal(partnerApplicationBody.safeParse({ ...body, taxCode }).success, false, taxCode);
  }
});

test('partner applications need 1-3 licence photos and the current commitment', () => {
  assert.equal(partnerApplicationBody.safeParse({ ...body, documentUrls: [] }).success, false);
  assert.equal(partnerApplicationBody.safeParse({ ...body, documentUrls: Array(4).fill(body.documentUrls[0]) }).success, false);
  assert.equal(partnerApplicationBody.safeParse({ ...body, termsVersion: '2026-11-partner' }).success, false);
  assert.equal(partnerApplicationBody.safeParse({ ...body, extra: true }).success, false);
});

test('policy: warranty 3-36 months, returns 7, 15 or 30 days', () => {
  assert.deepEqual(partnerPolicyBody.parse({ warrantyMonths: '12', returnDays: '30' }), { warrantyMonths: 12, returnDays: 30 });
  for (const warrantyMonths of [0, 2, 37, 3.5, 'x']) {
    assert.equal(partnerPolicyBody.safeParse({ warrantyMonths, returnDays: 7 }).success, false, String(warrantyMonths));
  }
  for (const returnDays of [0, 3, 14, 60]) {
    assert.equal(partnerPolicyBody.safeParse({ warrantyMonths: 3, returnDays }).success, false, String(returnDays));
  }
});
