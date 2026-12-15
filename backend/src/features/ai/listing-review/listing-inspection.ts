import { ListingCondition } from '@prisma/client';
import { z } from 'zod';
import { redactValue } from '../../../common/security/redaction.js';
import type { GeminiProvider } from '../assistant/services/gemini.provider.js';
import { prompt, type Prompt } from '../prompts/prompt.service.js';

/*
 * AI xem ảnh tin đăng chờ duyệt (job duyệt tin) và đánh giá món có phải hàng cấm không, ảnh có khớp tiêu đề và
 * danh mục không.
 * AI không tự mình từ chối tin: phải có thêm cờ từ hàng cấm của bộ lọc (autoRefusal), còn lại admin quyết định. AI soạn tin cho người bán nằm ở ai/listing-compose; quyết định duyệt nằm ở listings/services/ai-review.service.ts.
 */

/** Gửi AI tối đa ngần này ảnh đầu (ảnh bìa trước) */
export const AI_MAX_IMAGES = 3;

const CONDITIONS = [...Object.values(ListingCondition), 'UNKNOWN'] as const;


/** Schema Gemini (responseJsonSchema) */
const SCHEMA = {
  type: 'object',
  properties: {
    title: { type: 'string' },
    description: { type: 'string' },
    condition: { type: 'string', enum: CONDITIONS },
    prohibited: { type: 'boolean' },
    mismatch: { type: 'boolean' },
    reason: { type: 'string' },
  },
  required: ['title', 'description', 'condition', 'prohibited', 'mismatch', 'reason'],
};

const answer = z.object({
  title: z.string(), description: z.string(), condition: z.enum(CONDITIONS), prohibited: z.boolean(), mismatch: z.boolean().default(false), reason: z.string(),
});

export type ListingInspection = {
  title: string; description: string; condition: ListingCondition | null; prohibited: boolean;
  /** Ảnh rõ ràng là món khác tiêu đề, hoặc món rõ ràng không thuộc danh mục */
  mismatch: boolean; reason: string;
  /** Gemini chặn vì nội dung nhạy cảm nên chưa thật sự xem; prohibited lúc này chỉ là nghi */
  blocked?: boolean;
};

/**
 * Gửi ảnh (tối đa AI_MAX_IMAGES) và nội dung đã có cho AI.
 * null khi AI trả lời hỏng; Gemini chặn vì nội dung nhạy cảm thì coi là nghi hàng cấm.
 * Lỗi nhà cung cấp (hạn mức, mạng) ném AppError. [system]: prompt khác bản đang dùng (script đánh giá so phiên bản).
 */
export async function inspectListing(provider: GeminiProvider, images: { mimeType: string; data: Buffer }[],
  context: { category?: string | null; title?: string; description?: string }, signal: AbortSignal,
  system: Prompt = prompt('listing-review')): Promise<ListingInspection | null> {
  const parts = [
    ...images.slice(0, AI_MAX_IMAGES).map(({ mimeType, data }) => ({ inlineData: { mimeType, data: data.toString('base64') } })),
    { text: JSON.stringify(redactValue(context)) },
  ];
  const result = await provider.generateJson(system, parts, SCHEMA, signal);
  if (!result) return null;
  if (result.blocked) {
    return { title: '', description: '', condition: null, prohibited: true, blocked: true, mismatch: false, reason: 'AI từ chối xem vì nội dung có thể nhạy cảm.' };
  }
  const parsed = answer.safeParse(result.value);
  if (!parsed.success) return null;
  const { title, description, condition, prohibited, reason } = parsed.data;
  const mismatch = !prohibited && parsed.data.mismatch;
  return {
    title: title.trim().slice(0, 100), description: description.trim().slice(0, 1500),
    condition: condition === 'UNKNOWN' ? null : condition, prohibited, mismatch,
    reason: prohibited || mismatch ? reason.trim().slice(0, 200) : '',
  };
}
