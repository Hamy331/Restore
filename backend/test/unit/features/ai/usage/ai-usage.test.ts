import assert from 'node:assert/strict';
import { test } from 'node:test';
import { GeminiProvider } from '../../../../../src/features/ai/assistant/services/gemini.provider.js';
import { declarations } from '../../../../../src/features/ai/assistant/services/tools.service.js';
import { currentAiContext, withAiContext } from '../../../../../src/features/ai/usage/ai-context.js';
import {
  costUsd, estimatedInput, failureStatus, imageCount, recordUserRateLimit, usageFrom, type AiCallEntry,
} from '../../../../../src/features/ai/usage/ai-usage.service.js';
import { AppError } from '../../../../../src/common/errors/app-error.js';
import { prompt } from '../../../../../src/features/ai/prompts/prompt.service.js';
import { MemoryRateStore, rateLimit } from '../../../../../src/middlewares/rate-limit.middleware.js';
import { createInput, draftInput } from '../../../../../src/features/listings/listing.validator.js';

const signal = () => AbortSignal.timeout(5000);
const usage = { promptTokenCount: 1200, candidatesTokenCount: 80, thoughtsTokenCount: 15, totalTokenCount: 1295 };

/** Provider với fetch giả, gom các lượt gọi được ghi */
function provider(fetcher: (url: string, init?: RequestInit) => Promise<Response>) {
  const calls: AiCallEntry[] = [];
  const instance = new GeminiProvider('test-key', ((url: unknown, init?: RequestInit) => fetcher(String(url), init)) as typeof fetch,
    (entry) => calls.push(entry));
  return { instance, calls };
}

function streamed(events: unknown[]) {
  return new Response(events.map((event) => `data: ${JSON.stringify(event)}\r\n\r\n`).join(''));
}

test('usageFrom reads Gemini usageMetadata and ignores missing or invalid counts', () => {
  assert.deepEqual(usageFrom({ usageMetadata: usage }), { inputTokens: 1200, outputTokens: 80, thoughtTokens: 15, estimated: false });
  assert.deepEqual(usageFrom({ usageMetadata: { promptTokenCount: -3, candidatesTokenCount: 'x' } }),
    { inputTokens: 0, outputTokens: 0, thoughtTokens: 0, estimated: false });
  assert.equal(usageFrom({ candidates: [] }), undefined);
  assert.equal(usageFrom(null), undefined);
});

test('estimates embedding tokens from text length and counts inline images', () => {
  assert.deepEqual(estimatedInput({ content: { parts: [{ text: 'x'.repeat(10) }] } }),
    { inputTokens: 3, outputTokens: 0, thoughtTokens: 0, estimated: true });
  assert.equal(imageCount({ contents: [{ parts: [{ inlineData: {} }, { inlineData: {} }, { text: 'a' }] }] }), 2);
});

test('cost uses the price table per million tokens and bills thinking as output', () => {
  const prices = { 'gemini-x': { input: 0.1, output: 0.4 } };
  const cost = costUsd(prices, 'gemini-x', { inputTokens: 1_000_000, outputTokens: 500_000, thoughtTokens: 500_000, estimated: false });
  assert.ok(Math.abs(cost - 0.5) < 1e-9);
  assert.equal(costUsd(prices, 'unknown-model', { inputTokens: 999, outputTokens: 1, thoughtTokens: 0, estimated: false }), 0);
});

test('failure status distinguishes provider rate limits and timeouts', () => {
  assert.equal(failureStatus(new AppError(503, 'AI_PROVIDER_RATE_LIMIT', 'x')), 'PROVIDER_RATE_LIMIT');
  assert.equal(failureStatus(Object.assign(new Error('t'), { name: 'TimeoutError' })), 'TIMEOUT');
  const aborted = new AbortController();
  aborted.abort();
  assert.equal(failureStatus(new Error('x'), aborted.signal), 'TIMEOUT');
  assert.equal(failureStatus(new Error('x')), 'ERROR');
});

test('records one call with tokens, operation and image count for a vision request', async () => {
  const { instance, calls } = provider(async () => Response.json({
    candidates: [{ finishReason: 'STOP', content: { role: 'model', parts: [{ text: '{"ok":true}' }] } }], usageMetadata: usage,
  }));
  const result = await instance.generateJson(prompt('listing-review'), [{ inlineData: { mimeType: 'image/jpeg', data: 'AAAA' } }, { text: '{}' }], {}, signal());
  assert.deepEqual(result, { blocked: false, value: { ok: true } });
  assert.equal(calls.length, 1);
  assert.equal(calls[0].operation, 'vision');
  assert.equal(calls[0].status, 'OK');
  assert.equal(calls[0].images, 1);
  assert.equal(calls[0].inputTokens, 1200);
  assert.equal(calls[0].outputTokens, 80);
  assert.equal(calls[0].thoughtTokens, 15);
  assert.ok(calls[0].latencyMs >= 0);
  assert.equal(calls[0].promptVersion, prompt('listing-review').ref);
  assert.deepEqual(calls[0].tools, []);
});

test('records safety blocks as BLOCKED and still returns the block to the caller', async () => {
  const { instance, calls } = provider(async () => Response.json({ promptFeedback: { blockReason: 'SAFETY' }, usageMetadata: usage }));
  assert.deepEqual(await instance.generateJson(prompt('listing-review'), [{ text: '{}' }], {}, signal()), { blocked: true });
  assert.deepEqual(calls.map((call) => call.status), ['BLOCKED']);
});

