import { AppError } from '../../../../common/errors/app-error.js';
import type { AssistantEvent, AssistantReply } from '../chat.type.js';
import type { AiProvider, Content } from '../../shared/ai.type.js';
import * as repository from '../repositories/chat.repository.js';
import { configuredProvider } from '../../shared/gemini.provider.js';
import { runConversation } from './chat-conversation.js';
import { declarations, ToolSession } from './chat-tools.js';
import { citeSources } from './citations.js';
import { redact, redactValue } from '../../../../common/security/redaction.js';
import { localDecision, extractDecision, fallbackDecision, redirectDecision, type Decision } from './chat-intent.js';
import { isProviderRateLimit, KEYWORD_SEARCH_NOTICE } from './rate-limit-fallback.js';
import { prepareHistory, readState, type ConversationState } from './chat-memory.js';
import { activeCategories } from '../../rag/repositories/category.repository.js';
import { executeShopping } from './shopping.service.js';

/** Controller truyền vào một câu hỏi cùng thông tin xác thực và kết nối SSE. */
export type SendMessageInput = {
  userId: string; // Lấy từ JWT đã xác thực
  conversationId: string; // Một cuộc trò chuyện có nhiều lượt hỏi
  requestId: string; // Khi thử lại, app giữ nguyên mã của lượt hỏi
  message: string;
  provider?: AiProvider; // Test có thể truyền provider giả
  emit?: (event: AssistantEvent) => void; // Báo tiến trình về app
  signal?: AbortSignal; // Báo khi app ngắt kết nối
};

/** Bắt đầu ở đây khi trace từ controller.stream(). */
export async function send(input: SendMessageInput): Promise<AssistantReply> {
  // 1. Kiểm tra hội thoại. Nếu lượt này đã lưu, trả ngay kết quả cũ.
  const prepared = await prepareConversation(input);
  if (prepared.cached) return prepared.cached;

  try {
    // 2. Khôi phục món đang tìm, ngân sách và các kết quả đã hiện ở lượt trước.
    const signal = createTurnSignal(input.signal);
    const turn = { ...prepared, signal };
    const previous = readState(prepared.state);

    // 3. Xác định người dùng muốn làm gì, ví dụ “xem cái đầu tiên”.
    const intent = await resolveIntent(previous, turn);

    // 4. Trả lời ngay, tra sản phẩm hoặc nhờ Gemini gọi công cụ.
    const result = await handleDecision(intent, turn, previous);

    // 5. Chỉ trả kết quả cho Controller sau khi lưu thành công.
    signal.throwIfAborted();
    return await saveConversation(turn, intent.decision, result);
  } catch (error) {
    // Lỗi khi xử lý hoặc ghi dữ liệu đều phải giải phóng đúng lượt này.
    return handleConversationError(prepared.conversationId, prepared.lease, error);
  }
}

async function prepareConversation(input: SendMessageInput) {
  const { userId, conversationId, requestId, emit } = input;
  // Che dữ liệu nhạy cảm trước khi dùng câu hỏi cho cả database và Gemini.
  const message = redact(input.message);
  // Kiểm tra cấu hình trước khi tính lượt. Chưa gửi câu hỏi cho Gemini ở đây.
  const provider = input.provider ?? configuredProvider();

  const started = await repository.begin(userId, conversationId, requestId, message);
  if (started.cached) return { cached: redactValue(started.cached) };

  // Lượt mới có mã giữ quyền xử lý (lease) và ngữ cảnh đã lưu.
  return { ...started, userId, conversationId, requestId, message, provider, emit };
}

function createTurnSignal(clientSignal?: AbortSignal) {
  // Hủy khi hết 60 giây hoặc khi app đóng kết nối, tùy điều kiện nào đến trước.
  const timeout = AbortSignal.timeout(60_000);
  const signal = AbortSignal.any(clientSignal ? [timeout, clientSignal] : [timeout]);
  signal.throwIfAborted();
  return signal;
}

type TurnContext = {
  userId: string;
  conversationId: string;
  requestId: string;
  lease: string;
  message: string;
  provider: AiProvider;
  signal: AbortSignal;
  emit?: (event: AssistantEvent) => void;
};
type ResolvedIntent = { decision: Decision; keywordFallback: boolean };
type TurnResult = { reply: AssistantReply; contents?: Content[] };

