import { randomUUID } from 'node:crypto';
import { AppError } from '../../../common/errors/app-error.js';
import { prisma } from '../../../lib/prisma.js';
import { currentAiContext, type AiFeature } from './ai-context.js';
import { aiSettings, type AiPrices } from './ai-config.service.js';

/** Loại lệnh gọi Gemini; "none" là lượt bị chặn trước khi gọi (VD người dùng chạm giới hạn) */
export type AiOperation = 'generate' | 'extract' | 'verify' | 'vision' | 'embed' | 'none';
export type AiCallStatus = 'OK' | 'BLOCKED' | 'PROVIDER_RATE_LIMIT' | 'USER_RATE_LIMIT' | 'TIMEOUT' | 'ERROR';

export type TokenUsage = { inputTokens: number; outputTokens: number; thoughtTokens: number; estimated: boolean };

export type AiCallEntry = TokenUsage & {
  operation: AiOperation; model: string; images: number; latencyMs: number; status: AiCallStatus;
  /** "<id>@v<version>" của prompt đã gửi (modules/ai/prompts); embedding không có prompt thì null */
  promptVersion?: string | null;
  /** Tên các tool AI yêu cầu gọi trong câu trả lời (chỉ trợ lý) */
  tools?: string[];
  /** Không truyền thì lấy theo ngữ cảnh (withAiContext) */
  feature?: AiFeature; userId?: string | null;
};

/** Nơi ghi một lượt gọi; GeminiProvider nhận qua constructor để test thay bằng hàm giả */
export type AiCallRecorder = (entry: AiCallEntry) => void;

export const NO_USAGE: TokenUsage = { inputTokens: 0, outputTokens: 0, thoughtTokens: 0, estimated: false };

const count = (value: unknown) => (typeof value === 'number' && Number.isFinite(value) && value > 0 ? Math.round(value) : 0);

/** Số token Gemini trả trong usageMetadata; không có thì undefined */
export function usageFrom(data: unknown): TokenUsage | undefined {
  const usage = (data as { usageMetadata?: Record<string, unknown> } | null)?.usageMetadata;
  if (!usage || typeof usage !== 'object') return undefined;
  return {
    inputTokens: count(usage.promptTokenCount),
    outputTokens: count(usage.candidatesTokenCount),
    thoughtTokens: count(usage.thoughtsTokenCount),
    estimated: false,
  };
}

/** Duyệt mọi giá trị trong nội dung gửi Gemini (không đệ quy quá sâu) */
function walk(value: unknown, visit: (key: string, value: unknown) => void, depth = 0) {
  if (depth > 12 || !value || typeof value !== 'object') return;
  for (const [key, child] of Object.entries(value)) {
    visit(key, child);
    walk(child, visit, depth + 1);
  }
}

/** Ước lượng token khi Gemini không trả (embedding): khoảng 4 ký tự một token */
export function estimatedInput(body: unknown): TokenUsage {
  let chars = 0;
  walk(body, (key, value) => { if (key === 'text' && typeof value === 'string') chars += value.length; });
  return { ...NO_USAGE, inputTokens: Math.ceil(chars / 4), estimated: true };
}

/** Tên tool trong các phần functionCall của câu trả lời, theo thứ tự, không trùng */
export function toolNames(data: unknown): string[] {
  const names = new Set<string>();
  walk(data, (key, value) => {
    const name = key === 'functionCall' ? (value as { name?: unknown } | null)?.name : undefined;
    if (typeof name === 'string' && name) names.add(name.slice(0, 64));
  });
  return [...names].slice(0, 10);
}

/** Số ảnh gửi kèm (phần inlineData) */
export function imageCount(body: unknown): number {
  let images = 0;
  walk(body, (key) => { if (key === 'inlineData') images++; });
  return images;
}

/** Chi phí USD theo bảng giá (token suy nghĩ tính giá như token trả về); model chưa có giá thì 0 */
export function costUsd(prices: AiPrices, model: string, usage: TokenUsage): number {
  const price = prices[model];
  if (!price) return 0;
  return (usage.inputTokens * price.input + (usage.outputTokens + usage.thoughtTokens) * price.output) / 1_000_000;
}

