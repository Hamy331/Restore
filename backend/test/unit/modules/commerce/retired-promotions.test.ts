import assert from 'node:assert/strict';
import http from 'node:http';
import test, { type TestContext } from 'node:test';
import express from 'express';
import { prisma } from '../../../../src/lib/prisma.js';
import promotionRouter from '../../../../src/modules/commerce/routes/promotion.route.js';
import commerceAdminRouter from '../../../../src/modules/commerce/routes/commerce-admin.route.js';
import { professionalConfigBody } from '../../../../src/modules/commerce/pricing-admin.validator.js';

// Delegate Prisma là Proxy; thay hàm trực tiếp và hoàn nguyên sau test.
function patch(t: TestContext, target: any, key: string, implementation: any) {
  const original = target[key];
  target[key] = implementation;
  t.after(() => { target[key] = original; });
}

test('legacy promotion purchases, approvals and order history return 404', async (t) => {
  const app = express();
  app.use((req, _res, next) => { (req as any).user = { userId: 'admin', role: 'ADMIN' }; next(); });
  app.use('/promotions', promotionRouter);
  app.use('/admin', commerceAdminRouter);
  app.use((_req, res) => { res.sendStatus(404); });
  patch(t, prisma.promotion, 'create', async () => { throw new Error('Retired approval was called'); });
  const server = http.createServer(app);
  await new Promise<void>(resolve => server.listen(0, '127.0.0.1', resolve));
  const url = `http://127.0.0.1:${(server.address() as { port: number }).port}`;
  try {
    for (const path of ['/promotions/orders', '/promotions/redeem', '/promotions/admin/orders/old/confirm', '/promotions/admin/orders/old/reject']) {
      assert.equal((await fetch(url + path, { method: 'POST' })).status, 404, path);
    }
    assert.equal((await fetch(url + '/promotions/admin/orders')).status, 404);
    assert.equal((await fetch(url + '/admin/promotion-orders?page=1')).status, 404);
  } finally {
    server.closeAllConnections();
    await new Promise<void>(resolve => server.close(() => resolve()));
  }
});

test('Professional poster limits accept zero, validate integers and preserve omitted settings for older admin clients', () => {
  const base = { monthlyPrice: '99000', minMonths: 3, trialDays: 30, businessDiscountPercent: 3 };
  assert.deepEqual(professionalConfigBody.parse(base), base);
  assert.deepEqual(professionalConfigBody.parse({ ...base, posterActiveLimit: 0, posterMonthlyLimit: 8 }),
    { ...base, posterActiveLimit: 0, posterMonthlyLimit: 8 });
  for (const value of [-1, 1.5, '2', null, 10001]) {
    assert.throws(() => professionalConfigBody.parse({ ...base, posterActiveLimit: value }));
    assert.throws(() => professionalConfigBody.parse({ ...base, posterMonthlyLimit: value }));
  }
});
