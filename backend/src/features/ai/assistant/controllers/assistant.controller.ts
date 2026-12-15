import type { Response } from 'express';
import type { AuthRequest } from '../../../../middlewares/auth.middleware.js';
import { noContent, ok } from '../../../../common/http/response.js';
import { parse } from '../../../../common/validation/schemas.js';
import { conversationId, messageBody } from '../assistant.validator.js';
import * as service from '../services/assistant.service.js';
import { AppError } from '../../../../common/errors/app-error.js';
import { streamSse } from '../../../../common/http/sse.js';

/*
 * Controller chỉ làm 4 việc: đọc + kiểm tra dữ liệu (Zod), gọi service, trả kết quả, để lỗi cho error middleware.
 * Route đã kiểm tra đăng nhập và quyền ai:assistant-use nên req.user chắc chắn có.
 */

export async function send(req: AuthRequest, res: Response) { // hàm nhận request từ route, gọi service.send để gửi câu hỏi lên BE, nhận phản hồi và trả về cho route
  const id = parse(conversationId, req.params.id);
  const { requestId, message } = parse(messageBody, req.body);
  ok(res, await service.send({ userId: req.user!.userId, conversationId: id, requestId, message }));
}

export async function stream(req: AuthRequest, res: Response) { // hàm nhận request từ route, gọi service.send để gửi câu hỏi lên BE, nhận phản hồi và trả về cho route
  const id = parse(conversationId, req.params.id);
  const { requestId, message } = parse(messageBody, req.body);
  // streamSse lo phần SSE (header, gửi sự kiện, app hủy, lỗi giữa chừng); ở đây chỉ gọi service
  await streamSse(res, async (send, signal) => {
    // emit: service báo trạng thái (đang suy nghĩ, đang tìm tin...) về app trong lúc xử lý
    const reply = await service.send({ userId: req.user!.userId, conversationId: id, requestId, message, emit: send, signal });
    return { type: 'done', reply };
  }, new AppError(503, 'AI_UNAVAILABLE', 'AI chưa thể trả lời. Bạn thử lại nhé.'));
}

export async function list(req: AuthRequest, res: Response) { // hàm nhận request từ route, gọi service.listRecent để lấy danh sách các cuộc trò chuyện gần đây của người dùng, nhận phản hồi và trả về cho route
  const after = req.query.after === undefined ? undefined : parse(conversationId, req.query.after);
  ok(res, await service.listRecent(req.user!.userId, after));
}

export async function history(req: AuthRequest, res: Response) { // hàm nhận request từ route, gọi service.history để lấy lịch sử trò chuyện của người dùng, nhận phản hồi và trả về cho route
  ok(res, await service.history(req.user!.userId, parse(conversationId, req.params.id)));
}

export async function remove(req: AuthRequest, res: Response) { // hàm nhận request từ route, gọi service.remove để xóa cuộc trò chuyện của người dùng, nhận phản hồi và trả về cho route
  await service.remove(req.user!.userId, parse(conversationId, req.params.id));
  noContent(res);
}
