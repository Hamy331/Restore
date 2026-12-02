import assert from 'node:assert/strict';
import test from 'node:test';
import { AppError } from '../../../../src/common/errors/app-error.js';
import { parse } from '../../../../src/common/validation/schemas.js';
import { gatewaySkipped, sandboxEnabled, summarizeWallet, topupCode, transferContent, vietQrAccount, vietQrImageUrl } from '../../../../src/modules/credits/credit.type.js';
import { historyQuery, topupBody } from '../../../../src/modules/credits/credit.validator.js';
import { createHmac } from 'node:crypto';
import { extractTopupCode, isExpectedAccount, parseWebhook, sepayWebhookKey, verifyApiKey, verifySignature } from '../../../../src/modules/credits/credit.sepay.js';
import { paymentEnvironmentProblems } from '../../../../src/modules/credits/credit.config.js';
import { apiRowToTransfer, formatVnDateTime, parseVnDateTime, sepayApiConfig } from '../../../../src/modules/credits/credit.sepay-api.js';
import { isSameTransfer } from '../../../../src/modules/credits/credit.sepay.js';
import { appTransId, buildCreateOrder, hmac, verifyCallback, ZALOPAY_SANDBOX_ENDPOINT, zaloPayConfig, zaloPayEndpoint, appToApp,
  canCloseExpired, classifyQuery, QUERY_INTERVAL_MS, queryDue, UNSETTLED_GRACE_MS, verifyRedirect } from '../../../../src/modules/credits/credit.zalopay.js';

const code = (fn: () => unknown) => {
  try { fn(); } catch (error) { return (error as AppError).code + ':' + (error as AppError).field; }
  return 'ok';
};

test('wallet sums paid and bonus credits, never negative', () => {
  const expiry = new Date('2027-01-31T00:00:00Z');
  assert.deepEqual(summarizeWallet([{ bucket: 'PAID', amount: 95 }, { bucket: 'BONUS', amount: 30 }], expiry),
    { available: 125, paid: 95, bonus: 30, held: 0, nextBonusExpiry: expiry });
  assert.deepEqual(summarizeWallet([{ bucket: 'PAID', amount: -3 }], expiry),
    { available: 0, paid: 0, bonus: 0, held: 0, nextBonusExpiry: null });
});

test('topup code is RS + 6 unambiguous characters', () => {
  const value = topupCode();
  assert.match(value, /^RS[A-HJ-NP-Z2-9]{6}$/);
  assert.equal(topupCode(() => 0), 'RSAAAAAA');
});

test('VietQR needs all three env values and encodes amount and content', () => {
  assert.equal(vietQrAccount({ VIETQR_BANK_BIN: '970436' }), null);
  const account = vietQrAccount({ VIETQR_BANK_BIN: '970436', VIETQR_ACCOUNT_NO: '0123', VIETQR_ACCOUNT_NAME: 'RESTORE' })!;
  const url = vietQrImageUrl(account, 100000, 'RS8F2K1X');
  assert.equal(url, 'https://vietqr.app/img?acc=0123&bank=970436&amount=100000&des=RS8F2K1X&template=compact');
});

test('VietinBank transfers carry SEVQR before the order code, other banks only the code', () => {
  assert.equal(transferContent({ bankBin: '970415' }, 'RS8F2K3X'), 'SEVQR RS8F2K3X');
  assert.equal(transferContent({ bankBin: '970436' }, 'RS8F2K3X'), 'RS8F2K3X');
  // Ngân hàng có thể bỏ dấu cách: mã đơn vẫn tách được
  assert.equal(extractTopupCode({ code: null, content: 'SEVQR RS8F2K3X' }), 'RS8F2K3X');
  assert.equal(extractTopupCode({ code: null, content: 'SEVQRRS8F2K3X' }), 'RS8F2K3X');
});

test('sandbox needs PAYMENT_MODE=sandbox spelled out and is never on in production', () => {
  assert.equal(sandboxEnabled({}), false);
  assert.equal(sandboxEnabled({ PAYMENT_MODE: 'sandbox' }), true);
  assert.equal(sandboxEnabled({ NODE_ENV: 'production', PAYMENT_MODE: 'sandbox' }), false);
  assert.equal(sandboxEnabled({ PAYMENT_MODE: 'live' }), false);
});

