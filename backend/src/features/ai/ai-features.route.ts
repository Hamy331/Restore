import { Router } from 'express';
import { ok } from '../../common/http/response.js';
import { aiConfigured } from './ai.config.js';

/**
 * Tính năng AI có dùng được không, gắn tại /api/v1/ai/features. Không cần đăng nhập.
 * Chỉ đọc cấu hình máy chủ (.env): app ẩn nút "Soạn bằng AI" và bong bóng trợ lý khi máy chủ chưa bật AI.
 *
 * Trả về: { compose: boolean, assistant: boolean }
 */
export const aiFeaturesRouter = Router();

aiFeaturesRouter.get('/', (_req, res) => {
  const enabled = aiConfigured();
  ok(res, { compose: enabled, assistant: enabled });
});
