import assert from 'node:assert/strict';
import { test } from 'node:test';
import { useApi } from './support/context.js';

const { ctx, expect } = useApi('plans');

/**
 * Gói Business áp dụng mọi ngành (Basic 49, Growing 99, Pro 179 xu / tháng; gói năm bằng giá 10 tháng):
 * mua, nâng cấp được trừ phần chưa dùng, gia hạn nối tiếp, hạ gói lúc còn hạn bị chặn, người bán Professional giảm 3%.
 */
test('plans: buy, upgrade with credit for unused days, renew, no downgrade', async () => {
  const { api, tokens } = ctx;
  const { prisma } = await import('../../src/lib/prisma.js');
  const token = tokens.buyer;
  const wallet = async () => (await api.get('/credits/wallet', { token })).body.data.available;

  const packages = expect('packages', await api.get('/stores/packages')).body.data;
  assert.deepEqual(packages.map((item: { id: string; priceCredits: number; yearlyPriceCredits: number }) =>
    [item.id, item.priceCredits, item.yearlyPriceCredits]), [['basic', 49_000, 490_000], ['growing', 99_000, 990_000], ['pro', 179_000, 1_790_000]]);

  const quote = expect('quote new', await api.get('/stores/quote?packageId=basic', { token })).body.data;
  assert.deepEqual([quote.mode, quote.periodMonths, quote.amount, quote.available], ['NEW', 1, 49_000, 0]);
  const yearly = expect('quote new yearly', await api.get('/stores/quote?packageId=basic&periodMonths=12', { token })).body.data;
  assert.deepEqual([yearly.mode, yearly.periodMonths, yearly.amount], ['NEW', 12, 490_000]);
  assert.equal(expect('buy without points', await api.post('/stores/subscribe', { token, body: { packageId: 'basic' } })).body.code, 'NOT_ENOUGH_CREDITS');

  await prisma.creditTransaction.create({ data: { userId: 'user-buyer', type: 'TOPUP', bucket: 'PAID', amount: 500_000, note: 'test' } });
  const bought = expect('buy basic', await api.post('/stores/subscribe', { token, body: { packageId: 'basic' } })).body.data;
  assert.deepEqual([bought.mode, bought.amount], ['NEW', 49_000]);
  assert.equal(await wallet(), 451_000);
  const basic = expect('me basic', await api.get('/stores/me', { token })).body.data;
  assert.deepEqual([basic.package.tier, basic.periodMonths], ['BASIC', 1]);

  // Nâng cấp ngay: trừ giá trị còn lại của gói cũ (gần trọn 1 tháng Basic, làm tròn xuống: 48.999 xu nếu chạy dưới 50 giây)
  const upgrade = (await api.get('/stores/quote?packageId=pro', { token })).body.data;
  assert.equal(upgrade.mode, 'UPGRADE');
  assert.ok(upgrade.credit >= 48_900 && upgrade.credit < 49_000, String(upgrade.credit));
  assert.equal(upgrade.amount, 179_000 - upgrade.credit);
  const upgraded = (await api.post('/stores/subscribe', { token, body: { packageId: 'pro' } })).body.data;
  assert.equal(await wallet(), 451_000 - upgraded.amount);
  const me = expect('me pro', await api.get('/stores/me', { token })).body.data;
  assert.equal(me.package.tier, 'PRO');

  assert.equal(expect('downgrade blocked', await api.get('/stores/quote?packageId=basic', { token })).body.code, 'STORE_DOWNGRADE_NOT_ALLOWED');
  const renew = expect('quote renew', await api.get('/stores/quote?packageId=pro', { token })).body.data;
  assert.deepEqual([renew.mode, renew.amount], ['RENEW', 179_000]);
  assert.equal(new Date(renew.endsAt).getTime() - new Date(me.endsAt).getTime(), 30 * 86_400_000, 'gia hạn nối tiếp hạn hiện tại');
  expect('renew pro', await api.post('/stores/subscribe', { token, body: { packageId: 'pro' } }));
  assert.equal(await wallet(), 451_000 - upgraded.amount - 179_000);

  // Người bán Professional đang hiệu lực được giảm 7% giá gói Business: 1.790.000 x 93% = 1.664.700 xu
  await prisma.professionalSubscription.create({ data: { userId: 'user-buyer', paidUntil: new Date(Date.now() + 30 * 86_400_000) } });
  const discounted = expect('quote renew yearly with Professional', await api.get('/stores/quote?packageId=pro&periodMonths=12', { token })).body.data;
  assert.deepEqual([discounted.mode, discounted.discountPercent, discounted.amount], ['RENEW', 7, 1_664_700]);
  assert.equal(expect('renew yearly without points', await api.post('/stores/subscribe', { token, body: { packageId: 'pro', periodMonths: 12 } })).body.code,
    'NOT_ENOUGH_CREDITS');
  expect('quota as Business Pro', await api.get('/listings/posting-quota', { token }));
});
