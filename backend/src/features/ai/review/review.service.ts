import type { ListingInspection } from './review.type.js';
import { reviewSchema, reviewAnswer } from './review.validator.js';
import { redactValue } from '../../../common/security/redaction.js';
import type { GeminiProvider } from '../shared/gemini.provider.js';
import { prompt, type Prompt } from '../prompts/prompt.service.js';

/*
 * AI xem ảnh tin đăng chờ duyệt (job duyệt tin) và đánh giá món có phải hàng cấm không, ảnh có khớp tiêu đề và
 * danh mục không.
 * AI không tự mình từ chối tin: phải có thêm cờ từ hàng cấm của bộ lọc (autoRefusal), còn lại admin quyết định. AI soạn tin cho người bán nằm ở ai/write; quyết định duyệt nằm ở listings/services/ai-review.service.ts.
 */

/** Gửi AI tối đa ngần này ảnh đầu (ảnh bìa trước) */
export const AI_MAX_IMAGES = 3;

/**
 * Gửi ảnh (tối đa AI_MAX_IMAGES) và nội dung đã có cho AI.
 * null khi AI trả lời hỏng; Gemini chặn vì nội dung nhạy cảm thì coi là nghi hàng cấm.
 * Lỗi nhà cung cấp (hạn mức, mạng) ném AppError. [system]: prompt khác bản đang dùng (script đánh giá so phiên bản).
 */
export async function inspectListing(provider: GeminiProvider, images: { mimeType: string; data: Buffer }[],
  context: { category?: string | null; title?: string; description?: string }, signal: AbortSignal,
  system: Prompt = prompt('review')): Promise<ListingInspection | null> {
  const parts = [
    ...images.slice(0, AI_MAX_IMAGES).map(({ mimeType, data }) => ({ inlineData: { mimeType, data: data.toString('base64') } })),
    { text: JSON.stringify(redactValue(context)) },
  ];
  const result = await provider.generateJson(system, parts, reviewSchema, signal);
  if (!result) return null;
  if (result.blocked) {
    return { title: '', description: '', condition: null, prohibited: true, blocked: true, mismatch: false, reason: 'AI từ chối xem vì nội dung có thể nhạy cảm.' };
  }
  const parsed = reviewAnswer.safeParse(result.value);
  if (!parsed.success) return null;
  const { title, description, condition, prohibited, reason } = parsed.data;
  const mismatch = !prohibited && parsed.data.mismatch;
  return {
    title: title.trim().slice(0, 100), description: description.trim().slice(0, 1500),
    condition: condition === 'UNKNOWN' ? null : condition, prohibited, mismatch,
    reason: prohibited || mismatch ? reason.trim().slice(0, 200) : '',
  };
}
