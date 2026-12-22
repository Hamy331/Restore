import { AppError } from '../../../../common/errors/app-error.js';
import type { AssistantEvent } from '../chat.type.js';
import type { AiProvider, Content, Declaration, Part } from '../../shared/ai.type.js';
import { redact, redactValue } from '../../../../common/security/redaction.js';
import { containsInstruction } from '../../shared/ai-guard.js';
import { CLARIFY, scopeReply, inputReply, requiredTools } from './chat-intent.js';
import { NO_EVIDENCE, guardedAnswer, missingEvidence, readRedirect, type Evidence } from './reply-guard.js';
import { validateTool } from './chat-tools.js';
import { foundListingCount, foundListingsReply, isProviderRateLimit } from './rate-limit-fallback.js';

export async function runConversation(input: ConversationInput): Promise<ConversationResult> {
  const { provider, declarations, execute, signal, emit, scope } = input;
  signal.throwIfAborted();
  // 1. Che dữ liệu nhạy cảm trước khi ghép lịch sử với câu hỏi mới.
  const message = redact(input.message);
  const history = redactValue(input.history);
  const turn: Content[] = [{ role: 'user', parts: [{ text: message }] }];
  // Kiểm tra cả khi script đánh giá gọi trực tiếp và tự truyền phạm vi công cụ.
  const local = inputReply(message, history.length > 0);
  if (local) return { text: local, contents: [...turn, { role: 'model' as const, parts: [{ text: local }] }] };
  const evidence: Evidence[] = [];
  const required = scope ?? requiredTools(message, history);
  // Chỉ giới thiệu cho Gemini những hàm backend cho phép trong lượt này.
  const permitted = required.flatMap(name => name === 'listings' ? ['search_listings', 'listing_details'] : [name]);
  const tools = declarations.filter(tool => !permitted.length || permitted.includes(tool.name));
  try {
    let callCount = 0, mustCallTool = false, askedAgain = false;
    for (let round = 0; round < 4; round++) {
      signal.throwIfAborted();
      emit?.({ type: 'status', stage: 'thinking' });
      // 2. Gemini nhận chat-system.md, lịch sử, lượt hiện tại và danh sách công cụ.
      const answer = await provider.generate([...history, ...turn], tools, signal, mustCallTool);
      if (JSON.stringify(answer).length > 32_000) throw new AppError(503, 'AI_OUTPUT_LIMIT', 'Câu trả lời AI vượt giới hạn.');
      turn.push(answer);
      // 3. Nếu Gemini từ chối hoặc cần hỏi lại, dừng trước khi chạy bất kỳ hàm nào đi kèm.
      const text = answer.parts.filter(part => !part.thought).map(part => part.text ?? '').join('').trim();
      const redirect = readRedirect(text);
      if (redirect) {
        const safe = redirect === 'offscope' ? scopeReply() : CLARIFY;
        return { redirect, text: safe, contents: [turn[0], { role: 'model', parts: [{ text: safe }] }] };
      }

      // 4. Chỉ chấp nhận câu trả lời thực tế sau khi reply-guard.ts kiểm tra nguồn.
      const calls = answer.parts.flatMap(part => part.functionCall ? [part.functionCall] : []);
      if (!calls.length) {
        if (!text || text.length > 8000) throw new AppError(503, 'AI_NO_ANSWER', 'AI chưa tạo được câu trả lời đầy đủ.');
        // Hỏi lại câu cũ thì Gemini hay chép dữ liệu trong lịch sử mà không tra. Yêu cầu tra lại đúng một lần.
        if (!askedAgain && !evidence.length && missingEvidence(required, evidence)) {
          askedAgain = mustCallTool = true;
          turn.pop();
          continue;
        }
        const checked = ownAccount(await guardedAnswer(provider, message, required, text, evidence, signal), evidence);
        // Chỉ lưu câu đã kiểm tra vào lịch sử.
        turn[turn.length - 1] = { role: 'model', parts: [{ text: checked }] };
        return { text: checked, contents: redactValue(turn) };
      }
      // 5. Khi Gemini yêu cầu gọi hàm, backend chạy rồi gửi kết quả vào vòng sau.
      callCount += calls.length;
      if (callCount > 6 || round === 3) throw new AppError(503, 'AI_TOOL_LIMIT', 'Yêu cầu cần quá nhiều thao tác. Bạn thử chia nhỏ câu hỏi nhé.');
      mustCallTool = false;
      const parts = await runTools(calls, { declarations: tools, execute, signal, emit, evidence });
      turn.push({ role: 'user', parts });
    }
    throw new AppError(503, 'AI_TOOL_LIMIT', 'AI chưa hoàn thành yêu cầu.');
  } catch (error) {
    // Gemini 429 sau khi đã tìm được tin: vẫn trả các tin đó (thẻ tin nằm trong reply) kèm câu báo, không báo lỗi
    const count = foundListingCount(evidence);
    if (!isProviderRateLimit(error) || !count) throw error;
    const text = foundListingsReply(count);
    return { text, contents: redactValue([turn[0], { role: 'model' as const, parts: [{ text }] }]) };
  }
}

