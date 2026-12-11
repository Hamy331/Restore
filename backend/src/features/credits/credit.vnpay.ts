import { createHmac, timingSafeEqual } from 'node:crypto';

/**
 * VNPAY (cổng thanh toán, bản 2.1.0): app mở trang thanh toán của VNPAY, VNPAY gọi IPN về server để báo kết quả
 * rồi đưa người dùng về Return URL. Tài liệu: https://sandbox.vnpaytest.vn/apis/docs/gioi-thieu/
 * Hash secret chỉ ở server (VNPAY_HASH_SECRET): không đưa vào app, không ghi log.
 */
export const VNPAY_SANDBOX_PAY_URL = 'https://sandbox.vnpayment.vn/paymentv2/vpcpay.html';

export type VnpayConfig = { tmnCode: string; hashSecret: string; payUrl: string; returnUrl: string };

/** Thiếu mã website hoặc secret thì null (không tạo được link thanh toán) */
export function vnpayConfig(env: NodeJS.ProcessEnv = process.env): VnpayConfig | null {
  const tmnCode = env.VNPAY_TMN_CODE?.trim();
  const hashSecret = env.VNPAY_HASH_SECRET?.trim();
  const returnUrl = env.VNPAY_RETURN_URL?.trim();
  if (!tmnCode || !hashSecret || !returnUrl) return null;
  return { tmnCode, hashSecret, payUrl: env.VNPAY_PAY_URL?.trim() || VNPAY_SANDBOX_PAY_URL, returnUrl };
}

/** Sau khi trả tiền, trang Return URL mở lại app ở địa chỉ này (deep link), kèm orderId và result */
export const appReturnUrl = (env: NodeJS.ProcessEnv = process.env) => env.VNPAY_APP_RETURN_URL?.trim() || 'roundstore://topup/result';

/** Trang nạp xu của bản web: người trả từ trình duyệt (web, desktop) quay về đây, ?order=<id> */
export const webReturnUrl = (env: NodeJS.ProcessEnv = process.env) => env.VNPAY_WEB_RETURN_URL?.trim() || 'https://roundstore.app/credits/topup';

/**
 * Nơi mở trang VNPAY: app điện thoại (Android, iOS) quay về bằng deep link; còn lại (web, desktop) là trình duyệt,
 * không mở được roundstore:// nên quay về trang web. Không gửi hoặc giá trị lạ thì coi là trình duyệt.
 */
export type PaymentClient = 'app' | 'web';
export const paymentClient = (value: unknown): PaymentClient => (value === 'app' ? 'app' : 'web');

/** Return URL gửi VNPAY: trình duyệt về <VNPAY_RETURN_URL>/web, app về đúng VNPAY_RETURN_URL */
export const returnUrlFor = (config: VnpayConfig, client: PaymentClient) =>
  client === 'web' ? `${config.returnUrl.replace(/\/+$/, '')}/web` : config.returnUrl;

/** Ngày giờ VNPAY: yyyyMMddHHmmss theo giờ Việt Nam (GMT+7) */
export function vnpayDate(date: Date) {
  return new Date(date.getTime() + 7 * 60 * 60 * 1000).toISOString().slice(0, 19).replace(/[-T:]/g, '');
}

/**
 * Chuỗi ký của VNPAY: các tham số (bỏ giá trị rỗng) xếp theo tên, giá trị encodeURIComponent với dấu cách thành "+",
 * nối bằng "&" (đúng như code mẫu Node.js của VNPAY).
 */
export function signData(params: Record<string, string>) {
  return Object.keys(params)
    .filter((key) => params[key] !== '' && params[key] != null)
    .sort()
    .map((key) => `${encodeURIComponent(key)}=${encodeURIComponent(params[key]).replace(/%20/g, '+')}`)
    .join('&');
}

const hmac512 = (secret: string, data: string) => createHmac('sha512', secret).update(Buffer.from(data, 'utf-8')).digest('hex');

/** Địa chỉ IP người mua; VNPAY không nhận dạng IPv6-mapped nên bỏ tiền tố ::ffff: */
export function clientIp(ip: string | undefined) {
  const value = (ip ?? '').replace(/^::ffff:/, '').trim();
  return value && value !== '::1' ? value : '127.0.0.1';
}

