import { Request, Response } from 'express';
import { created, ok, paginated } from '../../../common/http/response.js';
import { AuthRequest } from '../../../middlewares/auth.middleware.js';
import { getInput, ValidatedInput } from '../../../middlewares/validate.middleware.js';
import * as creditService from '../services/credit.service.js';
import type { HistoryQuery, TopupInput } from '../credit.validator.js';

type Id = { id: string };

export async function listPackages(_req: AuthRequest, res: Response) {
  ok(res, await creditService.listPackages());
}

export async function getWallet(req: AuthRequest, res: Response) {
  ok(res, await creditService.getWallet(req.user!.userId));
}

export async function getBonusBatches(req: AuthRequest, res: Response) {
  ok(res, await creditService.getBonusBatches(req.user!.userId));
}

export async function listTransactions(req: AuthRequest, res: Response) {
  const { query } = getInput<ValidatedInput<HistoryQuery>>(res);
  const { items, ...page } = await creditService.listTransactions(req.user!.userId, query);
  paginated(res, items, page);
}

export async function createTopup(req: AuthRequest, res: Response) {
  const { body } = getInput<ValidatedInput<undefined, undefined, TopupInput>>(res);
  created(res, await creditService.createTopup(req.user!.userId, body));
}

export async function getTopup(req: AuthRequest, res: Response) {
  const { params } = getInput<ValidatedInput<undefined, Id>>(res);
  ok(res, await creditService.getTopup(req.user!.userId, params.id));
}

export async function cancelTopup(req: AuthRequest, res: Response) {
  const { params } = getInput<ValidatedInput<undefined, Id>>(res);
  ok(res, await creditService.cancelTopup(req.user!.userId, params.id));
}

export async function simulateSandbox(req: AuthRequest, res: Response) {
  const { params, body } = getInput<ValidatedInput<undefined, Id, { result: 'success' | 'fail' }>>(res);
  ok(res, await creditService.simulateSandbox(req.user!.userId, params.id, body.result));
}

/** ZaloPay gọi khi khách trả xong; luôn trả 200 kèm return_code theo quy ước của ZaloPay */
export async function zaloPayCallback(req: Request, res: Response) {
  res.json(await creditService.zaloPayCallback((req.body ?? {}) as { data?: unknown; mac?: unknown }));
}

/** SePay báo tiền vào tài khoản VietQR (chữ ký X-SePay-Signature, hoặc Authorization: Apikey ...) */
export async function sepayWebhook(req: Request, res: Response) {
  const { status, body } = await creditService.sepayWebhook({
    authorization: req.headers.authorization,
    signature: req.headers['x-sepay-signature'],
    timestamp: req.headers['x-sepay-timestamp'],
    rawBody: (req as Request & { rawBody?: Buffer }).rawBody,
    body: req.body,
  });
  res.status(status).json(body);
}

const RETURN_PAGES: Record<creditService.ZaloPayReturnResult, [string, string]> = {
  paid: ['Thanh toán thành công', 'Xu đã được cộng vào ví. Quay lại ứng dụng RoundStore để tiếp tục.'],
  pending: ['Đang chờ ZaloPay xác nhận', 'Quay lại ứng dụng RoundStore, xu sẽ được cộng khi ZaloPay xác nhận thanh toán.'],
  failed: ['Thanh toán chưa thành công', 'Giao dịch chưa hoàn tất. Quay lại ứng dụng RoundStore để thử lại hoặc huỷ đơn.'],
  invalid: ['Chưa xác minh được kết quả', 'Quay lại ứng dụng RoundStore để xem trạng thái đơn nạp.'],
};

/**
 * Trang ZaloPay chuyển khách về sau khi trả. Chỉ tin kết quả khi checksum đúng, và hỏi ZaloPay
 * trạng thái đơn trước khi báo thành công (xem creditService.zaloPayReturn).
 */
export async function zaloPayReturn(req: Request, res: Response) {
  const [title, body] = RETURN_PAGES[await creditService.zaloPayReturn(req.query as Record<string, unknown>)];
  res.type('html').send(`<!doctype html><html lang="vi"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>RoundStore</title></head>
<body style="font-family:system-ui,sans-serif;text-align:center;padding:48px 16px;color:#333">
<h2>${title}</h2><p>${body}</p>
</body></html>`);
}
