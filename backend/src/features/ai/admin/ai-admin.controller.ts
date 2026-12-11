import { Response } from 'express';
import { ok } from '../../../common/http/response.js';
import { AuthRequest } from '../../../middlewares/auth.middleware.js';
import { getInput, ValidatedInput } from '../../../middlewares/validate.middleware.js';
import * as aiAdmin from './ai-admin.service.js';
import type { AiConfigInput, AiOverridesQuery, AiSummaryQuery } from './ai-admin.validator.js';

export async function summary(_req: AuthRequest, res: Response) {
  const { query } = getInput<ValidatedInput<AiSummaryQuery>>(res);
  ok(res, await aiAdmin.getSummary(query.range));
}

export async function overrides(_req: AuthRequest, res: Response) {
  const { query } = getInput<ValidatedInput<AiOverridesQuery>>(res);
  ok(res, await aiAdmin.listOverrides(query));
}

export async function getConfig(_req: AuthRequest, res: Response) {
  ok(res, await aiAdmin.getConfig());
}

export async function updateConfig(req: AuthRequest, res: Response) {
  const { body } = getInput<ValidatedInput<undefined, undefined, AiConfigInput>>(res);
  ok(res, await aiAdmin.updateConfig(req.user!.userId, body));
}
