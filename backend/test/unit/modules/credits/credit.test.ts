import assert from 'node:assert/strict';
import test from 'node:test';
import { AppError } from '../../../../src/common/errors/app-error.js';
import { parse } from '../../../../src/common/validation/schemas.js';
import { sandboxEnabled, summarizeWallet, topupCode } from '../../../../src/modules/credits/credit.type.js';
import { historyQuery, topupBody } from '../../../../src/modules/credits/credit.validator.js';
import { createHmac } from 'node:crypto';
import { paymentEnvironmentProblems } from '../../../../src/modules/credits/credit.config.js';
import {
  appReturnUrl, buildPaymentUrl, clientIp, parseResult, paymentClient, returnUrlFor, signData, verifySecureHash, vnpayConfig, vnpayDate,
  vnpParams, webReturnUrl,
} from '../../../../src/modules/credits/credit.vnpay.js';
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

test('sandbox needs PAYMENT_MODE=sandbox spelled out and is never on in production', () => {
  assert.equal(sandboxEnabled({}), false);
  assert.equal(sandboxEnabled({ PAYMENT_MODE: 'sandbox' }), true);
  assert.equal(sandboxEnabled({ NODE_ENV: 'production', PAYMENT_MODE: 'sandbox' }), false);
  assert.equal(sandboxEnabled({ PAYMENT_MODE: 'live' }), false);
});

test('production refuses sandbox payment settings and missing VNPAY config', () => {
  const ok = {
    PAYMENT_MODE: 'live', VNPAY_TMN_CODE: 'DEMO1234', VNPAY_HASH_SECRET: 'x'.repeat(32),
    VNPAY_RETURN_URL: 'https://api.roundstore.app/api/v1/payments/vnpay/return',
  };
  assert.deepEqual(paymentEnvironmentProblems(ok), []);
  assert.equal(paymentEnvironmentProblems({ ...ok, PAYMENT_MODE: '' }).length, 1);
  assert.equal(paymentEnvironmentProblems({ ...ok, VNPAY_HASH_SECRET: '' }).length, 1);
  assert.equal(paymentEnvironmentProblems({ ...ok, VNPAY_RETURN_URL: 'http://localhost:3000/x' }).length, 1);
});

test('topup body checks package and method', () => {
  assert.equal(code(() => parse(topupBody, { packageId: 'p100', method: 'VNPAY' })), 'ok');
  assert.equal(parse(topupBody, { packageId: 'p100', method: 'VNPAY', client: 'app' }).client, 'app');
  assert.equal(parse(topupBody, { packageId: 'p100', method: 'VNPAY' }).client, 'web');
  // VietQR (SePay) đã gỡ: đơn mới không nhận nữa
  assert.equal(code(() => parse(topupBody, { packageId: 'p100', method: 'VIETQR' })), 'INVALID_TOPUP:method');
  assert.equal(code(() => parse(topupBody, { packageId: 'p100', method: 'CASH' })), 'INVALID_TOPUP:method');
  assert.equal(code(() => parse(topupBody, { method: 'VNPAY' })), 'INVALID_TOPUP:packageId');
});

test('history query defaults and rejects bad filters', () => {
  assert.deepEqual(parse(historyQuery, {}), { page: 1, limit: 20, type: undefined });
  assert.deepEqual(parse(historyQuery, { page: '2', limit: '10', type: 'refund' }), { page: 2, limit: 10, type: 'refund' });
  assert.equal(code(() => parse(historyQuery, { type: 'hack' })), 'INVALID_QUERY:type');
  assert.equal(code(() => parse(historyQuery, { limit: '500' })), 'INVALID_QUERY:limit');
});

const config = {
  tmnCode: 'DEMO1234', hashSecret: 'SECRETSECRETSECRETSECRETSECRET12', payUrl: 'https://sandbox.vnpayment.vn/paymentv2/vpcpay.html',
  returnUrl: 'https://api.roundstore.app/api/v1/payments/vnpay/return',
};
const sign = (data: string) => createHmac('sha512', config.hashSecret).update(Buffer.from(data, 'utf-8')).digest('hex');

test('VNPAY config needs code, secret and return URL; pay URL defaults to sandbox', () => {
  assert.equal(vnpayConfig({ VNPAY_TMN_CODE: 'A' }), null);
  const parsed = vnpayConfig({ VNPAY_TMN_CODE: ' A ', VNPAY_HASH_SECRET: 'B', VNPAY_RETURN_URL: 'https://x/return' })!;
  assert.deepEqual(parsed, { tmnCode: 'A', hashSecret: 'B', payUrl: 'https://sandbox.vnpayment.vn/paymentv2/vpcpay.html', returnUrl: 'https://x/return' });
  assert.equal(appReturnUrl({}), 'roundstore://topup/result');
});

