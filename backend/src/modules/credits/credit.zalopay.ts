import { createHmac, timingSafeEqual } from 'node:crypto';

/**
 * Cổng ZaloPay (API v2). Chỉ dùng môi trường sandbox khi PAYMENT_MODE khác "live".
 * Khoá lấy từ biến môi trường; thiếu khoá thì không có cách trả ZaloPay.
 * Tài liệu: https://docs.zalopay.vn/docs/specs/order-create
 */

export const ZALOPAY_SANDBOX_ENDPOINT = 'https://sb-openapi.zalopay.vn/v2';

/** App sandbox mà ZaloPay công bố key trong repo mẫu: ai cũng ký được callback, không bao giờ dùng với tiền thật */
export const ZALOPAY_SANDBOX_APP_IDS = new Set(['553', '2553', '2554']);

const isLive = (env: NodeJS.ProcessEnv) => env.PAYMENT_MODE?.trim() === 'live';

export type ZaloPayConfig = {
  appId: string; key1: string; key2: string; endpoint: string;
  callbackUrl?: string; redirectUrl: string; methods: string[];
};

/** Đọc cấu hình; thiếu app id hoặc khoá thì trả null */
export function zaloPayConfig(env: NodeJS.ProcessEnv = process.env): ZaloPayConfig | null {
  const appId = env.ZALOPAY_APP_ID?.trim();
  const key1 = env.ZALOPAY_KEY1?.trim();
  const key2 = env.ZALOPAY_KEY2?.trim();
  if (!appId || !key1 || !key2) return null;
  const endpoint = zaloPayEndpoint(env);
  // Chế độ live mà vẫn là cổng sandbox hoặc app sandbox công khai: tắt ZaloPay thay vì nhận tiền giả / callback giả
  if (isLive(env) && (endpoint === ZALOPAY_SANDBOX_ENDPOINT || ZALOPAY_SANDBOX_APP_IDS.has(appId))) return null;
  // Chuỗi rỗng ("" trong .env) coi như chưa đặt
  const apiBase = env.PUBLIC_API_URL?.trim().replace(/\/+$/, '') || undefined;
  return {
    appId,
    key1,
    key2,
    endpoint,
    // ZaloPay chỉ gọi được callback tới địa chỉ public (VD ngrok). Chạy localhost thì app tự hỏi trạng thái.
    callbackUrl: apiBase ? `${apiBase}/api/v1/payments/zalopay/callback` : undefined,
    // Trang ZaloPay chuyển khách về sau khi trả; mặc định là trang báo kết quả của backend
    redirectUrl: env.ZALOPAY_REDIRECT_URL?.trim()
      || `${apiBase ?? `http://localhost:${env.PORT?.trim() || '3000'}`}/api/v1/payments/zalopay/return`,
    // Cách trả hiện trên trang cổng (preferred_payment_method). Mặc định thẻ ATM nội địa để thử trên web.
    // Giá trị: domestic_card, international_card, account, zalopay_wallet, vietqr; "all" = để ZaloPay tự chọn.
    methods: zaloPayMethods(env.ZALOPAY_METHODS),
  };
}

/**
 * Chưa bật PAYMENT_MODE=live thì luôn dùng cổng sandbox, kể cả khi ZALOPAY_ENDPOINT trỏ đi nơi khác,
 * để không có tiền thật đi qua khi đang thử.
 */
export function zaloPayEndpoint(env: NodeJS.ProcessEnv = process.env) {
  const configured = env.ZALOPAY_ENDPOINT?.trim().replace(/\/+$/, '');
  if (!configured) return ZALOPAY_SANDBOX_ENDPOINT;
  if (!isLive(env) && configured !== ZALOPAY_SANDBOX_ENDPOINT) {
    console.warn('[credits] ZALOPAY_ENDPOINT bị bỏ qua vì PAYMENT_MODE khác "live", dùng cổng sandbox');
    return ZALOPAY_SANDBOX_ENDPOINT;
  }
  return configured;
}

