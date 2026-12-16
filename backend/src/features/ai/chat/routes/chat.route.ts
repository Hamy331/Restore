import { Router } from 'express';
import { PERMISSION } from '../../../../common/auth/permissions.js';
import { requirePermission } from '../../../../middlewares/auth.middleware.js';
import * as controller from '../controllers/chat.controller.js';

/** Trợ lý RoundStore AI, gắn tại /api/v1/ai/assistant */
export const assistantRouter = Router();
// Mọi route: phải đăng nhập (401) và vai trò có quyền ai:assistant-use (403). USER có, ADMIN không có.
assistantRouter.use(requirePermission(PERMISSION.AI_ASSISTANT_USE));

// Sau khi xác thực, Express chuyển câu hỏi từ Flutter đến stream() trong Controller.
assistantRouter.post('/conversations/:id/messages/stream', controller.stream);

assistantRouter.get('/conversations/:id', controller.history);

assistantRouter.get('/conversations', controller.list);

assistantRouter.delete('/conversations/:id', controller.remove);
