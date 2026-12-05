import { countBadges, getInsights } from '../repositories/dashboard.repository.js';
import { Response } from 'express';
import { ok } from '../../../common/http/response.js';
import { AuthRequest } from '../../../middlewares/auth.middleware.js';
import * as dashboardService from '../services/dashboard.service.js';

export async function getOverview(_req: AuthRequest, res: Response) {
  ok(res, await dashboardService.getOverview());
}

export async function insights(_req: AuthRequest, res: Response) {
  ok(res, await getInsights());
}

export async function badges(_req: AuthRequest, res: Response) {
  ok(res, await countBadges());
}