test('VNPAY return URL: the app gets the deep-link page, browsers come back to the web app', () => {
  assert.equal(paymentClient('app'), 'app');
  assert.equal(paymentClient('web'), 'web');
  assert.equal(paymentClient(undefined), 'web');
  assert.equal(paymentClient('APP'), 'web');
  assert.equal(returnUrlFor(config, 'app'), config.returnUrl);
  assert.equal(returnUrlFor(config, 'web'), `${config.returnUrl}/web`);
  assert.equal(returnUrlFor({ ...config, returnUrl: 'https://x/return/' }, 'web'), 'https://x/return/web');
  assert.equal(webReturnUrl({}), 'https://roundstore.app/credits/topup');
  assert.equal(webReturnUrl({ VNPAY_WEB_RETURN_URL: ' https://staging.roundstore.app/credits/topup ' }), 'https://staging.roundstore.app/credits/topup');
});

test('VNPAY dates are yyyyMMddHHmmss in Vietnam time', () => {
  assert.equal(vnpayDate(new Date('2026-12-09T14:48:05Z')), '20261209214805');
});

test('VNPAY sign data sorts keys, drops empty values and encodes spaces as +', () => {
  assert.equal(signData({ vnp_b: 'Nap xu RS1', vnp_a: 'https://x/y?z=1', vnp_c: '' }), 'vnp_a=https%3A%2F%2Fx%2Fy%3Fz%3D1&vnp_b=Nap+xu+RS1');
});

test('VNPAY payment URL carries amount x100, order code and a valid HMAC-SHA512', () => {
  const url = new URL(buildPaymentUrl(config, {
    txnRef: 'RS7K2Q9M', amountVnd: 50000, orderInfo: 'Nap xu RoundStore RS7K2Q9M', ipAddr: '1.2.3.4',
    createdAt: new Date('2026-12-09T14:48:05Z'), expiresAt: new Date('2026-12-09T15:03:05Z'),
  }));
  assert.equal(url.origin + url.pathname, config.payUrl);
  const params = Object.fromEntries(url.searchParams);
  assert.equal(params.vnp_Amount, '5000000');
  assert.equal(params.vnp_TxnRef, 'RS7K2Q9M');
  assert.equal(params.vnp_ExpireDate, '20261209220305');
  assert.equal(params.vnp_Version, '2.1.0');
  assert.equal(verifySecureHash(params, config.hashSecret), true);
});

test('VNPAY callback signature is verified and tampering is caught', () => {
  const params: Record<string, string> = {
    vnp_Amount: '5000000', vnp_BankCode: 'NCB', vnp_CardType: 'ATM', vnp_OrderInfo: 'Nap xu RoundStore RS7K2Q9M',
    vnp_ResponseCode: '00', vnp_TmnCode: 'DEMO1234', vnp_TransactionNo: '14732658', vnp_TransactionStatus: '00', vnp_TxnRef: 'RS7K2Q9M',
  };
  const signed = { ...params, vnp_SecureHashType: 'HmacSHA512', vnp_SecureHash: sign(signData(params)).toUpperCase() };
  assert.equal(verifySecureHash(signed, config.hashSecret), true);
  assert.equal(verifySecureHash({ ...signed, vnp_Amount: '100' }, config.hashSecret), false);
  assert.equal(verifySecureHash({ ...signed, vnp_SecureHash: '' }, config.hashSecret), false);
  assert.equal(verifySecureHash(signed, 'other-secret'), false);
  // Chỉ lấy tham số vnp_* dạng chuỗi
  assert.deepEqual(vnpParams({ vnp_TxnRef: 'RS1', other: 'x', vnp_List: ['a'] }), { vnp_TxnRef: 'RS1' });
});

test('VNPAY result: success needs response code and transaction status 00', () => {
  const base = { vnp_TxnRef: 'RS7K2Q9M', vnp_Amount: '5000000', vnp_ResponseCode: '00', vnp_TransactionStatus: '00',
    vnp_TransactionNo: '14732658', vnp_BankCode: 'NCB', vnp_CardType: 'ATM' };
  assert.deepEqual(parseResult(base), { txnRef: 'RS7K2Q9M', amountVnd: 50000, success: true, responseCode: '00',
    transactionNo: '14732658', bankCode: 'NCB', cardType: 'ATM' });
  const cancelled = parseResult({ ...base, vnp_ResponseCode: '24', vnp_TransactionStatus: '02', vnp_TransactionNo: '0' })!;
  assert.deepEqual([cancelled.success, cancelled.responseCode, cancelled.transactionNo], [false, '24', null]);
  assert.equal(parseResult({ ...base, vnp_TransactionStatus: '01' })!.success, false);
  assert.equal(parseResult({ ...base, vnp_Amount: '12345' }), null);
  assert.equal(parseResult({ ...base, vnp_TxnRef: '' }), null);
});

test('VNPAY gets an IPv4 client address', () => {
  assert.equal(clientIp('::ffff:10.0.0.5'), '10.0.0.5');
  assert.equal(clientIp('::1'), '127.0.0.1');
  assert.equal(clientIp(undefined), '127.0.0.1');
});