test('production refuses sandbox payment settings', () => {
  const ok = {
    PAYMENT_MODE: 'live', PUBLIC_API_URL: 'https://api.restore.vn',
    VIETQR_BANK_BIN: '970415', VIETQR_ACCOUNT_NO: '123', VIETQR_ACCOUNT_NAME: 'RESTORE', SEPAY_WEBHOOK_SECRET: 'x'.repeat(64),
    SEPAY_API_TOKEN: 'token',
  };
  assert.deepEqual(paymentEnvironmentProblems(ok), []);
  assert.equal(paymentEnvironmentProblems({ ...ok, PAYMENT_MODE: '' }).length, 1);
  assert.equal(paymentEnvironmentProblems({ ...ok, SEPAY_WEBHOOK_SECRET: '' }).length, 1);
  assert.equal(paymentEnvironmentProblems({ ...ok, SEPAY_API_TOKEN: '' }).length, 1);
  const sandboxZalo = { ...ok, ZALOPAY_APP_ID: '2554', ZALOPAY_KEY1: 'a', ZALOPAY_KEY2: 'b' };
  assert.equal(paymentEnvironmentProblems(sandboxZalo).length, 2);
  assert.deepEqual(paymentEnvironmentProblems({ ...sandboxZalo, ZALOPAY_APP_ID: '9999', ZALOPAY_ENDPOINT: 'https://openapi.zalopay.vn/v2' }), []);
});

test('live mode turns ZaloPay off instead of using the sandbox gateway or public sandbox keys', () => {
  const keys = { ZALOPAY_KEY1: 'a', ZALOPAY_KEY2: 'b', PAYMENT_MODE: 'live' };
  assert.equal(zaloPayConfig({ ...keys, ZALOPAY_APP_ID: '9999' }), null);
  assert.equal(zaloPayConfig({ ...keys, ZALOPAY_APP_ID: '2554', ZALOPAY_ENDPOINT: 'https://openapi.zalopay.vn/v2' }), null);
  assert.ok(zaloPayConfig({ ...keys, ZALOPAY_APP_ID: '9999', ZALOPAY_ENDPOINT: 'https://openapi.zalopay.vn/v2' }));
});

test('SePay API rows become the same transfer shape as webhooks', () => {
  const row = { id: 'u-1', transaction_date: '2026-11-27 23:24:58', account_number: '0123', transfer_type: 'in',
    amount_in: 20000, transaction_content: 'SEVQR RS8F2K3X', reference_number: 'SB7C', code: 'RS8F2K3X' };
  assert.deepEqual(apiRowToTransfer(row), {
    id: 'api:u-1', transferType: 'in', amount: 20000, code: 'RS8F2K3X', content: 'SEVQR RS8F2K3X',
    accountNumber: '0123', referenceCode: 'SB7C', transactionDate: '2026-11-27 23:24:58',
  });
  assert.equal(apiRowToTransfer({ ...row, amount_in: 0 }), null);
  assert.equal(sepayApiConfig({}), null);
  assert.equal(sepayApiConfig({ SEPAY_API_TOKEN: 't' })?.base, 'https://userapi-sandbox.sepay.vn/v2');
  assert.equal(sepayApiConfig({ SEPAY_API_TOKEN: 't', PAYMENT_MODE: 'live' })?.base, 'https://userapi.sepay.vn/v2');
});

test('SePay dates are Vietnam time both ways', () => {
  assert.equal(parseVnDateTime('2026-11-27 23:24:58')?.toISOString(), '2026-11-27T16:24:58.000Z');
  assert.equal(formatVnDateTime(new Date('2026-11-27T16:24:58Z')), '2026-11-27 23:24:58');
  assert.equal(parseVnDateTime('not a date'), null);
});

test('webhook and API records of one transfer are recognised as the same transfer', () => {
  const saved = { amountVnd: 20000, transactionDate: '2026-11-27 23:24:58', referenceCode: 'SB7C', accountNumber: '0123' };
  const transfer = { amount: 20000, transactionDate: '2026-11-27 23:24:58', referenceCode: 'SB7C', accountNumber: '0123' };
  assert.equal(isSameTransfer(saved, transfer), true);
  assert.equal(isSameTransfer(saved, { ...transfer, referenceCode: null }), true);
  assert.equal(isSameTransfer(saved, { ...transfer, referenceCode: 'OTHER' }), false);
  assert.equal(isSameTransfer(saved, { ...transfer, amount: 20001 }), false);
  assert.equal(isSameTransfer(saved, { ...transfer, transactionDate: '2026-11-27 23:30:00' }), false);
  assert.equal(isSameTransfer({ ...saved, transactionDate: null }, transfer), false);
});

