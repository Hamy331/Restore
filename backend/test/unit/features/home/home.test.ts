import assert from 'node:assert/strict';
import test from 'node:test';
import { AppError } from '../../../../src/common/errors/app-error.js';
import { parse } from '../../../../src/common/validation/schemas.js';
import { bannerBody } from '../../../../src/features/home/home.validator.js';

test('banner body validates fields and rejects unknown keys', () => {
  const create = (body: unknown) => parse(bannerBody(false), body);
  const update = (body: unknown) => parse(bannerBody(true), body);
  assert.deepEqual(create({ title: ' Sale ', route: '/trusted-shops', sortOrder: 2 }).data,
    { title: 'Sale', route: '/trusted-shops', sortOrder: 2 });
  assert.throws(() => create({}), AppError);
  assert.throws(() => create({ title: 'x', route: 'https://evil.example' }), AppError);
  assert.throws(() => create({ title: 'x', imageUrl: 'javascript:alert(1)' }), AppError);
  assert.throws(() => create({ title: 'x', startsAt: '2026-12-01', endsAt: '2026-11-01' }), AppError);
  assert.throws(() => create({ title: 'x', extra: 1 }), AppError);
  assert.throws(() => update({}), AppError);
  assert.deepEqual(update({ imageUrl: null }).data, { imageUrl: null });
});