function zaloPayMethods(raw: string | undefined) {
  const value = raw?.trim();
  if (value === 'all') return [];
  return value ? value.split(',').map((m) => m.trim()).filter(Boolean) : ['domestic_card'];
}

export type AppToApp = { appId: number; zpTransToken: string; sandbox: boolean };

/**
 * Thông tin để app mở thẳng app ZaloPay (app-to-app), lấy từ order_url mà ZaloPay trả về:
 * tham số order là base64 của { zptranstoken, appid }. sandbox = đơn tạo trên cổng sandbox,
 * app phải mở app ZaloPay sandbox. Đọc không được thì null (app dùng trang web).
 */
export function appToApp(payUrl: string | null | undefined, env: NodeJS.ProcessEnv = process.env): AppToApp | null {
  if (!payUrl) return null;
  try {
    const order = new URL(payUrl).searchParams.get('order');
    if (!order) return null;
    const parsed = JSON.parse(Buffer.from(order, 'base64').toString('utf8')) as { zptranstoken?: unknown; appid?: unknown };
    const appId = Number(parsed.appid);
    if (typeof parsed.zptranstoken !== 'string' || !parsed.zptranstoken || !Number.isInteger(appId)) return null;
    return { appId, zpTransToken: parsed.zptranstoken, sandbox: zaloPayEndpoint(env) === ZALOPAY_SANDBOX_ENDPOINT };
  } catch {
    return null;
  }
}

export const hmac =(key: string, data: string) => createHmac('sha256', key).update(data).digest('hex');

/** app_trans_id = yymmdd (giờ Việt Nam) + "_" + mã đơn, VD 261109_RS8F2K1X */
export function appTransId(code: string, now: Date = new Date()) {
  const vn = new Date(now.getTime() + 7 * 60 * 60 * 1000);
  const pad = (n: number) => String(n).padStart(2, '0');
  return `${pad(vn.getUTCFullYear() % 100)}${pad(vn.getUTCMonth() + 1)}${pad(vn.getUTCDate())}_${code}`;
}

export type CreateOrderInput = { code: string; userId: string; amountVnd: number; expireSeconds: number; now?: Date };

/** Tham số tạo đơn kèm mac = HMAC(key1, app_id|app_trans_id|app_user|amount|app_time|embed_data|item) */
export function buildCreateOrder(config: ZaloPayConfig, { code, userId, amountVnd, expireSeconds, now = new Date() }: CreateOrderInput) {
  const params: Record<string, string> = {
    app_id: config.appId,
    app_user: userId.slice(0, 50),
    app_trans_id: appTransId(code, now),
    app_time: String(now.getTime()),
    expire_duration_seconds: String(expireSeconds),
    amount: String(amountVnd),
    description: `RoundStore - Nạp xu đơn #${code}`,
    item: '[]',
    embed_data: JSON.stringify({ redirecturl: config.redirectUrl, preferred_payment_method: config.methods }),
    bank_code: '',
  };
  if (config.callbackUrl) params.callback_url = config.callbackUrl;
  params.mac = hmac(config.key1, [params.app_id, params.app_trans_id, params.app_user, params.amount, params.app_time, params.embed_data, params.item].join('|'));
  return params;
}

