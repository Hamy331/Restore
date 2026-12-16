import type { Response } from 'express';
import type { AuthRequest } from '../../../../middlewares/auth.middleware.js';
import { noContent, ok } from '../../../../common/http/response.js';
import { parse } from '../../../../common/validation/schemas.js';
import { conversationId, messageBody } from '../chat.validator.js';
import * as service from '../services/chat.service.js';
import { AppError } from '../../../../common/errors/app-error.js';
import { streamSse } from '../../../../common/http/sse.js';

/** POST /conversations/:id/messages/stream từ AssistantRepository.sendMessage() của Flutter. */
export async function stream(req: AuthRequest, res: Response) {
  // 1. Zod kiểm tra ID hội thoại trong URL và hai trường trong JSON mà app gửi.
  const id = parse(conversationId, req.params.id);
  const { requestId, message } = parse(messageBody, req.body);

  // 2. streamSse cung cấp hàm gửi sự kiện và tín hiệu hủy khi app ngắt kết nối.
  await streamSse(res, async (send, signal) => {
    // 3. Giao câu hỏi cho Service. Middleware xác thực đã gắn người dùng vào req.user.
    const reply = await service.send({
      userId: req.user!.userId,
      conversationId: id,
      requestId,
      message,
      emit: send, // Service dùng emit để gửi các sự kiện status trong lúc xử lý.
      signal,
    });

    // 4. streamSse ghi sự kiện cuối vào HTTP response để Flutter đọc bằng parseAssistantStream().
    return { type: 'done', reply };
  }, new AppError(503, 'AI_UNAVAILABLE', 'AI chưa thể trả lời. Bạn thử lại nhé.'));
}

// Liệt kê các hội thoại gần đây của người đang đăng nhập.
export async function list(req: AuthRequest, res: Response) {
  const after = req.query.after === undefined ? undefined : parse(conversationId, req.query.after);
  ok(res, await service.listRecent(req.user!.userId, after));
}

// Đọc các lượt hỏi đáp trong hội thoại được chọn.
export async function history(req: AuthRequest, res: Response) {
  ok(res, await service.history(req.user!.userId, parse(conversationId, req.params.id)));
}

// Xóa hội thoại và trả mã 204 khi thành công.
export async function remove(req: AuthRequest, res: Response) {
  await service.remove(req.user!.userId, parse(conversationId, req.params.id));
  noContent(res);
}
