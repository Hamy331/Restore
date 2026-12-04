import assert from 'node:assert/strict';
import { test } from 'node:test';
import { assertCorsOrigins, corsOrigins, emailSender, ensureVerifiedEmailSender } from '../../../src/config/env.js';

test('CORS_ORIGINS is split on commas and blanks are dropped', t => {
  t.after(() => { delete process.env.CORS_ORIGINS; });
  process.env.CORS_ORIGINS = ' https://example.com, ,https://admin.example.com ';
  assert.deepEqual(corsOrigins(), ['https://example.com', 'https://admin.example.com']);
  delete process.env.CORS_ORIGINS;
  assert.deepEqual(corsOrigins(), []);
});

test('production CORS origins must be present, https and bare origins', () => {
  assert.doesNotThrow(() => assertCorsOrigins(['https://example.com', 'https://admin.example.com:8443']));
  assert.throws(() => assertCorsOrigins([]), /CORS_ORIGINS is required/);
  for (const bad of ['http://example.com', 'https://example.com/', 'https://example.com/app', '*', 'example.com']) {
    assert.throws(() => assertCorsOrigins([bad]), (error: Error) => error.message.endsWith(`: ${bad}`));
  }
});

/** Đặt tạm biến môi trường trong một test, xong trả lại giá trị cũ */
function withEnv(t: { after: (fn: () => void) => void }, values: Record<string, string | undefined>) {
  const saved = Object.fromEntries(Object.keys(values).map((key) => [key, process.env[key]]));
  t.after(() => {
    for (const [key, value] of Object.entries(saved)) {
      if (value === undefined) delete process.env[key];
      else process.env[key] = value;
    }
  });
  for (const [key, value] of Object.entries(values)) {
    if (value === undefined) delete process.env[key];
    else process.env[key] = value;
  }
}

test('EMAIL_FROM works as a bare address or with a sender name', t => {
  withEnv(t, { EMAIL_FROM: 'no-reply@roundstore.app' });
  assert.deepEqual(emailSender(), { address: 'no-reply@roundstore.app', from: 'RoundStore <no-reply@roundstore.app>' });

  process.env.EMAIL_FROM = 'RoundStore <no-reply@roundstore.app>';
  assert.deepEqual(emailSender(), { address: 'no-reply@roundstore.app', from: 'RoundStore <no-reply@roundstore.app>' });

  process.env.EMAIL_FROM = '"Round Store" < no-reply@roundstore.app >';
  assert.equal(emailSender().from, 'Round Store <no-reply@roundstore.app>');
});

test('a malformed EMAIL_FROM is rejected instead of reaching the email provider', t => {
  withEnv(t, { EMAIL_FROM: 'RoundStore <RoundStore <no-reply@roundstore.app>>' });
  assert.throws(emailSender, /EMAIL_FROM must be/);
  process.env.EMAIL_FROM = 'roundstore.app';
  assert.throws(emailSender, /EMAIL_FROM must be/);
});

test('the Resend test sender only mails the test recipient, also when it has a name', t => {
  withEnv(t, { EMAIL_FROM: 'RoundStore <onboarding@resend.dev>', RESEND_TEST_RECIPIENT: 'owner@example.com' });
  assert.equal(ensureVerifiedEmailSender('Owner@example.com'), 'RoundStore <onboarding@resend.dev>');
  assert.throws(() => ensureVerifiedEmailSender('buyer@example.com'), { code: 'EMAIL_PROVIDER_RESTRICTED' });
});
