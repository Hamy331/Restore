// tsc chỉ dịch .ts: chép nội dung prompt (src/modules/ai/prompts/*.md) sang dist cạnh prompt.service.js
import { copyFileSync, mkdirSync, readdirSync } from 'node:fs';

const from = new URL('../src/modules/ai/prompts/', import.meta.url);
const to = new URL('../dist/modules/ai/prompts/', import.meta.url);
mkdirSync(to, { recursive: true });
for (const name of readdirSync(from).filter((file) => file.endsWith('.md'))) copyFileSync(new URL(name, from), new URL(name, to));
