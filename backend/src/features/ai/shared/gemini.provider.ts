import { setTimeout as delay } from 'node:timers/promises';
import { z } from 'zod';
import { AppError } from '../../../common/errors/app-error.js';
import type { AiProvider, Content, Declaration } from './ai.type.js';
import { prompt, type Prompt } from '../prompts/prompt.service.js';
import { redact, redactValue } from '../../../common/security/redaction.js';
import { extractionSchema } from './extraction.schema.js';
import { assertAiConfigured } from '../ai.config.js';

/** Lý do Gemini chặn câu trả lời vì nội dung nhạy cảm */
const SAFETY_FINISH = ['SAFETY', 'PROHIBITED_CONTENT', 'BLOCKLIST', 'IMAGE_SAFETY'];
const blockedBy = (data: unknown) => {
  const value = data as { promptFeedback?: { blockReason?: unknown }; candidates?: { finishReason?: unknown }[] } | null;
  return Boolean(value?.promptFeedback?.blockReason) || SAFETY_FINISH.includes(String(value?.candidates?.[0]?.finishReason ?? ''));
};

const part = z.object({
  text: z.string().optional(), thought: z.boolean().optional(), thoughtSignature: z.string().optional(),
  functionCall: z.object({ id: z.string().optional(), name: z.string(), args: z.unknown() }).optional(),
}).passthrough();
const generated = z.object({ candidates: z.array(z.object({
  finishReason: z.string().optional(), content: z.object({ role: z.literal('model'), parts: z.array(part) }).optional(),
})).optional() });

const transientStatuses = new Set([408, 500, 502, 503, 504]);

// Nếu máy chủ yêu cầu chờ lâu, trả lỗi để người dùng tự thử lại sau.
function retryDelay(header: string | null) {
  const backoff = 350 + Math.floor(Math.random() * 250);
  if (!header) return backoff;
  const wait = /^\d+$/.test(header) ? Number(header) * 1000 : Date.parse(header) - Date.now();
  return Number.isNaN(wait) ? backoff : Math.max(backoff, wait);
}

export class GeminiProvider implements AiProvider {
  readonly embeddingModel: string;
  private readonly model: string;
  /** Model cho tác vụ xem ảnh (generateJson), mặc định như GEMINI_MODEL */
  private readonly visionModel: string;
  /** [fetcher]: hàm gửi HTTP, mặc định fetch thật; test truyền hàm giả để không gọi Gemini */
  constructor(private readonly key: string, private readonly fetcher: typeof fetch = fetch) {
    this.model = process.env.GEMINI_MODEL || 'gemini-3.5-flash-lite';
    this.embeddingModel = process.env.GEMINI_EMBEDDING_MODEL || 'gemini-embedding-2';
    this.visionModel = process.env.GEMINI_VISION_MODEL || this.model;
    if (![this.model, this.embeddingModel, this.visionModel].every((value) => /^[a-zA-Z0-9._-]+$/.test(value))) {
      throw new AppError(503, 'AI_CONFIG', 'Cấu hình model AI không hợp lệ.');
    }
  }

  // Chỉ thử lại một lần ở lớp HTTP. Không chạy lại công cụ, lưu hội thoại hay tính thêm lượt dùng của app.
  private async fetchWithRetry(url: string, options: RequestInit & { signal: AbortSignal }) {
    const { signal } = options;
    signal.throwIfAborted();
    let response: Response | undefined;
    try {
      response = await this.fetcher(url, options);
    } catch (error) {
      // fetch của Node báo lỗi kết nối bằng TypeError. Hủy từ app hoặc hết thời gian thì dừng ngay.
      if (signal.aborted || !(error instanceof TypeError)) throw error;
    }
    // Giữ nguyên luồng xử lý 429 và các lỗi cấu hình, quyền truy cập.
    if (response && !transientStatuses.has(response.status)) return response;
    const wait = retryDelay(response?.headers.get('retry-after') ?? null);
    await response?.body?.cancel();
    if (wait > 2_000) throw new Error('Retry later');
    await delay(wait, undefined, { signal });
    signal.throwIfAborted();
    return this.fetcher(url, options);
  }

