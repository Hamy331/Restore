import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

/*
 * Prompt gửi Gemini nằm trong backend/prompts/<id>.md, không viết cứng trong code. Mỗi file có phần đầu:
 *   ---
 *   id: listing-review
 *   version: 2
 *   description: ...
 *   ---
 *   <nội dung prompt>
 * Sửa nội dung thì tăng version: AiCall.promptVersion ghi "<id>@v<version>" cho từng lượt gọi, lịch sử sửa nằm trong Git.
 * Đọc hết một lần lúc nạp module: thiếu file hoặc sai định dạng thì backend dừng ngay khi khởi động.
 */

export const PROMPT_IDS = ['assistant-system', 'assistant-extract', 'assistant-verify', 'listing-compose', 'listing-review'] as const;
export type PromptId = (typeof PROMPT_IDS)[number];

export type Prompt = {
  id: PromptId;
  version: number;
  /** "<id>@v<version>", ghi vào AiCall.promptVersion */
  ref: string;
  text: string;
};

/** backend/prompts: cùng độ sâu từ src/modules/ai/prompts và dist/modules/ai/prompts */
const PROMPT_DIR = fileURLToPath(new URL('../../../../prompts/', import.meta.url));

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

/** Prompt [id] đã nạp */
export const prompt = (id: PromptId): Prompt => prompts.get(id)!;
