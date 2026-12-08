import { Response } from 'express';
import { created, ok } from '../../../common/http/response.js';
import { AuthRequest } from '../../../middlewares/auth.middleware.js';
import { getInput, ValidatedInput } from '../../../middlewares/validate.middleware.js';
import type {
  AdminOrderQuery, IdParams, ProfessionalInput, ProfessionalQuery, QuoteQuery, StoreOrderInput, StorePackageInput, SubscribeInput,
  RenewalInput,
} from '../commerce.dto.js';
import * as professionalService from '../services/professional.service.js';
import * as storeService from '../services/store.service.js';

export async function listCategories(_req: AuthRequest, res: Response) {
  ok(res, await storeService.listCategories());
}

export async function listPackages(req: AuthRequest, res: Response) {
  ok(res, await storeService.listPackages(req.query.includeFree === 'true'));
}

export async function getMine(req: AuthRequest, res: Response) {
  ok(res, await storeService.getMyStore(req.user!.userId));
}

export async function quote(req: AuthRequest, res: Response) {
  const { query } = getInput<ValidatedInput<QuoteQuery>>(res);
  ok(res, await storeService.getPlanQuote(req.user!.userId, query));
}

export async function getProfessional(req: AuthRequest, res: Response) {
  ok(res, await professionalService.getMyProfessional(req.user!.userId));
}

export async function professionalQuote(req: AuthRequest, res: Response) {
  const { query } = getInput<ValidatedInput<ProfessionalQuery>>(res);
  ok(res, await professionalService.getProfessionalQuote(req.user!.userId, query.months));
}

export async function subscribeProfessional(req: AuthRequest, res: Response) {
  const { body } = getInput<ValidatedInput<undefined, undefined, ProfessionalInput>>(res);
  ok(res, await professionalService.subscribeProfessional(req.user!.userId, body.months, body.termsVersion));
}

export async function subscribe(req: AuthRequest, res: Response) {
  const { body } = getInput<ValidatedInput<undefined, undefined, SubscribeInput>>(res);
  ok(res, await storeService.subscribeWithCredits(req.user!.userId, body));
}

export async function subscribeQr(req: AuthRequest, res: Response) {
  const { body } = getInput<ValidatedInput<undefined, undefined, SubscribeInput>>(res);
  ok(res, await storeService.subscribeWithQr(req.user!.userId, body));
}

export async function setRenewal(req: AuthRequest, res: Response) {
  const { body } = getInput<ValidatedInput<undefined, undefined, RenewalInput>>(res);
  ok(res, await storeService.setRenewal(req.user!.userId, body));
}

export async function createOrder(req: AuthRequest, res: Response) {
  const { body } = getInput<ValidatedInput<undefined, undefined, StoreOrderInput>>(res);
  created(res, await storeService.createOrder(req.user!.userId, body));
}

export async function listPendingOrders(_req: AuthRequest, res: Response) {
  ok(res, await storeService.listPendingOrders());
}

export async function confirmOrder(req: AuthRequest, res: Response) {
  const { params } = getInput<ValidatedInput<undefined, IdParams>>(res);
  ok(res, await storeService.confirmOrder(req.user!.userId, params.id, req.body?.reason));
}

/** Trả { success: true } không kèm data, như API cũ */
export async function rejectOrder(req: AuthRequest, res: Response) {
  const { params } = getInput<ValidatedInput<undefined, IdParams>>(res);
  await storeService.rejectStoreOrder(req.user!.userId, params.id, req.body?.reason);
  res.json({ success: true });
}

/* ---------- /admin/store-packages, /admin/store-orders ---------- */

export async function listAllPackages(_req: AuthRequest, res: Response) {
  ok(res, await storeService.listAllPackages());
}

export async function listOrders(_req: AuthRequest, res: Response) {
  ok(res, await storeService.listOrders(getInput<ValidatedInput<AdminOrderQuery>>(res).query));
}

export async function updatePackage(req: AuthRequest, res: Response) {
  const { params, body } = getInput<ValidatedInput<undefined, IdParams, StorePackageInput>>(res);
  ok(res, await storeService.updatePackage(req.user!.userId, params.id, body));
}
