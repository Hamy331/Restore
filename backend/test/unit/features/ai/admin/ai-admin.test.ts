import assert from 'node:assert/strict';
import { test } from 'node:test';
import { AppError } from '../../../../../src/common/errors/app-error.js';
import {
  describeConfigChange, isOverride, percent, rangeStart, toVnd,
} from '../../../../../src/features/ai/admin/ai-admin.service.js';
import { aiConfigBody, aiOverridesQuery, aiSummaryQuery } from '../../../../../src/features/ai/admin/ai-admin.validator.js';
import { AI_DEFAULTS } from '../../../../../src/features/ai/usage/ai-config.service.js';

const config = {
  composeEnabled: true, assistantEnabled: false, reviewEnabled: true, usdToVnd: 26000,
  prices: { 'gemini-2.5-flash': { input: 0.3, output: 2.5 } },
};

const rejects = (run: () => unknown, code: string) =>
  assert.throws(run, (error: unknown) => error instanceof AppError && error.code === code);

test('summary range defaults to 7 days and only accepts 1d, 7d, 30d', () => {
  assert.deepEqual(aiSummaryQuery.parse({}), { range: '7d' });
  assert.deepEqual(aiSummaryQuery.parse({ range: '30d' }), { range: '30d' });
  rejects(() => aiSummaryQuery.parse({ range: '90d' }), 'INVALID_QUERY');
  rejects(() => aiSummaryQuery.parse({ range: ['1d'] }), 'INVALID_QUERY');
  assert.deepEqual(aiOverridesQuery.parse({ range: '1d', page: '3' }), { range: '1d', page: 3 });
  rejects(() => aiOverridesQuery.parse({ page: '0' }), 'INVALID_QUERY');
});

test('rangeStart counts back whole days from now', () => {
  const now = new Date('2026-12-03T10:00:00Z');
  assert.equal(rangeStart('1d', now).toISOString(), '2026-12-02T10:00:00.000Z');
  assert.equal(rangeStart('30d', now).toISOString(), '2026-11-03T10:00:00.000Z');
});

test('cost and rates are rounded for the admin page', () => {
  assert.equal(toVnd(0.0123456, 25000), 309);
  assert.equal(percent(1, 3), 33.3);
  assert.equal(percent(0, 0), null);
});

test('an override is the admin going against the AI verdict', () => {
  // AI thấy bình thường mà admin từ chối / gỡ
  for (const action of ['REJECT', 'REJECT_EDIT', 'REMOVE']) assert.equal(isOverride(action, 'OK'), true, action);
  // AI nghi hàng cấm mà admin vẫn duyệt
  for (const action of ['APPROVE', 'APPROVE_EDIT']) assert.equal(isOverride(action, 'SUSPECT'), true, action);
  // Đồng ý với AI, yêu cầu sửa, hoặc AI không kết luận
  assert.equal(isOverride('APPROVE', 'OK'), false);
  assert.equal(isOverride('REJECT', 'SUSPECT'), false);
  assert.equal(isOverride('REQUEST_CHANGES', 'OK'), false);
  assert.equal(isOverride('REJECT', 'UNKNOWN'), false);
  assert.equal(isOverride('REJECT', null), false);
});

test('config body accepts the switches, exchange rate and per-model prices', () => {
  assert.deepEqual(aiConfigBody.parse({ ...config, prices: { 'gemini-2.5-flash': { input: 0.300004, output: 2.5 } } }), config);
  assert.deepEqual(aiConfigBody.parse({ ...config, prices: {} }).prices, {});
});

test('config body rejects unknown fields, bad switches, rates and prices', () => {
  rejects(() => aiConfigBody.parse({ ...config, extra: 1 }), 'INVALID_ADMIN_INPUT');
  rejects(() => aiConfigBody.parse({ ...config, composeEnabled: 'false' }), 'INVALID_ADMIN_INPUT');
  rejects(() => aiConfigBody.parse({ ...config, usdToVnd: 25.5 }), 'INVALID_ADMIN_INPUT');
  rejects(() => aiConfigBody.parse({ ...config, usdToVnd: 0 }), 'INVALID_ADMIN_INPUT');
  rejects(() => aiConfigBody.parse({ ...config, prices: [] }), 'INVALID_ADMIN_INPUT');
  rejects(() => aiConfigBody.parse({ ...config, prices: { 'gemini flash': { input: 1, output: 1 } } }), 'INVALID_ADMIN_INPUT');
  rejects(() => aiConfigBody.parse({ ...config, prices: { m: { input: -1, output: 1 } } }), 'INVALID_ADMIN_INPUT');
  rejects(() => aiConfigBody.parse({ ...config, prices: { m: { input: 1 } } }), 'INVALID_ADMIN_INPUT');
  rejects(() => aiConfigBody.parse({ ...config, prices: { m: { input: 1, output: 1, cached: 1 } } }), 'INVALID_ADMIN_INPUT');
  const many = Object.fromEntries(Array.from({ length: 31 }, (_, i) => [`m${i}`, { input: 1, output: 1 }]));
  rejects(() => aiConfigBody.parse({ ...config, prices: many }), 'INVALID_ADMIN_INPUT');
});

test('config changes are described for the audit log', () => {
  assert.equal(describeConfigChange(AI_DEFAULTS, config), 'Tắt trợ lý AI, đổi tỉ giá, đổi bảng giá');
  assert.equal(describeConfigChange(config, { ...config, composeEnabled: false, reviewEnabled: false }),
    'Tắt AI soạn tin, Tắt AI duyệt tin');
  assert.equal(describeConfigChange(config, config), 'Lưu cấu hình AI');
});
