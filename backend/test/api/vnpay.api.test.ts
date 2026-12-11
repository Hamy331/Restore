import assert from 'node:assert/strict';
import { createHmac } from 'node:crypto';
import { test } from 'node:test';
import { useApi } from './support/context.js';
import { signData } from '../../src/features/credits/credit.vnpay.js';

const { ctx } = useApi('vnpay');

// Mã thử, không phải mã thật của merchant nào
const SECRET = 'TESTSECRETTESTSECRETTESTSECRET12';
Object.assign(process.env, {
  VNPAY_TMN_CODE: 'TEST0001',
  VNPAY_HASH_SECRET: SECRET,
  VNPAY_PAY_URL: '',
  VNPAY_RETURN_URL: 'https://api.roundstore.test/api/v1/payments/vnpay/return',
  VNPAY_APP_RETURN_URL: '',
  VNPAY_WEB_RETURN_URL: '',
});

/** Tham số IPN / Return như VNPAY gửi, đã ký bằng [secret] */
function callback(fields: Record<string, string>, secret = SECRET) {
  const params: Record<string, string> = {
    vnp_TmnCode: 'TEST0001', vnp_BankCode: 'NCB', vnp_CardType: 'ATM', vnp_PayDate: '20261209214805',
    vnp_OrderInfo: 'Nap xu RoundStore', ...fields,
  };
  const hash = createHmac('sha512', secret).update(Buffer.from(signData(params), 'utf-8')).digest('hex');
  return new URLSearchParams({ ...params, vnp_SecureHashType: 'HmacSHA512', vnp_SecureHash: hash }).toString();
}

/** Nạp xu qua VNPAY: link thanh toán có ký, IPN mới cộng xu (một lần), sai chữ ký / số tiền bị từ chối */
test('vnpay: IPN credits the wallet once and rejects forged or wrong-amount calls', async () => {
  const { api, tokens } = ctx;
  const token = tokens.buyer;
  const wallet = async () => (await api.get('/credits/wallet', { token })).body.data.available;
  const before = await wallet();

  const created = await api.post('/credits/topups', { token, body: { packageId: 'p20', method: 'VNPAY' } });
  assert.equal(created.status, 201, JSON.stringify(created.body));
  const order = created.body.data;
  const url = new URL(order.payment.vnpay.paymentUrl);
  assert.equal(url.searchParams.get('vnp_TxnRef'), order.code);
  assert.equal(url.searchParams.get('vnp_Amount'), String(order.amountVnd * 100));
  assert.equal(order.paymentUrl, undefined, 'link chỉ nằm trong payment.vnpay');
  // Cách trả cũ không còn nhận
  assert.equal((await api.post('/credits/topups', { token, body: { packageId: 'p20', method: 'VIETQR' } })).status, 400);

  const paid = { vnp_TxnRef: order.code, vnp_Amount: String(order.amountVnd * 100), vnp_ResponseCode: '00',
    vnp_TransactionStatus: '00', vnp_TransactionNo: '14732658' };
  const ipn = async (query: string) => (await api.get(`/payments/vnpay/ipn?${query}`)).body;

  assert.deepEqual(await ipn(callback(paid, 'forged')), { RspCode: '97', Message: 'Invalid signature' });
  assert.deepEqual(await ipn(callback({ ...paid, vnp_Amount: '100' })), { RspCode: '04', Message: 'invalid amount' });
  assert.deepEqual(await ipn(callback({ ...paid, vnp_TxnRef: 'RSZZZZZZ' })), { RspCode: '01', Message: 'Order not found' });
  assert.equal(await wallet(), before);

  assert.deepEqual(await ipn(callback(paid)), { RspCode: '00', Message: 'Confirm Success' });
  assert.deepEqual(await ipn(callback(paid)), { RspCode: '02', Message: 'Order already confirmed' });
  assert.equal(await wallet(), before + order.credits);
  const done = (await api.get(`/credits/topups/${order.id}`, { token })).body.data;
  assert.deepEqual([done.status, done.providerTxnId, done.providerBankCode, done.providerCardType, done.payment.vnpay],
    ['PAID', 'VNPAY-14732658', 'NCB', 'ATM', null]);

  // Return URL: trang mở lại app ở màn kết quả, không cộng thêm xu
  const back = await api.get(`/payments/vnpay/return?${callback(paid)}`);
  assert.equal(back.status, 200);
  assert.match(String(back.body), new RegExp(`roundstore://topup/result\\?result=success&amp;orderId=${order.id}&amp;code=00`));
  assert.equal(await wallet(), before + order.credits);

  // Đơn không nói client là đơn mở từ trình duyệt: VNPAY về /return/web, chuyển thẳng tới trang nạp xu của bản web
  assert.equal(url.searchParams.get('vnp_ReturnUrl'), `${process.env.VNPAY_RETURN_URL}/web`);
  const web = await api.get(`/payments/vnpay/return/web?${callback(paid)}`, { redirect: 'manual' });
  assert.equal(web.status, 302);
  assert.equal(web.headers.get('location'), `https://roundstore.app/credits/topup?order=${order.id}`);
  const forged = await api.get(`/payments/vnpay/return/web?${callback(paid, 'forged')}`, { redirect: 'manual' });
  assert.equal(forged.headers.get('location'), 'https://roundstore.app/credits/topup');
  assert.equal(await wallet(), before + order.credits);
});

/** Khách huỷ trên trang VNPAY (mã 24): đơn FAILED kèm lý do, ví không đổi */
test('vnpay: a cancelled payment closes the order with the VNPAY reason', async () => {
  const { api, tokens } = ctx;
  const token = tokens.buyer;
  const order = (await api.post('/credits/topups', { token, body: { packageId: 'p20', method: 'VNPAY', client: 'app' } })).body.data;
  // Đơn mở từ app: VNPAY về đúng VNPAY_RETURN_URL (trang mở lại app)
  assert.equal(new URL(order.payment.vnpay.paymentUrl).searchParams.get('vnp_ReturnUrl'), process.env.VNPAY_RETURN_URL);
  const cancelled = { vnp_TxnRef: order.code, vnp_Amount: String(order.amountVnd * 100), vnp_ResponseCode: '24',
    vnp_TransactionStatus: '02', vnp_TransactionNo: '0' };
  assert.deepEqual((await api.get(`/payments/vnpay/ipn?${callback(cancelled)}`)).body, { RspCode: '00', Message: 'Confirm Success' });
  const closed = (await api.get(`/credits/topups/${order.id}`, { token })).body.data;
  assert.deepEqual([closed.status, closed.providerResponseCode], ['FAILED', '24']);
  // Gửi lại: đơn đã chốt
  assert.equal((await api.get(`/payments/vnpay/ipn?${callback(cancelled)}`)).body.RspCode, '02');
});
