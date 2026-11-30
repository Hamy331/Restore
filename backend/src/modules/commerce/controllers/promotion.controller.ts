import { Response } from 'express';
import { created, ok } from '../../../common/http/response.js';
import { AuthRequest } from '../../../middlewares/auth.middleware.js';
import { getInput, ValidatedInput } from '../../../middlewares/validate.middleware.js';
import type { AdminOrderQuery, IdParams, PromotionPackageInput } from '../commerce.dto.js';
import * as promotionService from '../services/promotion.service.js';

export async function listPackages(_req: AuthRequest, res: Response) {
  ok(res, await promotionService.listPackages());
}

export async function createPackage(req: AuthRequest, res: Response) {
  const { body } = getInput<ValidatedInput<undefined, undefined, PromotionPackageInput>>(res);
  created(res, await promotionService.createPackage(req.user!.userId, body));
}

export async function updatePackage(req: AuthRequest, res: Response) {
  const { params, body } = getInput<ValidatedInput<undefined, IdParams, PromotionPackageInput>>(res);
  ok(res, await promotionService.updatePackage(req.user!.userId, params.id, body));
}

export async function listMine(req: AuthRequest, res: Response) {
  ok(res, await promotionService.listMine(req.user!.userId));
}

/* ---------- /admin/promotion-orders ---------- */

export async function listOrders(_req: AuthRequest, res: Response) {
  ok(res, await promotionService.listOrders(getInput<ValidatedInput<AdminOrderQuery>>(res).query));
}
