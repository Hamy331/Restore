import { randomUUID } from 'node:crypto';
import type { Prisma } from '@prisma/client';
import { prisma } from '../../../../lib/prisma.js';
import { AppError } from '../../../../common/errors/app-error.js';
import { withQuotaTransaction } from '../../../commerce/index.js';
import type { AssistantReply } from '../chat.type.js';
import type { Content } from '../../shared/ai.type.js';
import { redact, redactValue } from '../../../../common/security/redaction.js';
import type { ConversationState } from '../services/chat-memory.js';

const json = (value: unknown) => JSON.parse(JSON.stringify(value)) as Prisma.InputJsonValue;
const missing = () => new AppError(404, 'AI_CONVERSATION_NOT_FOUND', 'Không tìm thấy cuộc trò chuyện.');

export async function owned(userId: string, id: string) {
  const row = await prisma.aiConversation.findFirst({ where: { id, userId } });
  if (!row) throw missing();
  return row;
}

/** Service gọi begin() trước khi xử lý AI. Mọi truy vấn dưới đây dùng chung transaction. */
export async function begin(userId: string, id: string, requestId: string, input: string) {
  const message = redact(input);
  return withQuotaTransaction(async (tx) => {
    const now = new Date();

    // 1. Xác nhận chủ hội thoại trước khi đọc bất kỳ câu trả lời cũ nào.
    const conversation = await getOrCreateConversation(tx, id, userId);

    // 2. Trả lại lượt đã lưu ngay cả khi có lượt mới đang chạy. Không tính thêm hạn mức.
    const cached = await findPreviousRequest(tx, id, requestId, message);
    if (cached) return { cached, lease: null };

    // 3. Chỉ xử lý một câu hỏi mới tại một thời điểm trong mỗi hội thoại.
    checkConversationBusy(conversation.busyUntil, now);

    // 4. Kiểm tra và ghi nhận lượt dùng chung cho mọi hội thoại của tài khoản.
    await checkRateLimit(tx, userId, now);

    // 5. Giữ quyền xử lý rồi trả ngữ cảnh về Service. Transaction kết thúc trước khi gọi AI.
    const lease = await acquireLease(tx, id, now);
    return { cached: null, lease, state: conversation.state };
  });
}

async function getOrCreateConversation(tx: Prisma.TransactionClient, id: string, userId: string) {
  const conversation = await tx.aiConversation.upsert({
    where: { id },
    create: { id, userId },
    update: {},
  });
  if (conversation.userId !== userId) throw missing();
  return conversation;
}

async function findPreviousRequest(
  tx: Prisma.TransactionClient, conversationId: string, requestId: string, message: string,
) {
  // Mỗi requestId chỉ xác định một lượt trong phạm vi một hội thoại.
  const previous = await tx.aiTurn.findUnique({
    where: { conversationId_requestId: { conversationId, requestId } },
  });
  if (!previous) return null;
  if (previous.input !== message) {
    throw new AppError(409, 'AI_REQUEST_CHANGED', 'Mã yêu cầu đã được dùng cho nội dung khác.');
  }
  return previous.response as unknown as AssistantReply;
}

function checkConversationBusy(busyUntil: Date | null, now: Date) {
  if (busyUntil && busyUntil > now) {
    throw new AppError(409, 'AI_BUSY', 'Hội thoại đang xử lý. Vui lòng thử lại sau.');
  }
}

async function checkRateLimit(tx: Prisma.TransactionClient, userId: string, now: Date) {
  // Đếm các lượt đã lưu trong 10 giây gần nhất để chặn gửi liên tục.
  const rapidTurns = await tx.aiTurn.count({
    where: { conversation: { userId }, createdAt: { gt: new Date(now.getTime() - 10_000) } },
  });
  if (rapidTurns >= 5) {
    throw new AppError(429, 'AI_RATE_LIMIT', 'Bạn gửi hơi nhanh. Hãy đợi khoảng 10 giây rồi thử lại nhé.');
  }

  // Hạn mức 10 phút tính từ lượt đầu của khoảng đó. Hạn mức ngày tính theo UTC.
  const usage = await tx.aiUsage.findUnique({ where: { userId } });
  const sameWindow = usage && now.getTime() - usage.windowStart.getTime() < 600_000;
  const windowStart = sameWindow ? usage.windowStart : now;
  const windowCount = sameWindow ? usage.windowCount + 1 : 1;
  const dayStart = new Date(now.toISOString().slice(0, 10));
  const dayCount = usage && dayStart.getTime() === usage.dayStart.getTime() ? usage.dayCount + 1 : 1;
  if (windowCount > 20 || dayCount > 100) {
    throw new AppError(429, 'AI_RATE_LIMIT', 'Bạn đã đạt giới hạn AI (20 lượt/10 phút, 100 lượt/ngày).');
  }

  const data = { windowStart, windowCount, dayStart, dayCount };
  await tx.aiUsage.upsert({ where: { userId }, create: { userId, ...data }, update: data });
}