async function post<T>(config: ZaloPayConfig, path: string, params: Record<string, string>): Promise<T> {
  const response = await fetch(`${config.endpoint}${path}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams(params),
    signal: AbortSignal.timeout(15000),
  });
  if (!response.ok) throw new Error(`ZaloPay ${path} HTTP ${response.status}`);
  return response.json() as Promise<T>;
}

type CreateResponse = { return_code: number; return_message?: string; sub_return_message?: string; order_url?: string };

/** Tạo đơn trên ZaloPay, trả về app_trans_id và URL trang thanh toán */
export async function createOrder(config: ZaloPayConfig, input: CreateOrderInput) {
  const params = buildCreateOrder(config, input);
  const result = await post<CreateResponse>(config, '/create', params);
  if (result.return_code !== 1 || !result.order_url) {
    throw new Error(`ZaloPay create: ${result.return_code} ${result.sub_return_message ?? result.return_message ?? ''}`);
  }
  return { appTransId: params.app_trans_id, orderUrl: result.order_url };
}

/**
 * Kết quả hỏi đơn:
 *  - paid: đã trả.
 *  - expired: ZaloPay báo đơn hết hạn (sub_return_code -54), không trả được nữa.
 *  - processing: ZaloPay đang xử lý giao dịch, chưa biết kết quả.
 *  - unpaid: chưa trả. Lần trả có thể đã lỗi (VD ví không đủ tiền) nhưng khách vẫn trả lại được tới khi hết hạn.
 *  - unknown: lần hỏi bị lỗi (sai chữ ký, quá giới hạn gọi, cổng lỗi / bảo trì...), không nói gì về đơn.
 */
export type QueryResult =
  | { status: 'paid'; zpTransId: string; amount: number }
  | { status: 'expired' }
  | { status: 'processing' }
  | { status: 'unpaid' }
  | { status: 'unknown'; reason: string };

export type QueryResponse = {
  return_code: number; sub_return_code?: number; is_processing?: boolean; amount?: number; zp_trans_id?: number | string;
};

/** sub_return_code báo đơn đã hết hạn trên ZaloPay */
const SUB_ORDER_EXPIRED = -54;

/**
 * sub_return_code của lỗi ở chính lần hỏi, không phải trạng thái đơn
 * (bảng mã: https://docs.zalopay.vn/docs/developer-tools/knowledge-base/status-codes/):
 * -92 app_trans_id sai, -101 không tìm thấy đơn, -401 dữ liệu sai, -402 sai app / chữ ký,
 * -429 gọi quá nhiều, -500 lỗi hệ thống, -999 bảo trì.
 */
const SUB_REQUEST_ERRORS = new Set([-92, -101, -401, -402, -429, -500, -999]);

/**
 * Đọc kết quả hỏi đơn. return_code 1 = thành công, 2 = thất bại (xem sub_return_code), 3 = đang xử lý.
 * return_code 2 không có nghĩa là đơn hỏng: chỉ -54 (hết hạn) là chắc chắn không trả được nữa.
 */
export function classifyQuery(result: QueryResponse): QueryResult {
  if (result.return_code === 1) {
    if (result.zp_trans_id != null && typeof result.amount === 'number') {
      return { status: 'paid', zpTransId: String(result.zp_trans_id), amount: result.amount };
    }
    return { status: 'unknown', reason: 'success without zp_trans_id / amount' };
  }
  if (result.is_processing) return { status: 'processing' };
  if (result.return_code === 3) return { status: 'unpaid' };
  if (result.return_code === 2) {
    if (result.sub_return_code === SUB_ORDER_EXPIRED) return { status: 'expired' };
    if (result.sub_return_code != null && SUB_REQUEST_ERRORS.has(result.sub_return_code)) {
      return { status: 'unknown', reason: `sub_return_code ${result.sub_return_code}` };
    }
    return { status: 'unpaid' };
  }
  return { status: 'unknown', reason: `return_code ${result.return_code}` };
}

/** Hỏi trạng thái đơn. Lỗi mạng / HTTP thì ném lỗi (người gọi coi như unknown) */
export async function queryOrder(config: ZaloPayConfig, transId: string): Promise<QueryResult> {
  const result = await post<QueryResponse>(config, '/query', {
    app_id: config.appId,
    app_trans_id: transId,
    mac: hmac(config.key1, `${config.appId}|${transId}|${config.key1}`),
  });
  return classifyQuery(result);
}

/**
 * Chưa có kết quả chắc chắn (đang xử lý, hoặc hỏi lỗi) thì giữ đơn chờ để hỏi tiếp. Quá chừng này
 * sau giờ hết hạn mà vẫn chưa rõ thì đóng: callback tới muộn vẫn cộng xu (markPaid nhận cả đơn đã đóng).
 */
export const UNSETTLED_GRACE_MS = 24 * 60 * 60 * 1000;

/** Trạng thái cổng của một đơn; none = đơn không đi qua cổng ZaloPay (VietQR, giả lập) */
export type GatewayStatus = QueryResult['status'] | 'none';

/** Đơn đã quá hạn bên ReStore: có được đóng (EXPIRED) không, theo kết quả hỏi ZaloPay */
export function canCloseExpired(status: GatewayStatus, expiresAt: Date, now: Date) {
  switch (status) {
    case 'paid':
      return false;
    case 'processing':
    case 'unknown':
      return now.getTime() - expiresAt.getTime() >= UNSETTLED_GRACE_MS;
    default:
      return true;
  }
}

/**
 * Tài liệu ZaloPay: chưa nhận callback thì hỏi đơn khoảng mỗi phút một lần tới khi có callback
 * hoặc đơn hết hạn, và hỏi ít nhất một lần sau khi hết hạn.
 */
export const QUERY_INTERVAL_MS = 60_000;

/**
 * Có cần hỏi ZaloPay lại không, theo lần hỏi trước (lastAt, ms). Chưa hỏi lần nào, hoặc đã quá một
 * phút, thì hỏi. Đơn đã hết hạn mà lần hỏi trước còn trước giờ hết hạn thì hỏi luôn: kết quả dùng để
 * đóng đơn phải có sau giờ hết hạn.
 */
export function queryDue(lastAt: number | undefined, expiresAt: Date, now: Date) {
  if (lastAt == null) return true;
  if (expiresAt <= now && lastAt < expiresAt.getTime()) return true;
  return now.getTime() - lastAt >= QUERY_INTERVAL_MS;
}

export type RedirectData = { appTransId: string; status: number; amount: number };

/**
 * Kiểm tham số ZaloPay gắn vào trang chuyển về: checksum = HMAC(key2,
 * appid|apptransid|pmcid|bankcode|amount|discountamount|status). Sai chữ ký hoặc sai app thì null.
 * Tài liệu: https://docs.zalopay.vn/docs/guides/payment-acceptance/payment-gateway/intro/
 */
export function verifyRedirect(config: ZaloPayConfig, query: Record<string, unknown>): RedirectData | null {
  const field = (name: string) => (typeof query[name] === 'string' ? query[name] as string : '');
  const checksum = field('checksum').toLowerCase();
  if (!checksum || field('appid') !== config.appId || !field('apptransid')) return null;
  const input = ['appid', 'apptransid', 'pmcid', 'bankcode', 'amount', 'discountamount', 'status'].map(field).join('|');
  const expected = Buffer.from(hmac(config.key2, input));
  const given = Buffer.from(checksum);
  if (expected.length !== given.length || !timingSafeEqual(expected, given)) return null;
  return { appTransId: field('apptransid'), status: Number(field('status')), amount: Number(field('amount')) };
}

export type CallbackData = { app_trans_id: string; zp_trans_id: number | string; amount: number };

/** Kiểm chữ ký callback: mac = HMAC(key2, data) trên nguyên chuỗi data. Sai chữ ký trả null. */
export function verifyCallback(config: ZaloPayConfig, data: unknown, mac: unknown): CallbackData | null {
  if (typeof data !== 'string' || typeof mac !== 'string') return null;
  const expected = Buffer.from(hmac(config.key2, data));
  const given = Buffer.from(mac.toLowerCase());
  if (expected.length !== given.length || !timingSafeEqual(expected, given)) return null;
  try {
    const parsed = JSON.parse(data) as Partial<CallbackData>;
    if (typeof parsed.app_trans_id !== 'string' || parsed.zp_trans_id == null || typeof parsed.amount !== 'number') return null;
    return { app_trans_id: parsed.app_trans_id, zp_trans_id: parsed.zp_trans_id, amount: parsed.amount };
  } catch {
    return null;
  }
}
