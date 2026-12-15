import { AppError } from '../../../../common/errors/app-error.js';
import type { AiProvider, AssistantEvent, Content } from '../assistant.type.js';
import * as repository from '../repositories/assistant.repository.js';
import { configuredProvider } from './gemini.provider.js';
import { boundedHistory, runAssistant } from './orchestrator.js';
import { declarations, ToolSession } from './tools.service.js';
import { redact, redactValue } from '../../../../common/security/redaction.js';
import { localDecision, extractDecision, fallbackDecision, type Decision } from './dialogue.service.js';
import { isProviderRateLimit, KEYWORD_SEARCH_NOTICE } from './rate-limit-fallback.js';
import { readState, type ConversationState } from './conversation-state.js';
import { activeCategories } from '../repositories/dialogue.repository.js';
import { executeShopping } from './shopping-dialogue.service.js';
import type { AssistantReply } from '../assistant.type.js';

/** Dữ liệu của một lượt hỏi trợ lý (controller, test và script đều gọi send() với object này) */
export type SendMessageInput = {
  /** Người hỏi (lấy từ JWT, không bao giờ lấy từ body) */
  userId: string;
  /** UUID hội thoại do app tạo */
  conversationId: string;
  /** UUID của lần gửi: gửi lại cùng requestId + cùng câu thì nhận lại kết quả đã lưu (idempotency) */
  requestId: string;
  message: string;
  /** Bỏ trống thì dùng Gemini thật; test truyền bản giả */
  provider?: AiProvider;
  /** Báo trạng thái về app qua SSE (đang suy nghĩ, đang tìm tin...); gọi JSON thường thì không có */
  emit?: (event: AssistantEvent) => void;
  /** Bị hủy khi app ngắt kết nối */
  signal?: AbortSignal;
};

/**
 * Một lượt hỏi trợ lý, từ câu hỏi đến câu trả lời đã lưu.
 *   1. Che thông tin nhạy cảm   2. Chọn provider (AI chưa bật thì 503)
 *   3–5. repository.begin: kiểm tra hội thoại, requestId gửi lại, giới hạn lượt; giữ lease
 *   6. Khôi phục trạng thái hội thoại   7. resolveIntent: hiểu câu hỏi
 *   8. handleDecision: trả lời tại chỗ / tìm tin / gọi Gemini   9. Lưu lượt hỏi và trạng thái mới
 * Lỗi ở bước 6–9 thì trả lease và giữ nguyên trạng thái cũ.
 */
export async function send(input: SendMessageInput): Promise<AssistantReply> {
  // nhận dữ liệu từ controller, xử lý câu hỏi, trả câu trả lời về cho controller
  const { userId, conversationId, requestId, emit } = input;
  const message = redact(input.message); // redact là hàm che thông tin nhạy cảm truyền message vào
  // Chưa truyền provider thì dùng Gemini thật; máy chủ chưa bật AI thì báo 503 AI_NOT_CONFIGURED trước khi tính lượt
  const provider = input.provider ?? configuredProvider();
  // Kiểm tra quyền sở hữu hội thoại, requestId gửi lại (trả kết quả đã lưu), giới hạn lượt,
  // rồi giữ "lease" để một hội thoại không xử lý 2 câu cùng lúc
  const started = await repository.begin(userId, conversationId, requestId, message);
  if (started.cached) return redactValue(started.cached);
  const lease = started.lease!;
  try {
    // Hết 60 giây hoặc app hủy thì dừng mọi việc đang làm (gọi Gemini, tìm tin...)
    const signal = AbortSignal.any([AbortSignal.timeout(60_000), ...(input.signal ? [input.signal] : [])]);
    signal.throwIfAborted();
    // Trạng thái lượt trước: món đang tìm, ngân sách, kết quả đã hiện... (slot filling)
    const previous = readState(started.state);
    const { decision, keywordFallback } = await resolveIntent(previous, message, provider, signal, emit);
    const { reply, contents } = await handleDecision(decision, { userId, conversationId, message, provider, signal, emit, keywordFallback });
    signal.throwIfAborted();
    // Lưu lượt hỏi + trạng thái mới trong một transaction; lease đã hết hạn thì 409 và không lưu gì
    return await repository.finish(conversationId, lease, requestId, message, redactValue(reply),
      contents ?? [{ role: 'user', parts: [{ text: message }] }, { role: 'model', parts: [{ text: reply.text }] }], decision.state);
  } catch (error) {
    // Lỗi thì trả lease và KHÔNG lưu state mới, để lần thử lại bắt đầu từ trạng thái cũ
    await repository.release(conversationId, lease);
    if (error instanceof AppError) throw error;
    throw new AppError(503, 'AI_UNAVAILABLE', 'AI chưa thể trả lời lúc này. Vui lòng thử lại.');
  }
}