async function acquireLease(tx: Prisma.TransactionClient, id: string, now: Date) {
  // Mã này hết hạn sau 120 giây nếu tiến trình dừng trước khi lưu hoặc mở khóa.
  const lease = randomUUID();
  const busyUntil = new Date(now.getTime() + 120_000);
  await tx.aiConversation.update({ where: { id }, data: { lease, busyUntil } });
  return lease;
}

export const recentTurns = (id: string) => prisma.aiTurn.findMany({
  where: { conversationId: id },
  orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
  take: 10,
});

/** Lưu trọn một lượt hỏi đáp và ngữ cảnh mới trong cùng transaction. */
export async function finish(
  id: string, lease: string, requestId: string, input: string,
  response: AssistantReply, contents: Content[], state?: ConversationState,
) {
  input = redact(input);
  response = redactValue(response);
  contents = redactValue(contents);
  return prisma.$transaction(async (tx) => {
    // Chỉ lượt còn giữ đúng lease mới được cập nhật ngữ cảnh và mở khóa.
    const changed = await tx.aiConversation.updateMany({
      where: { id, lease, busyUntil: { gt: new Date() } },
      data: { lease: null, busyUntil: null, ...(state ? { state: json(redactValue(state)) } : {}) },
    });
    if (!changed.count) {
      throw new AppError(409, 'AI_LEASE_EXPIRED', 'Yêu cầu đã hết thời gian xử lý. Vui lòng thử lại.');
    }

    // Nếu ghi AiTurn thất bại, database cũng hoàn tác thay đổi ngữ cảnh ở trên.
    await tx.aiTurn.create({
      data: { conversationId: id, requestId, input, response: json(response), contents: json(contents) },
    });
    return response;
  });
}

// Khi gặp lỗi, mở khóa đúng lượt mà không thay đổi ngữ cảnh.
export const release = (id: string, lease: string) => prisma.aiConversation.updateMany({
  where: { id, lease },
  data: { lease: null, busyUntil: null },
});

export async function listRecent(userId: string, after?: string) {
  const rows = await prisma.aiConversation.findMany({
    where: { userId, turns: { some: {} } },
    orderBy: [{ updatedAt: 'desc' }, { id: 'desc' }],
    take: 30,
      ...(after && { cursor: { id: after, userId }, skip: 1 }),
    select: {
      id: true, turns: {
        take: 1, orderBy: [{ createdAt: 'asc' }, { id: 'asc' }], select: { input: true },
      },
    },
  });
  return rows.map(row => ({ id: row.id, title: redact(row.turns[0].input).slice(0, 120) }));
}

export async function history(userId: string, id: string) {
  await owned(userId, id);
  const turns = await prisma.aiTurn.findMany({
    where: { conversationId: id }, orderBy: [{ createdAt: 'asc' }, { id: 'asc' }],
    select: { requestId: true, input: true, response: true },
  });
  return redactValue(turns.map(row => ({ requestId: row.requestId, input: row.input, response: row.response as unknown as AssistantReply })));
}

export async function remove(userId: string, id: string) {
  return withQuotaTransaction(async (tx) => {
    const row = await tx.aiConversation.findFirst({ where: { id, userId } });
    if (!row) throw missing();
    if (row.busyUntil && row.busyUntil > new Date()) throw new AppError(409, 'AI_BUSY', 'Đợi câu trả lời xong trước khi xóa hội thoại.');
    await tx.aiConversation.delete({ where: { id } });
  });
}