test('SePay transfer must land on the configured receiving account', () => {
  assert.equal(isExpectedAccount('0123456789', '0123456789'), true);
  assert.equal(isExpectedAccount('9999', '0123456789'), false);
  assert.equal(isExpectedAccount(null, '0123456789'), true);
  assert.equal(isExpectedAccount('9999', null), true);
});

test('topup body checks package and method', () => {
  assert.equal(code(() => parse(topupBody, { packageId: 'p100', method: 'ZALOPAY' })), 'ok');
  assert.equal(code(() => parse(topupBody, { packageId: 'p100', method: 'VNPAY' })), 'INVALID_TOPUP:method');
  assert.equal(code(() => parse(topupBody, { packageId: 'p100', method: 'CASH' })), 'INVALID_TOPUP:method');
  assert.equal(code(() => parse(topupBody, { method: 'VIETQR' })), 'INVALID_TOPUP:packageId');
});

test('history query defaults and rejects bad filters', () => {
  assert.deepEqual(parse(historyQuery, {}), { page: 1, limit: 20, type: undefined });
  assert.deepEqual(parse(historyQuery, { page: '2', limit: '10', type: 'refund' }), { page: 2, limit: 10, type: 'refund' });
  assert.equal(code(() => parse(historyQuery, { type: 'hack' })), 'INVALID_QUERY:type');
  assert.equal(code(() => parse(historyQuery, { limit: '500' })), 'INVALID_QUERY:limit');
});

const zalo = { appId: '2554', key1: 'k1', key2: 'k2', endpoint: ZALOPAY_SANDBOX_ENDPOINT, redirectUrl: 'http://localhost:3000/r', methods: ['domestic_card'] };

test('ZaloPay config needs app id and both keys, defaults to sandbox', () => {
  assert.equal(zaloPayConfig({ ZALOPAY_APP_ID: '2554', ZALOPAY_KEY1: 'a' }), null);
  const config = zaloPayConfig({ ZALOPAY_APP_ID: '2554', ZALOPAY_KEY1: 'a', ZALOPAY_KEY2: 'b', PUBLIC_API_URL: 'https://x.ngrok.app/' })!;
  assert.equal(config.endpoint, 'https://sb-openapi.zalopay.vn/v2');
  assert.equal(config.callbackUrl, 'https://x.ngrok.app/api/v1/payments/zalopay/callback');
  assert.deepEqual(config.methods, ['domestic_card']);
  assert.deepEqual(zaloPayConfig({ ZALOPAY_APP_ID: '1', ZALOPAY_KEY1: 'a', ZALOPAY_KEY2: 'b', ZALOPAY_METHODS: 'all' })!.methods, []);
  assert.equal(zaloPayConfig({ ZALOPAY_APP_ID: '1', ZALOPAY_KEY1: 'a', ZALOPAY_KEY2: 'b' })!.redirectUrl, 'http://localhost:3000/api/v1/payments/zalopay/return');
});

test('ZaloPay app_trans_id uses the Vietnam date', () => {
  assert.equal(appTransId('RSAAAAAA', new Date('2026-11-09T18:30:00Z')), '261110_RSAAAAAA');
});

test('ZaloPay create order is signed with key1 over the documented fields', () => {
  const now = new Date('2026-11-09T03:00:00Z');
  const params = buildCreateOrder(zalo, { code: 'RSAAAAAA', userId: 'u1', amountVnd: 100000, expireSeconds: 900, now });
  assert.equal(params.embed_data, '{"redirecturl":"http://localhost:3000/r","preferred_payment_method":["domestic_card"]}');
  const input = ['2554', '261109_RSAAAAAA', 'u1', '100000', String(now.getTime()), params.embed_data, '[]'].join('|');
  assert.equal(params.mac, hmac('k1', input));
  assert.equal(params.callback_url, undefined);
});

test('ZaloPay callback is accepted only with a valid key2 signature', () => {
  const data = JSON.stringify({ app_trans_id: '261109_RSAAAAAA', zp_trans_id: 240000123, amount: 100000 });
  assert.deepEqual(verifyCallback(zalo, data, hmac('k2', data)), { app_trans_id: '261109_RSAAAAAA', zp_trans_id: 240000123, amount: 100000 });
  assert.equal(verifyCallback(zalo, data, hmac('k1', data)), null);
  assert.equal(verifyCallback(zalo, data, 'abc'), null);
});

test('debug gateway skip only works while sandbox is on', () => {
  assert.equal(gatewaySkipped({ PAYMENT_SKIP_GATEWAY: 'true', PAYMENT_MODE: 'sandbox' }), true);
  assert.equal(gatewaySkipped({ PAYMENT_SKIP_GATEWAY: 'true', PAYMENT_MODE: 'live' }), false);
  assert.equal(gatewaySkipped({}), false);
});

