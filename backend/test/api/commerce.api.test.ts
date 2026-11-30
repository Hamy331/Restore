import assert from 'node:assert/strict';
import { test } from 'node:test';
import { useApi } from './support/context.js';

const { ctx, expect } = useApi('commerce');

test('stores: packages and orders', async () => {
  const { api, tokens } = ctx;
  expect('store me (personal)', await api.get('/stores/me', { token: tokens.seller }));
  expect('store me as admin', await api.get('/stores/me', { token: tokens.admin }));
  expect('order invalid', await api.post('/stores/orders', { token: tokens.seller, body: { packageId: 'personal', categoryId: 'furniture' } }));
  const order = expect('order basic', await api.post('/stores/orders', { token: tokens.seller, body: { packageId: 'basic', categoryId: 'furniture' } }));
  expect('order while pending', await api.post('/stores/orders', { token: tokens.seller, body: { packageId: 'pro', categoryId: 'furniture' } }));
  expect('admin orders as user', await api.get('/stores/admin/orders', { token: tokens.seller }));
  expect('admin orders', await api.get('/stores/admin/orders', { token: tokens.admin }));
  expect('confirm order', await api.post(`/stores/admin/orders/${order.body.data.id}/confirm`, { token: tokens.admin, body: {} }));
  expect('confirm again', await api.post(`/stores/admin/orders/${order.body.data.id}/confirm`, { token: tokens.admin, body: {} }));
  expect('store me (basic)', await api.get('/stores/me', { token: tokens.seller }));

  const rejected = await api.post('/stores/orders', { token: tokens.buyer, body: { packageId: 'pro', categoryId: 'phones' } });
  expect('reject order', await api.post(`/stores/admin/orders/${rejected.body.data.id}/reject`, { token: tokens.admin, body: { reason: 'Chưa nhận được thanh toán' } }));
});

test('promotions: retired purchases, readable history and packages', async () => {
  const { api, tokens } = ctx;
  for (const path of ['/promotions/redeem', '/promotions/orders', '/promotions/admin/orders/old/confirm', '/promotions/admin/orders/old/reject']) {
    assert.equal((await api.post(path, { token: tokens.seller, body: {} })).status, 404, path);
  }
  assert.equal((await api.get('/promotions/admin/orders', { token: tokens.admin })).status, 404);
  const history = await api.get('/admin/promotion-orders', { token: tokens.admin });
  assert.equal(history.status, 200);
  const mine = await api.get('/promotions/my', { token: tokens.seller });
  assert.equal(mine.status, 200);
  const historical = mine.body.data.find((row: { id: string }) => row.id === 'promotion-1');
  assert.ok(historical, 'lượt quảng bá đã có vẫn đọc được');

  const pkg = { name: 'Gói thử', kind: 'BUMP', durationDays: 2, priority: 0, price: '15000', active: true };
  expect('create package as user', await api.post('/promotions/packages', { token: tokens.seller, body: pkg }));
  expect('create package invalid', await api.post('/promotions/packages', { token: tokens.admin, body: { ...pkg, priority: 3 } }));
  const created = expect('create package', await api.post('/promotions/packages', { token: tokens.admin, body: pkg }));
  expect('update package', await api.put(`/promotions/packages/${created.body.data.id}`, { token: tokens.admin, body: { ...pkg, name: 'Gói thử đã sửa' } }));
  expect('update package in use', await api.put(`/promotions/packages/${historical.package.id}`, { token: tokens.admin, body: { ...pkg, name: 'Đẩy tin 1 ngày', durationDays: 5, price: '10000' } }));
});
