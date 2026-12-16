// tsc chỉ dịch .ts: chép nội dung prompt (src/features/ai/prompts/templates/*.md) sang dist vào thư mục templates của bản build
import { copyFileSync, mkdirSync, readdirSync } from 'node:fs';

const from = new URL('../src/features/ai/prompts/templates/', import.meta.url);
const to = new URL('../dist/features/ai/prompts/templates/', import.meta.url);
mkdirSync(to, { recursive: true });
for (const name of readdirSync(from).filter((file) => file.endsWith('.md'))) copyFileSync(new URL(name, from), new URL(name, to));
