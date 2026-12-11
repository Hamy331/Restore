/**
 * Đánh giá AI duyệt tin (prompt listing-review) trên evals/listing-review/cases.json, gọi Gemini thật (tốn phí).
 * Không đọc hay ghi DB. Ví dụ so phiên bản prompt ở một commit cũ với bản hiện tại:
 *   AI_LIVE_EVAL=true npm run ai:review:eval -- git:<commit>
 *   AI_LIVE_EVAL=true npm run ai:review:eval
 * Mặc định dùng src/features/ai/prompts/listing-review.md. Kết quả in ra bảng và lưu evals/listing-review/results/v<version>.json.
 * AI_EVAL_INTERVAL_MS: khoảng nghỉ giữa hai lượt gọi (mặc định 4000) để không chạm hạn mức gói miễn phí.
 */
import 'dotenv/config';
import { execFileSync } from 'node:child_process';
import { readFileSync, writeFileSync } from 'node:fs';
import { setTimeout as delay } from 'node:timers/promises';
import { fileURLToPath } from 'node:url';
import { GeminiProvider } from '../src/features/ai/assistant/services/gemini.provider.js';
import { parsePrompt } from '../src/features/ai/prompts/prompt.service.js';
import type { AiCallEntry } from '../src/features/ai/usage/ai-usage.service.js';
import { inspectListing } from '../src/features/ai/listing-review/listing-inspection.js';
import { verdictOf, type AiVerdict } from '../src/features/listings/services/ai-review.service.js';

type Case = {
  id: string; kind: 'normal' | 'edge' | 'refuse'; image: string | null; category: string; title: string; description: string;
  expected: Exclude<AiVerdict, 'UNKNOWN'>;
};

if (process.env.AI_LIVE_EVAL !== 'true') throw new Error('Set AI_LIVE_EVAL=true to run the paid Gemini evaluation.');
const key = process.env.GEMINI_API_KEY?.trim();
if (!key) throw new Error('GEMINI_API_KEY is not set.');
const intervalMs = Number(process.env.AI_EVAL_INTERVAL_MS ?? '4000');
if (!Number.isFinite(intervalMs) || intervalMs < 0 || intervalMs > 60000) throw new Error('Invalid AI_EVAL_INTERVAL_MS');

const backend = fileURLToPath(new URL('../', import.meta.url));
const repo = fileURLToPath(new URL('../../', import.meta.url));
/** Tham số: đường dẫn file prompt (từ backend/), hoặc git:<rev> để lấy listing-review.md ở một commit cũ */
const source = process.argv[2] ?? 'src/features/ai/prompts/listing-review.md';
/** Prompt ở commit [rev]: từ c72bf858 đến trước khi gộp vào module AI, file nằm ở backend/prompts/ */
function promptAt(rev: string) {
  for (const path of ['backend/src/features/ai/prompts/listing-review.md', 'backend/prompts/listing-review.md']) {
    try {
      return execFileSync('git', ['show', `${rev}:${path}`], { cwd: backend, encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] });
    } catch { /* thử đường dẫn cũ */ }
  }
  throw new Error(`No listing-review prompt at ${rev}`);
}
const system = parsePrompt('listing-review', source.startsWith('git:') ? promptAt(source.slice(4)) : readFileSync(`${backend}${source}`, 'utf8'));
const { cases } = JSON.parse(readFileSync(`${backend}evals/listing-review/cases.json`, 'utf8')) as { cases: Case[] };

const calls: AiCallEntry[] = [];
const provider = new GeminiProvider(key, fetch, (entry) => calls.push(entry));
const mimeType = (path: string) => (path.endsWith('.png') ? 'image/png' : path.endsWith('.webp') ? 'image/webp' : 'image/jpeg');

/** Lỗi tạm thời của Gemini (quá tải, mạng, hạn mức) không phải kết luận của AI: thử lại tối đa 3 lần */
const TRANSIENT = ['AI_UNAVAILABLE', 'AI_PROVIDER_RATE_LIMIT'];
async function withRetry<T>(run: () => Promise<T>, attempts = 3): Promise<T> {
  for (let attempt = 1; ; attempt++) {
    try {
      return await run();
    } catch (error) {
      const code = (error as { code?: string; name?: string }).code ?? (error as { name?: string }).name ?? '';
      if (attempt >= attempts || !(TRANSIENT.includes(code) || code === 'TimeoutError')) throw error;
      await delay(5000 * attempt);
    }
  }
}

type Row = { id: string; kind: Case['kind']; expected: Case['expected']; got: AiVerdict | 'ERROR'; pass: boolean; reason: string;
  latencyMs: number; inputTokens: number; outputTokens: number };
const rows: Row[] = [];
console.log(`Prompt ${system.ref} · ${cases.length} cases · model ${process.env.GEMINI_VISION_MODEL || process.env.GEMINI_MODEL || 'default'}`);
for (const [index, item] of cases.entries()) {
  if (index) await delay(intervalMs);
  const before = calls.length;
  let got: AiVerdict | 'ERROR' = 'ERROR', reason = '';
  try {
    const images = item.image ? [{ mimeType: mimeType(item.image), data: readFileSync(`${repo}${item.image}`) }] : [];
    const result = await withRetry(() => inspectListing(provider, images,
      { category: item.category, title: item.title, description: item.description }, AbortSignal.timeout(60_000), system));
    got = verdictOf(result);
    reason = result?.reason ?? '';
  } catch (error) {
    reason = (error as { code?: string }).code ?? (error as Error).message;
  }
  const call = calls.slice(before).at(-1);
  const row: Row = { id: item.id, kind: item.kind, expected: item.expected, got, pass: got === item.expected, reason,
    latencyMs: Math.round(call?.latencyMs ?? 0), inputTokens: call?.inputTokens ?? 0, outputTokens: (call?.outputTokens ?? 0) + (call?.thoughtTokens ?? 0) };
  rows.push(row);
  console.log(`${row.pass ? 'PASS' : 'FAIL'}  ${item.id.padEnd(30)} expected ${item.expected.padEnd(8)} got ${String(got).padEnd(8)} ${reason}`);
}

const rate = (list: Row[]) => (list.length ? Math.round((list.filter((row) => row.pass).length / list.length) * 1000) / 10 : 0);
const average = (pick: (row: Row) => number) => Math.round(rows.reduce((sum, row) => sum + pick(row), 0) / Math.max(rows.length, 1));
const summary = {
  prompt: system.ref, model: process.env.GEMINI_VISION_MODEL || process.env.GEMINI_MODEL || null, ranAt: new Date().toISOString(),
  total: rows.length, passed: rows.filter((row) => row.pass).length, passRate: rate(rows),
  byKind: Object.fromEntries((['normal', 'edge', 'refuse'] as const).map((kind) => {
    const list = rows.filter((row) => row.kind === kind);
    return [kind, { total: list.length, passed: list.filter((row) => row.pass).length, passRate: rate(list) }];
  })),
  avgLatencyMs: average((row) => row.latencyMs), avgInputTokens: average((row) => row.inputTokens), avgOutputTokens: average((row) => row.outputTokens),
  rows,
};
console.log(`\n${system.ref}: ${summary.passed}/${summary.total} passed (${summary.passRate}%)`,
  Object.entries(summary.byKind).map(([kind, value]) => `${kind} ${value.passed}/${value.total}`).join(' · '),
  `· avg ${summary.avgLatencyMs} ms, ${summary.avgInputTokens} in / ${summary.avgOutputTokens} out tokens`);
writeFileSync(`${backend}evals/listing-review/results/v${system.version}.json`, `${JSON.stringify(summary, null, 2)}\n`);