/**
 * Bước 7: hiểu câu hỏi thành một Decision (trả lời luôn, tìm tin, xem chi tiết, tìm rẻ hơn, hay để Gemini lo).
 * Câu đơn giản ("rẻ hơn", "cái đầu", "1 triệu") xử lý bằng luật tại chỗ, không gọi Gemini.
 * Câu khác nhờ Gemini tách nhu cầu; Gemini báo quá tải (429) thì tự tách bằng từ khóa ([keywordFallback] = true).
 */
async function resolveIntent(previous: ConversationState, message: string, provider: AiProvider, signal: AbortSignal,
  emit?: (event: AssistantEvent) => void): Promise<{ decision: Decision; keywordFallback: boolean }> {
  const local = localDecision(previous, message);
  if (local) return { decision: local, keywordFallback: false };
  emit?.({ type: 'status', stage: 'thinking' });
  try {
    const categories = provider.extractNeeds ? await activeCategories() : [];
    return { decision: await extractDecision(previous, message, provider, categories, signal), keywordFallback: false };
  } catch (error) {
    // Gemini 429 khi phân tích câu hỏi mua sắm: tự tách tên sản phẩm / ngân sách rồi vẫn tìm tin
    const fallback = isProviderRateLimit(error) ? fallbackDecision(previous, message) : undefined;
    if (!fallback) throw error;
    return { decision: fallback, keywordFallback: true };
  }
}

type TurnContext = {
  userId: string; conversationId: string; message: string; provider: AiProvider; signal: AbortSignal;
  emit?: (event: AssistantEvent) => void; keywordFallback: boolean;
};

/**
 * Bước 8: làm theo Decision, trả câu trả lời và (với nhánh Gemini) toàn bộ nội dung đã trao đổi để lưu làm lịch sử.
 *   - decision.reply: câu trả lời có sẵn (chào hỏi, hỏi lại ngân sách...), không gọi tool
 *   - tìm tin / xem chi tiết / rẻ hơn: gọi thẳng tool tìm tin, trả bản ghi thật từ database
 *   - còn lại (chính sách, hạn mức, thống kê bán hàng...): Gemini function calling + kiểm tra câu trả lời
 */
async function handleDecision(decision: Decision, turn: TurnContext): Promise<{ reply: AssistantReply; contents?: Content[] }> {
  if (decision.reply) return { reply: decision.reply };
  // ToolSession giữ userId của người hỏi: Gemini không thể đọc dữ liệu của tài khoản khác
  const session = new ToolSession(turn.userId, turn.provider, turn.signal);
  if (decision.cheaper || decision.search || decision.details) {
    await executeShopping(decision, session, turn.emit, turn.signal);
    if (turn.keywordFallback || session.keywordFallback) session.reply.text = `${KEYWORD_SEARCH_NOTICE}\n${session.reply.text}`.slice(0, 8000);
    return { reply: session.reply };
  }
  // 10 lượt gần nhất, cắt cho vừa giới hạn ký tự, làm ngữ cảnh cho Gemini
  const history = redactValue(boundedHistory((await repository.recentTurns(turn.conversationId)).reverse().map((row) => row.contents as unknown as Content[])));
  // Ý định đã rõ thì chỉ cho Gemini đúng tool cần dùng
  const scope = decision.state.intent === 'insights' ? ['my_seller_insights'] : decision.state.intent === 'knowledge' ? ['search_knowledge'] : decision.state.intent === 'quota' ? ['my_quota'] : undefined;
  const result = await runAssistant(turn.provider, history, turn.message, declarations, (name, args) => session.execute(name, args), turn.signal, turn.emit, scope);
  session.reply.text = result.text;
  return { reply: session.reply, contents: result.contents };
}

export function listRecent(userId: string, after?: string) {
  return repository.listRecent(userId, after);
}

export function history(userId: string, id: string) {
  return repository.history(userId, id);
}

export function remove(userId: string, id: string) {
  return repository.remove(userId, id);
}