test('ZaloPay stays on the sandbox endpoint unless PAYMENT_MODE is live', () => {
  const real = 'https://openapi.zalopay.vn/v2';
  assert.equal(zaloPayEndpoint({}), ZALOPAY_SANDBOX_ENDPOINT);
  assert.equal(zaloPayEndpoint({ ZALOPAY_ENDPOINT: real }), ZALOPAY_SANDBOX_ENDPOINT);
  assert.equal(zaloPayEndpoint({ ZALOPAY_ENDPOINT: real, PAYMENT_MODE: 'sandbox' }), ZALOPAY_SANDBOX_ENDPOINT);
  assert.equal(zaloPayEndpoint({ ZALOPAY_ENDPOINT: `${real}/`, PAYMENT_MODE: 'live' }), real);
});

test('ZaloPay redirect falls back to localhost when PUBLIC_API_URL is empty', () => {
  const config = zaloPayConfig({ ZALOPAY_APP_ID: '2554', ZALOPAY_KEY1: 'k1', ZALOPAY_KEY2: 'k2', PUBLIC_API_URL: '', ZALOPAY_REDIRECT_URL: '' });
  assert.equal(config?.redirectUrl, 'http://localhost:3000/api/v1/payments/zalopay/return');
  assert.equal(config?.callbackUrl, undefined);
});

test('app-to-app info is read from the ZaloPay order_url', () => {
  const order = Buffer.from(JSON.stringify({ zptranstoken: 'ACabc', appid: 2554 })).toString('base64');
  assert.deepEqual(appToApp(`https://qcgateway.zalopay.vn/openinapp?order=${order}`, {}), { appId: 2554, zpTransToken: 'ACabc', sandbox: true });
  assert.equal(appToApp(`https://qcgateway.zalopay.vn/openinapp?order=${order}`, { PAYMENT_MODE: 'live', ZALOPAY_ENDPOINT: 'https://openapi.zalopay.vn/v2' })?.sandbox, false);
  assert.equal(appToApp(null), null);
  assert.equal(appToApp('https://example.com/?order=notbase64json'), null);
});

test('ZaloPay query result: only -54 means the order can no longer be paid', () => {
  assert.deepEqual(classifyQuery({ return_code: 1, zp_trans_id: 240101000123, amount: 50000 }), { status: 'paid', zpTransId: '240101000123', amount: 50000 });
  assert.equal(classifyQuery({ return_code: 1 }).status, 'unknown');
  assert.equal(classifyQuery({ return_code: 3, is_processing: true }).status, 'processing');
  assert.equal(classifyQuery({ return_code: 3, is_processing: false }).status, 'unpaid');
  assert.equal(classifyQuery({ return_code: 2, sub_return_code: -54 }).status, 'expired');
  assert.equal(classifyQuery({ return_code: 2, sub_return_code: -54, is_processing: true }).status, 'processing');
  // Ví không đủ tiền: khách vẫn nạp thêm rồi trả lại được
  assert.equal(classifyQuery({ return_code: 2, sub_return_code: -63 }).status, 'unpaid');
  // Lỗi của lần hỏi (cổng lỗi, bảo trì, gọi quá nhiều, sai chữ ký...) không nói gì về đơn
  for (const sub of [-92, -101, -401, -402, -429, -500, -999]) {
    assert.equal(classifyQuery({ return_code: 2, sub_return_code: sub }).status, 'unknown', `sub ${sub}`);
  }
  assert.equal(classifyQuery({ return_code: 0 }).status, 'unknown');
});

test('expired ZaloPay order is closed only once the gateway rules out a payment', () => {
  const expiresAt = new Date('2026-12-01T08:00:00Z');
  const soon = new Date(expiresAt.getTime() + 60_000);
  const late = new Date(expiresAt.getTime() + UNSETTLED_GRACE_MS);
  for (const status of ['none', 'unpaid', 'expired'] as const) assert.equal(canCloseExpired(status, expiresAt, soon), true, status);
  assert.equal(canCloseExpired('paid', expiresAt, late), false);
  for (const status of ['processing', 'unknown'] as const) {
    assert.equal(canCloseExpired(status, expiresAt, soon), false, status);
    assert.equal(canCloseExpired(status, expiresAt, late), true, status);
  }
});

