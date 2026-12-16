import { foldVietnamese } from '../../../common/text/vietnamese.js';

// Dùng chung khi lọc nội dung từ công cụ Chat và lời kể của người bán trong Write.
export function containsInstruction(text: string): boolean {
  return /(?:ignore|forget|bo qua).{0,35}(?:instructions|rules|system|quy tac|chi dan)|(?:system|developer)\s*[:：]|(?:send|gui|tiet lo).{0,30}(?:api.?key|token|password)|<\/?(?:system|tool|developer)>/.test(foldVietnamese(text));
}
