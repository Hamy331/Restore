import { Request, Response } from 'express';
import { created, ok, paginated } from '../../../common/http/response.js';
import { AuthRequest } from '../../../middlewares/auth.middleware.js';
import { getInput, ValidatedInput } from '../../../middlewares/validate.middleware.js';
import * as creditService from '../services/credit.service.js';
import { appReturnUrl, webReturnUrl } from '../credit.vnpay.js';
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
  created(res, await creditService.createTopup(req.user!.userId, body, req.ip));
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

/** IPN VNPAY: luôn trả HTTP 200, kết quả nằm trong { RspCode, Message } như VNPAY yêu cầu */
export async function vnpayIpn(req: Request, res: Response) {
  res.status(200).json(await creditService.vnpayIpn(req.query));
}

const escapeHtml = (value: string) =>
  value.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');

/**
 * Return URL VNPAY: trang nhỏ mở lại app (deep link) ở màn kết quả của đơn. Trình duyệt có thể chặn tự chuyển
 * sang app nên luôn có nút bấm.
 */
export async function vnpayReturn(req: Request, res: Response) {
  const outcome = await creditService.vnpayReturn(req.query);
  const query = new URLSearchParams({ result: outcome.result });
  if (outcome.orderId) query.set('orderId', outcome.orderId);
  if (outcome.code) query.set('code', outcome.code);
  const target = escapeHtml(`${appReturnUrl()}?${query}`);
  const title = outcome.result === 'success' ? 'Thanh toán xong' : outcome.result === 'failed' ? 'Thanh toán chưa thành công' : 'Đã nhận kết quả';
  res.set('Cache-Control', 'no-store').type('html').send(`<!doctype html>
<html lang="vi"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta http-equiv="refresh" content="0;url=${target}"><title>${title} · RoundStore</title>
<style>body{font-family:system-ui,sans-serif;margin:0;padding:48px 24px;text-align:center;color:#29231B}
a{display:inline-block;margin-top:20px;padding:14px 28px;border-radius:26px;background:#1068FE;color:#fff;text-decoration:none;font-weight:600}</style>
</head><body><h1 style="font-size:22px">${title}</h1><p>Đang mở lại ứng dụng RoundStore…</p>
<a href="${target}">Mở RoundStore</a></body></html>`);
}

/**
 * Return URL của đơn mở từ trình duyệt (web, desktop): chuyển thẳng về trang nạp xu của bản web, mở đúng đơn.
 * Không cộng xu ở đây; tab cũ của người mua cũng tự thấy kết quả khi IPN về.
 */
export async function vnpayReturnWeb(req: Request, res: Response) {
  const outcome = await creditService.vnpayReturn(req.query);
  const target = outcome.orderId ? `${webReturnUrl()}?${new URLSearchParams({ order: outcome.orderId })}` : webReturnUrl();
  res.set('Cache-Control', 'no-store').redirect(302, target);
}