test('records provider 429 once and keeps the safe error for the client', async () => {
  const { instance, calls } = provider(async () => new Response('upstream detail', { status: 429 }));
  await assert.rejects(instance.embed('hello', signal()), { code: 'AI_PROVIDER_RATE_LIMIT' });
  assert.deepEqual(calls.map((call) => [call.operation, call.status]), [['embed', 'PROVIDER_RATE_LIMIT']]);
});

test('records network failures once as ERROR', async () => {
  const { instance, calls } = provider(async () => { throw new TypeError('fetch failed'); });
  await assert.rejects(instance.verifyGrounding({ question: 'q', answer: 'a', evidence: [] }, signal()), { code: 'AI_UNAVAILABLE' });
  assert.deepEqual(calls.map((call) => [call.operation, call.status]), [['verify', 'ERROR']]);
});

test('embedding without usage metadata is recorded as an estimate', async () => {
  const { instance, calls } = provider(async () => Response.json({ embedding: { values: Array.from({ length: 768 }, (_, i) => (i ? 0 : 1)) } }));
  await instance.embed('x'.repeat(40), signal());
  assert.equal(calls.length, 1);
  assert.equal(calls[0].estimated, true);
  assert.equal(calls[0].inputTokens, 10);
});

test('streamed answers are recorded once after the stream ends, with the final usage', async () => {
  const { instance, calls } = provider(async () => streamed([
    { candidates: [{ content: { role: 'model', parts: [{ text: 'Xin ' }] } }], usageMetadata: { promptTokenCount: 50 } },
    { candidates: [{ finishReason: 'STOP', content: { role: 'model', parts: [{ text: 'chào' }] } }], usageMetadata: usage },
  ]));
  await instance.generate([], declarations, signal(), () => {});
  assert.equal(calls.length, 1);
  assert.equal(calls[0].status, 'OK');
  assert.equal(calls[0].inputTokens, 1200);
  assert.equal(calls[0].promptVersion, prompt('assistant-system').ref);
});

test('records the tools the assistant asked for and no prompt for embeddings', async () => {
  const { instance, calls } = provider(async (url) => url.includes('embedContent')
    ? Response.json({ embedding: { values: [1, ...Array(767).fill(0)] } })
    : Response.json({ candidates: [{ finishReason: 'STOP', content: { role: 'model', parts: [
      { functionCall: { name: 'search_listings', args: { q: 'iPhone' } } },
      { functionCall: { name: 'my_quota', args: {} } },
      { functionCall: { name: 'search_listings', args: { q: 'Samsung' } } },
    ] } }], usageMetadata: usage }));
  await instance.generate([], declarations, signal());
  await instance.embed('hello', signal());
  assert.deepEqual(calls.map((call) => [call.operation, call.promptVersion, call.tools]),
    [['generate', 'assistant-system@v1', ['search_listings', 'my_quota']], ['embed', null, []]]);
});

test('a cut-off stream is recorded as a failure, not as OK', async () => {
  const { instance, calls } = provider(async () => streamed([{ candidates: [{ content: { role: 'model', parts: [{ text: 'partial' }] } }] }]));
  await assert.rejects(instance.generate([], declarations, signal(), () => {}), { code: 'AI_NO_ANSWER' });
  assert.deepEqual(calls.map((call) => call.status), ['ERROR']);
});

test('a broken recorder never breaks the AI call', async () => {
  const instance = new GeminiProvider('k', (async () => Response.json({ embedding: { values: [1, ...Array(767).fill(0)] } })) as typeof fetch,
    () => { throw new Error('db down'); });
  assert.equal((await instance.embed('a', signal())).length, 768);
});

test('AI context follows awaits inside withAiContext and defaults to "other" outside', async () => {
  assert.deepEqual(currentAiContext(), { feature: 'other' });
  const seen = await withAiContext({ feature: 'compose', userId: 'u1' }, async () => {
    await new Promise((resolve) => setTimeout(resolve, 1));
    return currentAiContext();
  });
  assert.deepEqual(seen, { feature: 'compose', userId: 'u1' });
});

test('user rate limit hits are recorded without calling Gemini', () => {
  const calls: AiCallEntry[] = [];
  recordUserRateLimit('compose', 'u1', (entry) => calls.push(entry));
  assert.equal(calls.length, 1);
  assert.equal(calls[0].status, 'USER_RATE_LIMIT');
  assert.equal(calls[0].operation, 'none');
  assert.equal(calls[0].userId, 'u1');
  assert.equal(calls[0].inputTokens, 0);
});

test('rate limit rules report each blocked request through onBlocked', () => {
  const blocked: string[] = [];
  const middleware = rateLimit([{ name: 't', limit: 1, windowMs: 60_000, key: () => 'u1', message: 'Quá nhiều.',
    onBlocked: () => blocked.push('u1') }], new MemoryRateStore());
  const res = { setHeader() {} } as never;
  const errors: unknown[] = [];
  middleware({} as never, res, (error?: unknown) => { if (error) errors.push(error); });
  middleware({} as never, res, (error?: unknown) => { if (error) errors.push(error); });
  assert.equal(errors.length, 1);
  assert.deepEqual(blocked, ['u1']);
});

test('aiAssisted is optional on listing input and must be boolean', () => {
  const base = { title: 'Honda SH 160i', price: 50000000, categoryId: 'vehicles',
    location: { provinceCode: '79', wardCode: '26740', streetAddress: '1 Lê Lợi' } };
  assert.equal(draftInput({ title: 'Xe' }).aiAssisted, undefined);
  assert.equal(draftInput({ title: 'Xe', aiAssisted: true }).aiAssisted, true);
  assert.throws(() => draftInput({ aiAssisted: 'yes' }), { code: 'INVALID_DRAFT' });
  assert.throws(() => createInput({ ...base, aiAssisted: 1 }), { code: 'INVALID_LISTING' });
});
