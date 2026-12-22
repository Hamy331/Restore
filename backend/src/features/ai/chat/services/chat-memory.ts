import type { Content } from '../../shared/ai.type.js';
import { z } from 'zod';
import { slotsSchema, type Extraction } from '../../shared/extraction.schema.js';

const stateSchema = z.object({
  version: z.literal(1), intent: z.enum(['shopping', 'knowledge', 'quota', 'insights']).nullable(),
  slots: slotsSchema, pending: z.enum(['query', 'budget']).nullable(),
  results: z.array(z.string().min(1).max(100)).max(5),
  selected: z.array(z.string().min(1).max(100)).max(3),
  unclearCount: z.number().int().min(0).max(3),
}).strict();
export type ConversationState = z.infer<typeof stateSchema>;
export function emptyState(): ConversationState {
  return { version: 1, intent: null, slots: {}, pending: null, results: [], selected: [], unclearCount: 0 };
}
export function readState(input: unknown): ConversationState {
  const parsed = stateSchema.safeParse(input);
  return parsed.success ? parsed.data : emptyState();
}
/** Cập nhật điều kiện mua sắm. Thiếu trường thì giữ nguyên, null thì bỏ điều kiện đó. */
export function applyExtraction(previous: ConversationState, change: Extraction): ConversationState {
  const state = structuredClone(previous);
  if (change.intent === 'greeting' || change.intent === 'unclear' || change.intent === 'offscope') return state;
  state.intent = change.intent;
  state.unclearCount = 0;
  if (change.intent !== 'shopping') { state.pending = null; return state; }
  if (change.newSearch || (change.slots.categoryId && previous.slots.categoryId && change.slots.categoryId !== previous.slots.categoryId)) {
    state.slots = {}; state.results = []; state.selected = [];
  }
  // Đổi tên sản phẩm mà không nói loại: bỏ danh mục con cũ để không lọc nhầm loại hàng trước
  if (change.slots.query && change.slots.subcategoryId === undefined && change.slots.query !== previous.slots.query) delete state.slots.subcategoryId;
  state.slots = { ...state.slots, ...change.slots, ...(change.slots.attributes ? { attributes: { ...state.slots.attributes, ...change.slots.attributes } } : {}) };
  state.pending = null;
  return state;
}

/** DB trả tối đa 10 lượt mới nhất trước. Gemini cần thứ tự từ cũ đến mới. */
export function prepareHistory(rows: { contents: unknown }[]): Content[] {
  const turns = [...rows].reverse().map(row => row.contents as Content[]);
  return boundedHistory(turns);
}

// Giữ trọn từng lượt để lời gọi công cụ luôn đi kèm kết quả, tối đa 24.000 ký tự JSON.
export function boundedHistory(turns: Content[][]): Content[] {
  const selected: Content[][] = [];
  let size = 0;
  for (const turn of [...turns].reverse()) {
    const length = JSON.stringify(turn).length;
    if (size + length > 24_000) break;
    selected.unshift(turn);
    size += length;
  }
  return selected.flat();
}
