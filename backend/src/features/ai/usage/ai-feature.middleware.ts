import type { NextFunction, Request, Response } from 'express';
import { assertAiFeature, type AiSwitch } from './ai-config.service.js';

/** Chặn route khi admin đã tắt tính năng AI [name]: 503 AI_DISABLED */
export const requireAiFeature = (name: AiSwitch) => async (_req: Request, _res: Response, next: NextFunction) => {
  await assertAiFeature(name);
  next();
};