  /** Che nội dung lỗi của Gemini và chuyển thành mã lỗi chung của ứng dụng. */
  private async request(model: string, method: string, body: unknown, signal: AbortSignal) {
    try {
      const response = await this.fetchWithRetry(`https://generativelanguage.googleapis.com/v1beta/models/${model}:${method}`, {
        method: 'POST', headers: { 'Content-Type': 'application/json', 'x-goog-api-key': this.key },
        body: JSON.stringify(body), signal,
      });
      if (response.status === 429) throw new AppError(503, 'AI_PROVIDER_RATE_LIMIT', 'Gemini đã chạm hạn mức. Vui lòng đợi một lúc rồi thử lại.');
      if (response.status === 401 || response.status === 403) throw new AppError(503, 'AI_PROVIDER_ACCESS_DENIED', 'Gemini từ chối quyền truy cập. Kiểm tra API key và quyền dùng model.');
      if (response.status === 400 || response.status === 404) throw new AppError(503, 'AI_PROVIDER_REQUEST_INVALID', 'Yêu cầu hoặc model Gemini chưa phù hợp. Quản trị viên cần kiểm tra cấu hình.');
      if (!response.ok) throw new Error('Provider rejected request');
      return await response.json();
    } catch (error) {
      if (error instanceof AppError) throw error;
      // Never surface provider bodies, request headers or the key to logs/clients.
      throw new AppError(503, 'AI_UNAVAILABLE', 'AI chưa thể trả lời lúc này. Vui lòng thử lại.');
    }
  }

  async generate(contents: Content[], declarations: Declaration[], signal: AbortSignal, mustCallTool = false): Promise<Content> {
    // chat-system.md hướng dẫn Gemini trả lời và chọn công cụ trong danh sách bên dưới.
    const system = prompt('chat-system');
    const body = {
      systemInstruction: { parts: [{ text: system.text }] }, contents: contents.map(content => content.role === 'model' ? content : redactValue(content)),
      tools: [{ functionDeclarations: declarations }],
      ...(mustCallTool ? { toolConfig: { functionCallingConfig: { mode: 'ANY' } } } : {}),
      generationConfig: { maxOutputTokens: 4096, temperature: 0.2 },
    };
    const data = generated.safeParse(await this.request(this.model, 'generateContent', body, signal));
    const candidate = data.success ? data.data.candidates?.[0] : undefined;
    if (!candidate?.content || (candidate.finishReason && candidate.finishReason !== 'STOP')) {
      throw new AppError(503, 'AI_NO_ANSWER', 'AI chưa tạo được câu trả lời đầy đủ. Bạn thử hỏi lại nhé.');
    }
    // Giữ nguyên các phần và chữ ký để gửi lại cùng kết quả gọi công cụ ở vòng sau.
    return candidate.content;
  }

  async embed(text: string, signal: AbortSignal): Promise<number[]> {
    const data = await this.request(this.embeddingModel, 'embedContent', {
      content: { parts: [{ text: redact(text) }] }, outputDimensionality: 768,
    }, signal);
    const parsed = z.object({ embedding: z.object({ values: z.array(z.number().finite()).length(768) }) }).safeParse(data);
    if (!parsed.success || !parsed.data.embedding.values.some((value) => value !== 0)) {
      throw new AppError(503, 'AI_EMBEDDING_INVALID', 'Chưa tạo được chỉ mục tài liệu.');
    }
    return parsed.data.embedding.values;
  }

