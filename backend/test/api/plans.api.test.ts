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

/**
 * Kỳ sau: mua gói mặc định bật tự gia hạn; hẹn hạ gói / tắt tự gia hạn có hiệu lực ngày hết hạn. Job tự gia hạn trừ xu
 * cho gói đã hẹn, kỳ mới nối tiếp ngày hết hạn cũ; thiếu xu thì tắt tự gia hạn và tài khoản về Miễn phí.
 */
test('plans: auto-renew, scheduled downgrade and the renewal job', async () => {
  const { api, tokens } = ctx;
  const { prisma } = await import('../../src/lib/prisma.js');
  const { renewStorePlans } = await import('../../src/modules/commerce/index.js');
  const token = tokens.seller;
  const wallet = async () => (await api.get('/credits/wallet', { token })).body.data.available;

  assert.equal(expect('renewal without plan', await api.put('/stores/me/renewal', { token, body: { autoRenew: true } })).body.code,
    'STORE_PLAN_NOT_ACTIVE');
  await prisma.creditTransaction.create({ data: { userId: 'user-seller', type: 'TOPUP', bucket: 'PAID', amount: 300_000, note: 'test' } });
  expect('buy pro auto-renew', await api.post('/stores/subscribe', { token, body: { packageId: 'pro' } }));
  const me = (await api.get('/stores/me', { token })).body.data;
  assert.deepEqual([me.renewal.autoRenew, me.renewal.packageId, me.renewal.changed, me.renewal.priceCredits], [true, 'pro', false, 179_000]);
  assert.equal(me.renewal.renewsAt, me.endsAt);

  // Hạ gói: hẹn Basic từ ngày hết hạn; nâng gói thì phải mua ngay
  // Đổi kỳ sau sang năm cho gói đang dùng
  const yearly = expect('schedule pro yearly', await api.put('/stores/me/renewal', { token, body: { autoRenew: true, periodMonths: 12 } })).body.data;
  assert.deepEqual([yearly.packageId, yearly.periodMonths, yearly.changed], ['pro', 12, true]);
  const basic = expect('schedule basic', await api.put('/stores/me/renewal', { token, body: { autoRenew: true, packageId: 'basic' } })).body.data;
  assert.deepEqual([basic.packageId, basic.tier, basic.changed, basic.priceCredits], ['basic', 'BASIC', true, 49_000]);
  assert.equal((await api.get('/stores/me', { token })).body.data.package.tier, 'PRO', 'gói hiện tại giữ tới hết hạn');

  // Hết hạn: job trừ 49.000 xu, chuyển sang Basic nối tiếp ngày hết hạn cũ, chạy lại không trừ thêm
  const endsAt = new Date(Date.now() - 60_000);
  await prisma.storeSubscription.update({ where: { userId: 'user-seller' }, data: { endsAt } });
  const before = await wallet();
  assert.equal(await renewStorePlans(), 1);
  assert.equal(await renewStorePlans(), 0);
  assert.equal(await wallet(), before - 49_000);
  const renewed = (await api.get('/stores/me', { token })).body.data;
  assert.deepEqual([renewed.package.tier, renewed.renewal.changed, renewed.renewal.autoRenew], ['BASIC', false, true]);
  assert.equal(new Date(renewed.endsAt).getTime(), endsAt.getTime() + 30 * 86_400_000);

  // Thiếu xu: tắt tự gia hạn, về Miễn phí, báo một lần
  await prisma.creditTransaction.create({ data: { userId: 'user-seller', type: 'ADJUST', bucket: 'PAID', amount: -(await wallet()), note: 'test' } });
  await prisma.storeSubscription.update({ where: { userId: 'user-seller' }, data: { endsAt: new Date(Date.now() - 60_000) } });
  assert.equal(await renewStorePlans(), 0);
  const lapsed = (await api.get('/stores/me', { token })).body.data;
  assert.deepEqual([lapsed.package.tier, lapsed.renewal], ['PERSONAL', null]);
  const failed = await prisma.notification.findMany({ where: { userId: 'user-seller', type: 'STORE_PLAN_RENEW_FAILED' } });
  assert.equal(failed.length, 1);
  assert.equal((await prisma.storeSubscription.findUniqueOrThrow({ where: { userId: 'user-seller' } })).autoRenew, false);

  // Tắt tự gia hạn khi đang có gói
  await prisma.creditTransaction.create({ data: { userId: 'user-seller', type: 'TOPUP', bucket: 'PAID', amount: 49_000, note: 'test' } });
  expect('buy basic again', await api.post('/stores/subscribe', { token, body: { packageId: 'basic', autoRenew: false } }));
  assert.equal((await api.get('/stores/me', { token })).body.data.renewal.autoRenew, false);
  const on = expect('turn auto-renew on', await api.put('/stores/me/renewal', { token, body: { autoRenew: true } })).body.data;
  assert.equal(on.autoRenew, true);
  assert.equal(expect('invalid renewal body', await api.put('/stores/me/renewal', { token, body: { autoRenew: 'yes' } })).body.code,
    'INVALID_AUTO_RENEW');
});

/** Trả gói qua VNPAY: đơn đúng số xu cần trả; trả xong xu được cộng rồi dùng ngay để gia hạn gói, ví không đổi */
test('plans: pay a plan by VNPAY renews it once the payment is confirmed', async () => {
  const { api, tokens } = ctx;
  const token = tokens.buyer;
  const wallet = async () => (await api.get('/credits/wallet', { token })).body.data.available;
  const before = await wallet();
  const current = (await api.get('/stores/me', { token })).body.data;
  assert.equal(current.package.tier, 'PRO');

  const quote = (await api.get('/stores/quote?packageId=pro', { token })).body.data;
  assert.equal(quote.mode, 'RENEW');
  const created = await api.post('/stores/subscribe/vnpay', { token, body: { packageId: 'pro', autoRenew: false } });
  assert.equal(created.status, 200, JSON.stringify(created.body));
  const order = created.body.data;
  assert.deepEqual([order.status, order.amountVnd, order.credits, order.planPackageId, order.planPeriodMonths, order.planAutoRenew],
    ['PENDING', quote.amount, quote.amount, 'pro', 1, false]);
  // Chưa trả thì gói chưa được gia hạn
  assert.equal((await api.get('/stores/me', { token })).body.data.endsAt, current.endsAt);

  const paid = await api.post(`/credits/topups/${order.id}/sandbox`, { token, body: { result: 'success' } });
  assert.equal(paid.body.data.status, 'PAID');
  const me = (await api.get('/stores/me', { token })).body.data;
  assert.deepEqual([me.package.tier, me.endsAt, me.renewal.autoRenew], ['PRO', quote.endsAt, false]);
  assert.equal(await wallet(), before);

  const invalid = await api.post('/stores/subscribe/vnpay', { token, body: { packageId: 'pro', periodMonths: 5 } });
  assert.equal(invalid.status, 400);
});
