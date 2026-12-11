import { Response } from 'express';
import { created, ok } from '../../../common/http/response.js';
import { AuthRequest } from '../../../middlewares/auth.middleware.js';
import { getInput, ValidatedInput } from '../../../middlewares/validate.middleware.js';
import type { IdParams } from '../commerce.dto.js';
import type {
  PricingCategoryInput, ProfessionalConfigInput, QuotaGroupInput, ServicePricesInput,
} from '../pricing-admin.validator.js';
import * as pricingAdmin from '../services/pricing-admin.service.js';

export async function getProfessionalConfig(_req: AuthRequest, res: Response) {
  ok(res, await pricingAdmin.getProfessionalConfig());
}

export async function updateProfessionalConfig(req: AuthRequest, res: Response) {
  const { body } = getInput<ValidatedInput<undefined, undefined, ProfessionalConfigInput>>(res);
  ok(res, await pricingAdmin.updateProfessionalConfig(req.user!.userId, body));
}

export async function getPricing(_req: AuthRequest, res: Response) {
  ok(res, await pricingAdmin.getPricing());
}

export async function updateServicePrices(req: AuthRequest, res: Response) {
  const { body } = getInput<ValidatedInput<undefined, undefined, ServicePricesInput>>(res);
  ok(res, await pricingAdmin.updateServicePrices(req.user!.userId, body));
}

export async function updatePricingCategory(req: AuthRequest, res: Response) {
  const { params, body } = getInput<ValidatedInput<undefined, IdParams, PricingCategoryInput>>(res);
  ok(res, await pricingAdmin.updatePricingCategory(req.user!.userId, params.id, body));
}

export async function getQuotaGroups(_req: AuthRequest, res: Response) {
  ok(res, await pricingAdmin.getQuotaGroups());
}

export async function createQuotaGroup(req: AuthRequest, res: Response) {
  const { body } = getInput<ValidatedInput<undefined, undefined, QuotaGroupInput & { id: string }>>(res);
  created(res, await pricingAdmin.createQuotaGroup(req.user!.userId, body));
}

export async function updateQuotaGroup(req: AuthRequest, res: Response) {
  const { params, body } = getInput<ValidatedInput<undefined, IdParams, QuotaGroupInput>>(res);
  ok(res, await pricingAdmin.updateQuotaGroup(req.user!.userId, params.id, body));
}

export async function deleteQuotaGroup(req: AuthRequest, res: Response) {
  const { params } = getInput<ValidatedInput<undefined, IdParams>>(res);
  ok(res, await pricingAdmin.deleteQuotaGroup(req.user!.userId, params.id));
}
