import { AppError } from '../../../../common/errors/app-error.js';
import type { AiProvider, AssistantEvent, Content } from '../assistant.type.js';
import * as repository from '../repositories/assistant.repository.js';
import { configuredProvider } from './gemini.provider.js';
import { boundedHistory, runAssistant } from './orchestrator.js';
import { declarations, ToolSession } from './tools.service.js';
import { redact, redactValue } from '../../../../common/security/redaction.js';
import { localDecision, extractDecision, fallbackDecision } from './dialogue.service.js';
import { isProviderRateLimit, KEYWORD_SEARCH_NOTICE } from './rate-limit-fallback.js';
import { readState } from './conversation-state.js';
import { activeCategories } from '../repositories/dialogue.repository.js';
import { executeShopping } from './shopping-dialogue.service.js';
import type { AssistantReply } from '../assistant.type.js';
import { channel } from 'node:diagnostics_channel';
import { withAiContext } from '../../usage/ai-context.js';
import { recordUserRateLimit } from '../../usage/ai-usage.service.js';

const turnMetrics = channel('restore.ai.dialogue');

type SendOptions = { emit?: (event: AssistantEvent) => void; signal?: AbortSignal };

/** Một lượt hỏi trợ lý; mọi lần gọi Gemini bên trong được ghi vào tính năng "chat" của [userId] */
export function send(userId: string, id: string, requestId: string, message: string, provider?: AiProvider, options: SendOptions = {}) {
  return withAiContext({ feature: 'chat', userId }, () => sendTurn(userId, id, requestId, message, provider, options));
}

async function sendTurn(userId: string, id: string, requestId: string, message: string, provider: AiProvider | undefined, options: SendOptions) {
  const startedAt = performance.now();
  let extractionCalls = 0;
  message = redact(message);
  let started: Awaited<ReturnType<typeof repository.begin>>;
  try {
    started = await repository.begin(userId, id, requestId, message);
  } catch (error) {
    if (error instanceof AppError && error.code === 'AI_RATE_LIMIT') recordUserRateLimit('chat', userId);
    throw error;
  }
  if (started.cached) return redactValue(started.cached);
  const lease = started.lease!;
  try {
    const signal = AbortSignal.any([AbortSignal.timeout(60_000), ...(options.signal ? [options.signal] : [])]);
    signal.throwIfAborted();
    const previous = readState(started.state);
    let decision = localDecision(previous, message);
    let keywordFallback = false;
    if (!decision) {
      provider ??= configuredProvider();
      options.emit?.({ type: 'status', stage: 'thinking' });
      extractionCalls = provider.extractNeeds ? 1 : 0;
      try {
        decision = await extractDecision(previous, message, provider, provider.extractNeeds ? await activeCategories() : [], signal);
      } catch (error) {
        // Gemini 429 khi phân tích câu hỏi mua sắm: tự tách tên sản phẩm / ngân sách rồi vẫn tìm tin
        const fallback = isProviderRateLimit(error) ? fallbackDecision(previous, message) : undefined;
        if (!fallback) throw error;
        decision = fallback;
        keywordFallback = true;
      }
    }
    const commit = async (reply: AssistantReply, contents: Content[] = [
      { role: 'user', parts: [{ text: message }] }, { role: 'model', parts: [{ text: reply.text }] },
    ]) => {
      signal.throwIfAborted();
      const saved = await repository.finish(id, lease, requestId, message, redactValue(reply), contents, undefined, decision!.state);
      turnMetrics.publish({ outcome: 'completed', elapsedMs: Math.round(performance.now() - startedAt), extractionCalls, intent: decision!.state.intent, unclearCount: decision!.state.unclearCount, pending: decision!.state.pending, resultCount: reply.listings.length });
      return saved;
    };
    if (decision.reply) return await commit(decision.reply);
    provider ??= configuredProvider();
    const session = new ToolSession(userId, provider, signal);
    if (decision.cheaper || decision.search || decision.details) {
      await executeShopping(decision, session, options.emit, signal);
      if (keywordFallback || session.keywordFallback) session.reply.text = `${KEYWORD_SEARCH_NOTICE}\n${session.reply.text}`.slice(0, 8000);
      return await commit(session.reply);
    }
    const history = redactValue(boundedHistory((await repository.recentTurns(id)).reverse().map((turn) => turn.contents as unknown as Content[])));
    const scope = decision.state.intent === 'insights' ? ['my_seller_insights'] : decision.state.intent === 'knowledge' ? ['search_knowledge'] : decision.state.intent === 'quota' ? ['my_quota'] : undefined;
    const result = await runAssistant(provider, history, message, declarations, (name, args) => session.execute(name, args), signal, options.emit, scope);
    session.reply.text = result.text;
    return await commit(session.reply, result.contents);
  } catch (error) {
    turnMetrics.publish({ outcome: 'error', elapsedMs: Math.round(performance.now() - startedAt), extractionCalls });
    await repository.release(id, lease);
    if (error instanceof AppError) throw error;
    throw new AppError(503, 'AI_UNAVAILABLE', 'AI chưa thể trả lời lúc này. Vui lòng thử lại.');
  }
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