export type PaymentRequest = {
  txnRef: string; amountVnd: number; orderInfo: string; ipAddr: string; createdAt: Date; expiresAt: Date; client?: PaymentClient;
};

/** Link trang thanh toán VNPAY cho một đơn: vnp_Amount = số tiền × 100, vnp_TxnRef = mã đơn */
export function buildPaymentUrl(config: VnpayConfig, request: PaymentRequest) {
  const params: Record<string, string> = {
    vnp_Version: '2.1.0',
    vnp_Command: 'pay',
    vnp_TmnCode: config.tmnCode,
    vnp_Locale: 'vn',
    vnp_CurrCode: 'VND',
    vnp_TxnRef: request.txnRef,
    vnp_OrderInfo: request.orderInfo,
    vnp_OrderType: 'other',
    vnp_Amount: String(request.amountVnd * 100),
    vnp_ReturnUrl: returnUrlFor(config, request.client ?? 'app'),
    vnp_IpAddr: request.ipAddr,
    vnp_CreateDate: vnpayDate(request.createdAt),
    vnp_ExpireDate: vnpayDate(request.expiresAt),
  };
  const data = signData(params);
  return `${config.payUrl}?${data}&vnp_SecureHash=${hmac512(config.hashSecret, data)}`;
}

/** Lấy các tham số vnp_* (chuỗi) từ query mà VNPAY gửi về IPN / Return URL */
export function vnpParams(query: unknown): Record<string, string> {
  const out: Record<string, string> = {};
  if (!query || typeof query !== 'object') return out;
  for (const [key, value] of Object.entries(query as Record<string, unknown>)) {
    if (key.startsWith('vnp_') && typeof value === 'string') out[key] = value;
  }
  return out;
}

/** Kiểm chữ ký vnp_SecureHash trên các tham số còn lại (bỏ vnp_SecureHash, vnp_SecureHashType); so sánh hằng thời gian */
export function verifySecureHash(params: Record<string, string>, hashSecret: string) {
  const { vnp_SecureHash: received, vnp_SecureHashType: _type, ...rest } = params;
  if (!received) return false;
  const expected = Buffer.from(hmac512(hashSecret, signData(rest)));
  const actual = Buffer.from(received.toLowerCase());
  return expected.length === actual.length && timingSafeEqual(expected, actual);
}

export type VnpayResult = {
  txnRef: string; amountVnd: number; success: boolean; responseCode: string; transactionNo: string | null;
  bankCode: string | null; cardType: string | null;
};

/** Kết quả thanh toán trong IPN / Return URL; thiếu mã đơn hoặc số tiền sai kiểu thì null */
export function parseResult(params: Record<string, string>): VnpayResult | null {
  const amount = Number(params.vnp_Amount);
  if (!params.vnp_TxnRef || !Number.isInteger(amount) || amount <= 0 || amount % 100 !== 0) return null;
  const responseCode = params.vnp_ResponseCode ?? '';
  const status = params.vnp_TransactionStatus ?? responseCode;
  const transactionNo = params.vnp_TransactionNo && params.vnp_TransactionNo !== '0' ? params.vnp_TransactionNo : null;
  return {
    txnRef: params.vnp_TxnRef,
    amountVnd: amount / 100,
    // Thành công khi cả mã phản hồi lẫn trạng thái giao dịch đều là 00
    success: responseCode === '00' && status === '00',
    responseCode,
    transactionNo,
    bankCode: params.vnp_BankCode || null,
    cardType: params.vnp_CardType || null,
  };
}

/** Câu trả lời cho IPN theo bảng mã của VNPAY */
export const IPN = {
  ok: { RspCode: '00', Message: 'Confirm Success' },
  notFound: { RspCode: '01', Message: 'Order not found' },
  alreadyConfirmed: { RspCode: '02', Message: 'Order already confirmed' },
  invalidAmount: { RspCode: '04', Message: 'invalid amount' },
  invalidSignature: { RspCode: '97', Message: 'Invalid signature' },
  unknown: { RspCode: '99', Message: 'Unknown error' },
} as const;
export type IpnResponse = (typeof IPN)[keyof typeof IPN];
