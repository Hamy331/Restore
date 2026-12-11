import { Router } from 'express';
import { ok } from '../../../common/http/response.js';
import { publicAiFeatures } from './ai-config.service.js';

/**
 * Tính năng AI đang bật, gắn tại /api/v1/ai/features. Không cần đăng nhập.
 * App dùng để ẩn nút "Soạn bằng AI" và bong bóng trợ lý khi admin tắt (hoặc máy chủ chưa bật AI).
 *
 * Trả về: { compose: boolean, assistant: boolean }
 */
export const aiFeaturesRouter = Router();

aiFeaturesRouter.get('/', async (_req, res) => {
  ok(res, await publicAiFeatures());
});