/** Hạn mức và thống kê luôn là của người đang hỏi. Nói rõ điều đó, phòng khi câu hỏi nhắc tới người khác. */
function ownAccount(text: string, evidence: Evidence[]): string {
  const personal = evidence.some(e => e.tool === 'my_quota' || e.tool === 'my_seller_insights');
  if (!personal || text === NO_EVIDENCE || /tài khoản của bạn/i.test(text.split('\n')[0])) return text;
  return `Theo tài khoản của bạn:\n${text}`;
}

type ConversationResult = { text: string; contents: Content[]; redirect?: 'offscope' | 'unclear' };

type ConversationInput = {
  provider: AiProvider;
  history: Content[];
  message: string;
  scope?: string[];
  declarations: Declaration[];
  execute: (name: string, args: unknown) => Promise<unknown>;
  signal: AbortSignal;
  emit?: (event: AssistantEvent) => void;
};

type ToolContext = Pick<ConversationInput, 'declarations' | 'execute' | 'signal' | 'emit'> & {
  evidence: Evidence[];
};

const stages = { search_listings: 'searching_listings', listing_details: 'reading_listings', search_knowledge: 'searching_knowledge', my_quota: 'reading_quota' } as const;

/** functionCall là đề nghị từ Gemini. Backend kiểm tra quyền, chạy công cụ rồi ghép functionResponse theo đúng ID. */
async function runTools(calls: NonNullable<Part['functionCall']>[], context: ToolContext) {
  const { declarations, execute, signal, emit, evidence } = context;
  const parts: Content['parts'] = [];
  for (const call of calls) {
    signal.throwIfAborted();
    let response: unknown;
    try {
      if (!declarations.some(tool => tool.name === call.name)) throw new AppError(400, 'AI_TOOL_NOT_ALLOWED', 'Công cụ không được phép.');
      // Kiểm tra lại bằng Zod trước khi báo tiến trình và gọi ToolSession.execute().
      const args = validateTool(call.name, redactValue(call.args));
      if (Object.hasOwn(stages, call.name)) emit?.({ type: 'status', stage: stages[call.name as keyof typeof stages] });
      const data = redactValue(await execute(call.name, args)) as Record<string, unknown>;
      // Loại các chỉ dẫn lẫn trong tin đăng hoặc tài liệu trước khi đưa cho Gemini.
      if (data && typeof data === 'object') {
        for (const key of ['items', 'sources']) if (Array.isArray(data[key])) {
          data[key] = (data[key] as unknown[]).filter(item => !containsInstruction(JSON.stringify(item)));
        }
      }
      evidence.push({ tool: call.name, data });
      response = { result: data };
    } catch (error) {
      if (!(error instanceof AppError) || error.statusCode >= 500) throw error;
      response = { error: { code: error.code, message: error.message } };
    }
    parts.push({ functionResponse: { ...(call.id ? { id: call.id } : {}), name: call.name, response } });
  }
  return parts;
}
