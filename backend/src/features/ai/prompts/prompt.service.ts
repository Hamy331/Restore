import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
// Khi backend khởi động, đọc và kiểm tra toàn bộ file Markdown trong templates/ một lần.
// Mỗi file có id, version và nội dung. Khi sửa nội dung, tăng version để so sánh kết quả đánh giá.

export const PROMPT_IDS = ['chat-system', 'chat-extract', 'chat-verify', 'write', 'review'] as const;
export type PromptId = (typeof PROMPT_IDS)[number];

export type Prompt = {
  id: PromptId;
  version: number;
  /** "<id>@v<version>", tên phiên bản prompt trong kết quả đánh giá */
  ref: string;
  text: string;
};

// Khi build, copy-prompts.mjs chép các file .md sang cùng cấu trúc thư mục trong dist.
const PROMPT_DIR = fileURLToPath(new URL('./templates/', import.meta.url));

/** Tách phần đầu và nội dung của một file prompt; sai định dạng thì ném lỗi kèm tên file */
export function parsePrompt(id: PromptId, source: string): Prompt {
  const match = /^---\n([\s\S]*?)\n---\n([\s\S]*)$/.exec(source.replace(/\r\n/g, '\n'));
  if (!match) throw new Error(`Prompt ${id}: thiếu phần đầu --- id / version ---`);
  const meta = Object.fromEntries(match[1].split('\n').map((line) => {
    const at = line.indexOf(':');
    return [line.slice(0, at).trim(), line.slice(at + 1).trim()];
  }));
  const version = Number(meta.version);
  const text = match[2].trim();
  if (meta.id !== id) throw new Error(`Prompt ${id}: id trong file là "${meta.id}"`);
  if (!Number.isInteger(version) || version < 1) throw new Error(`Prompt ${id}: version phải là số nguyên dương`);
  if (!text) throw new Error(`Prompt ${id}: nội dung rỗng`);
  return { id, version, ref: `${id}@v${version}`, text };
}

const prompts = new Map(PROMPT_IDS.map((id) => [id, parsePrompt(id, readFileSync(`${PROMPT_DIR}${id}.md`, 'utf8'))]));

// Mỗi yêu cầu chỉ tra cứu trong bộ nhớ.
export const prompt = (id: PromptId): Prompt => prompts.get(id)!;