/** Kết quả của một lượt gọi lỗi */
export function failureStatus(error: unknown, signal?: AbortSignal): AiCallStatus {
  if (error instanceof AppError && error.code === 'AI_PROVIDER_RATE_LIMIT') return 'PROVIDER_RATE_LIMIT';
  const name = (error as { name?: string } | null)?.name;
  if (signal?.aborted || name === 'AbortError' || name === 'TimeoutError') return 'TIMEOUT';
  return 'ERROR';
}

/**
 * Ghi một lượt gọi vào AiCall. Chạy nền: lỗi ghi chỉ log mã lỗi, không bao giờ làm hỏng yêu cầu của người dùng.
 * Chỉ lưu số liệu, không lưu nội dung gửi đi hay câu trả lời.
 */
export const recordAiCall: AiCallRecorder = (entry) => {
  const context = currentAiContext();
  const feature = entry.feature ?? context.feature;
  const userId = entry.userId === undefined ? context.userId ?? null : entry.userId;
  // Mã định sẵn chỉ dùng cho lượt gọi đầu tiên trong ngữ cảnh
  const id = context.callId && !context.recorded ? context.callId : randomUUID();
  const recorded = (async () => {
    const { prices } = await aiSettings();
    await prisma.aiCall.create({ data: {
      id, feature, operation: entry.operation, model: entry.model.slice(0, 100), userId,
      inputTokens: entry.inputTokens, outputTokens: entry.outputTokens, thoughtTokens: entry.thoughtTokens,
      estimated: entry.estimated, images: entry.images, latencyMs: Math.max(0, Math.round(entry.latencyMs)),
      status: entry.status, costUsd: costUsd(prices, entry.model, entry),
      promptVersion: entry.promptVersion?.slice(0, 80) ?? null, tools: entry.tools ?? [], applied: feature === 'compose' && entry.status === 'OK' ? false : null,
    } });
    return true;
  })().catch(() => {
    console.warn('[ai:usage]', 'RECORD_FAILED');
    return false;
  });
  if (id === context.callId) context.recorded = recorded;
};

/** Kết quả của một lượt AI soạn tin, lưu cho trang thống kê của admin */
export type ComposeOutcome = 'MATCH' | 'MISMATCH' | 'PROHIBITED';

/**
 * Ghi thêm kết quả soạn tin vào dòng AiCall của ngữ cảnh hiện tại, sau khi dòng đó ghi xong.
 * Chạy nền như recordAiCall; ngữ cảnh chưa ghi lượt gọi nào thì bỏ qua.
 */
export function annotateCompose(outcome: ComposeOutcome, filledFields: number) {
  const { callId, recorded } = currentAiContext();
  if (!callId || !recorded) return;
  void recorded
    .then(async (ok) => { if (ok) await prisma.aiCall.update({ where: { id: callId }, data: { outcome, filledFields } }); })
    .catch(() => console.warn('[ai:usage]', 'ANNOTATE_FAILED'));
}

/**
 * Người bán bấm "Dùng" gợi ý của lượt soạn [composeId]; chỉ đánh dấu lượt soạn thành công của chính họ.
 * 404 AI_COMPOSE_NOT_FOUND khi không có lượt soạn đó.
 */
export async function markComposeApplied(userId: string, composeId: string) {
  const { count } = await prisma.aiCall.updateMany({
    where: { id: composeId, userId, feature: 'compose', status: 'OK' }, data: { applied: true },
  });
  if (!count) throw new AppError(404, 'AI_COMPOSE_NOT_FOUND', 'Không tìm thấy lượt soạn tin này.');
}

/** Ghi lượt bị chặn vì người dùng gọi quá nhiều (không gọi Gemini, 0 token) */
export function recordUserRateLimit(feature: AiFeature, userId: string | null | undefined, recorder: AiCallRecorder = recordAiCall) {
  recorder({ ...NO_USAGE, feature, userId: userId ?? null, operation: 'none', model: '', images: 0, latencyMs: 0, status: 'USER_RATE_LIMIT' });
}