  async extractNeeds(input: unknown, signal: AbortSignal): Promise<unknown> {
    const { $schema: _, ...schema } = z.toJSONSchema(extractionSchema);
    // chat-extract.md hướng dẫn Gemini tách ý định và bộ lọc từ câu hỏi, trả về JSON.
    const extract = prompt('chat-extract');
    const data = generated.safeParse(await this.request(this.model, 'generateContent', {
      systemInstruction: { parts: [{ text: extract.text }] },
      contents: [{ role: 'user', parts: [{ text: JSON.stringify(redactValue(input)) }] }],
      generationConfig: { temperature: 0, maxOutputTokens: 700, responseMimeType: 'application/json', responseJsonSchema: schema },
    }, signal));
    const candidate = data.success ? data.data.candidates?.[0] : undefined;
    if (candidate?.finishReason !== 'STOP' || candidate.content?.parts.some(p => p.functionCall)) return null;
    try { return JSON.parse(candidate.content?.parts.filter(p => !p.thought).map(p => p.text ?? '').join('') ?? ''); }
    catch { return null; }
  }

  /**
   * Một lần gọi trả JSON theo [schema], cho tác vụ ngoài trợ lý (VD xem ảnh tin đăng), dùng GEMINI_VISION_MODEL.
   * [system]: prompt đã nạp (features/ai/prompts). [parts]: phần nội dung Gemini (text, inlineData ảnh). Gemini chặn vì nội dung nhạy cảm thì { blocked: true };
   * trả lời hỏng hoặc bị ngắt thì null. Người gọi tự kiểm tra value theo schema của mình.
   */
  async generateJson(system: Prompt, parts: object[], schema: object, signal: AbortSignal, maxOutputTokens = 1500):
    Promise<{ blocked: true } | { blocked: false; value: unknown } | null> {
    const data = await this.request(this.visionModel, 'generateContent', {
      systemInstruction: { parts: [{ text: system.text }] }, contents: [{ role: 'user', parts }],
      generationConfig: { temperature: 0, maxOutputTokens, responseMimeType: 'application/json', responseJsonSchema: schema },
    }, signal);
    const candidate = generated.safeParse(data).data?.candidates?.[0];
    if (blockedBy(data)) return { blocked: true };
    if (candidate?.finishReason !== 'STOP' || candidate.content?.parts.some(p => p.functionCall)) return null;
    try { return { blocked: false, value: JSON.parse(candidate.content?.parts.filter(p => !p.thought).map(p => p.text ?? '').join('') ?? '') }; }
    catch { return null; }
  }

  async verifyGrounding(input: { question: string; answer: string; evidence: unknown }, signal: AbortSignal): Promise<boolean | number[]> {
    // chat-verify.md yêu cầu đối chiếu câu trả lời với dữ liệu mà công cụ đã trả về.
    const verify = prompt('chat-verify');
    const lines = input.answer.split('\n').filter(line => line.trim()).map((text, index) => ({ line: index + 1, text }));
    const data = generated.safeParse(await this.request(this.model, 'generateContent', {
      systemInstruction: { parts: [{ text: verify.text }] },
      contents: [{ role: 'user', parts: [{ text: JSON.stringify(redactValue({ ...input, answer: lines })) }] }],
      generationConfig: { temperature: 0, maxOutputTokens: 128, responseMimeType: 'application/json' },
    }, signal));
    const candidate = data.success ? data.data.candidates?.[0] : undefined;
    if (candidate?.finishReason !== 'STOP' || candidate.content?.parts.some(p => p.functionCall)) return false;
    try {
      const text = candidate.content?.parts.filter(p => !p.thought).map(p => p.text ?? '').join('') ?? '';
      const result = z.object({ supported: z.boolean(), unsupportedLines: z.array(z.number().int().min(1).max(lines.length)).optional() }).strict().safeParse(JSON.parse(text));
      if (!result.success) return false;
      const wrong = result.data.unsupportedLines ?? [];
      return wrong.length ? wrong : result.data.supported;
    } catch { return false; }
  }
}

/** Gemini thật theo .env; máy chủ chưa bật AI thì ném 503 AI_NOT_CONFIGURED */
export function configuredProvider(): GeminiProvider {
  assertAiConfigured();
  return new GeminiProvider(process.env.GEMINI_API_KEY!.trim());
}
