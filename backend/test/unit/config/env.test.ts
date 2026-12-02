import assert from 'node:assert/strict';
import { test } from 'node:test';
import { assertCorsOrigins, corsOrigins } from '../../../src/config/env.js';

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