async function resolveIntent(previous: ConversationState, turn: TurnContext): Promise<ResolvedIntent> {
  const { message, provider, signal, emit } = turn;
  // Dùng ngữ cảnh để hiểu các câu ngắn như “rẻ hơn” hoặc “cái đầu”.
  const local = localDecision(previous, message);
  if (local) return { decision: local, keywordFallback: false };

  emit?.({ type: 'status', stage: 'thinking' });
  try {
    // extractDecision gọi Gemini với chat-extract.md để tách nhu cầu.
    const categories = provider.extractNeeds ? await activeCategories() : [];
    const decision = await extractDecision(previous, message, provider, categories, signal);
    return { decision, keywordFallback: false };
  } catch (error) {
    // Khi Gemini báo quá hạn mức, thử tìm sản phẩm bằng từ khóa.
    const fallback = isProviderRateLimit(error) ? fallbackDecision(previous, message) : undefined;
    if (!fallback) throw error;
    return { decision: fallback, keywordFallback: true };
  }
}

async function handleDecision(intent: ResolvedIntent, turn: TurnContext, previous: ConversationState): Promise<TurnResult> {
  const { decision, keywordFallback } = intent;

  // Nhánh 1. Đã có câu trả lời, ví dụ lời chào hoặc câu hỏi thêm về ngân sách.
  if (decision.reply) return { reply: decision.reply };

  // Các công cụ dùng tài khoản đã xác thực của người hỏi.
  const session = new ToolSession(turn.userId, turn.provider, turn.signal);

  // Nhánh 2. Backend trực tiếp tìm tin, xem chi tiết hoặc tìm món rẻ hơn.
  if (decision.cheaper || decision.search || decision.details) {
    await executeShopping(decision, session, turn.emit, turn.signal);
    if (keywordFallback || session.keywordFallback) {
      session.reply.text = `${KEYWORD_SEARCH_NOTICE}\n${session.reply.text}`.slice(0, 8000);
    }
    return { reply: session.reply };
  }

  // Nhánh 3. Gemini chọn công cụ. Xếp 10 lượt gần nhất theo thứ tự cũ đến mới.
  const history = prepareHistory(await repository.recentTurns(turn.conversationId));

  // Nếu đã biết ý định, chỉ cho phép dùng công cụ tương ứng.
  const scope = toolScope(decision.state.intent);
  const result = await runConversation({
    provider: turn.provider, message: turn.message, history,
    declarations, scope, signal: turn.signal, emit: turn.emit,
    execute: (name, args) => session.execute(name, args),
  });
  // Dấu hiệu từ chat-system.md dùng chung cách phản hồi với chat-extract.md.
  // Giữ ngữ cảnh trước khi đổi chủ đề và bỏ thẻ tin, nguồn hay lời gọi hàm của lượt bị từ chối.
  if (result.redirect) {
    const redirected = redirectDecision(previous, result.redirect);
    decision.state = redirected.state;
    return { reply: redirected.reply };
  }
  // Lịch sử gửi Gemini (contents) giữ mã nguồn, người dùng chỉ thấy số thứ tự.
  Object.assign(session.reply, citeSources(result.text, session.knowledge));
  return { reply: session.reply, contents: result.contents };
}

function toolScope(intent: ConversationState['intent']) {
  switch (intent) {
    case 'insights': return ['my_seller_insights'];
    case 'knowledge': return ['search_knowledge'];
    case 'quota': return ['my_quota'];
    default: return undefined; // runConversation tự xác định công cụ theo câu hỏi.
  }
}

async function saveConversation(turn: TurnContext, decision: Decision, result: TurnResult) {
  // Giữ cả trao đổi với công cụ nếu có. Các nhánh khác chỉ cần cặp hỏi và đáp.
  const contents: Content[] = result.contents ?? [
    { role: 'user', parts: [{ text: turn.message }] },
    { role: 'model', parts: [{ text: result.reply.text }] },
  ];
  return repository.finish(
    turn.conversationId, turn.lease, turn.requestId, turn.message,
    redactValue(result.reply), contents, decision.state,
  );
}

async function handleConversationError(conversationId: string, lease: string, error: unknown): Promise<never> {
  // Giữ ngữ cảnh cũ để người dùng thử lại và tránh gửi lỗi nội bộ cho app.
  await repository.release(conversationId, lease);
  if (error instanceof AppError) throw error;
  throw new AppError(503, 'AI_UNAVAILABLE', 'AI chưa thể trả lời lúc này. Vui lòng thử lại.');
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