test('SePay webhook needs the exact Apikey header', () => {
  assert.equal(sepayWebhookKey({}), null);
  assert.equal(sepayWebhookKey({ SEPAY_WEBHOOK_API_KEY: ' k1 ' }), 'k1');
  assert.equal(verifyApiKey('Apikey secret123', 'secret123'), true);
  assert.equal(verifyApiKey('apikey  secret123 ', 'secret123'), true);
  assert.equal(verifyApiKey('Apikey secret124', 'secret123'), false);
  assert.equal(verifyApiKey('Bearer secret123', 'secret123'), false);
  assert.equal(verifyApiKey(undefined, 'secret123'), false);
});

test('SePay payload is parsed and the topup code found in code or content', () => {
  const sample = { id: 92704, gateway: 'MBBank', code: 'RS8F2K3X', content: 'RS8F2K3X chuyen tien', transferType: 'in', transferAmount: 50000 };
  assert.deepEqual(parseWebhook({ ...sample, accountNumber: '0123', referenceCode: '', transactionDate: '2026-11-27 22:00:00' }), {
    id: '92704', transferType: 'in', amount: 50000, code: 'RS8F2K3X', content: 'RS8F2K3X chuyen tien',
    accountNumber: '0123', referenceCode: null, transactionDate: '2026-11-27 22:00:00',
  });
  assert.equal(parseWebhook({ id: 1, transferAmount: 'abc' }), null);
  assert.equal(parseWebhook(null), null);
  assert.equal(extractTopupCode({ code: null, content: 'MBVCB.123.rs8f2k3x.CT tu 0123' }), 'RS8F2K3X');
  assert.equal(extractTopupCode({ code: 'RS8F2K3X', content: '' }), 'RS8F2K3X');
  assert.equal(extractTopupCode({ code: null, content: 'chuyen tien an trua' }), null);
});

test('SePay HMAC signature is checked over timestamp and raw body', () => {
  const rawBody = Buffer.from('{"id":1,"content":"RSABCDEF tien Viet có dấu"}');
  const timestamp = '1795110000';
  const sign = (secret: string) => 'sha256=' + createHmac('sha256', secret).update(`${timestamp}.${rawBody.toString()}`).digest('hex');
  const base = { timestamp, rawBody, secret: 's3cret', nowSeconds: 1795110100 };
  assert.equal(verifySignature({ ...base, signature: sign('s3cret') }), true);
  assert.equal(verifySignature({ ...base, signature: sign('other') }), false);
  assert.equal(verifySignature({ ...base, signature: sign('s3cret'), nowSeconds: 1795110000 + 301 }), false);
  assert.equal(verifySignature({ ...base, signature: undefined }), false);
  assert.equal(verifySignature({ ...base, signature: sign('s3cret'), rawBody: undefined }), false);
});

test('ZaloPay is queried about once a minute, and once more after the order expires', () => {
  const expiresAt = new Date('2026-12-01T08:15:00Z');
  const before = new Date('2026-12-01T08:10:00Z');
  assert.equal(queryDue(undefined, expiresAt, before), true);
  assert.equal(queryDue(before.getTime() - 30_000, expiresAt, before), false);
  assert.equal(queryDue(before.getTime() - QUERY_INTERVAL_MS, expiresAt, before), true);
  // Đã hết hạn: lần hỏi trước giờ hết hạn không đủ để đóng đơn
  const after = new Date(expiresAt.getTime() + 5_000);
  assert.equal(queryDue(expiresAt.getTime() - 10_000, expiresAt, after), true);
  assert.equal(queryDue(expiresAt.getTime() + 1_000, expiresAt, after), false);
});

test('ZaloPay redirect is trusted only with a valid key2 checksum', () => {
  const query = { appid: zalo.appId, apptransid: '261109_RSAAAAAA', pmcid: '38', bankcode: '', amount: '100000', discountamount: '0', status: '1' };
  const sign = (key: string) => hmac(key, [query.appid, query.apptransid, query.pmcid, query.bankcode, query.amount, query.discountamount, query.status].join('|'));
  assert.deepEqual(verifyRedirect(zalo, { ...query, checksum: sign('k2') }), { appTransId: '261109_RSAAAAAA', status: 1, amount: 100000 });
  assert.equal(verifyRedirect(zalo, { ...query, checksum: sign('k1') }), null);
  assert.equal(verifyRedirect(zalo, { ...query, status: '-49', checksum: sign('k2') }), null);
  assert.equal(verifyRedirect(zalo, { ...query, appid: '1', checksum: sign('k2') }), null);
  assert.equal(verifyRedirect(zalo, query), null);
});
