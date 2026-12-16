import assert from 'node:assert/strict';
import { test } from 'node:test';
import { GeminiProvider } from '../../../../../src/features/ai/shared/gemini.provider.js';

const success = () => Response.json({ embedding: { values: Array(768).fill(1) } });

test('Gemini retries transient HTTP and network failures once with the same payload', async () => {
  for (const failure of ['503', 'network']) {
    const bodies: unknown[] = [];
    const provider = new GeminiProvider('test-key', async (_url, init) => {
      bodies.push(init?.body);
      if (bodies.length > 1) return success();
      if (failure === 'network') throw new TypeError('fetch failed');
      return new Response('busy', { status: 503 });
    });
    const values = await provider.embed('tin nháp', AbortSignal.timeout(5000));
    assert.equal(values.length, 768);
    assert.equal(bodies.length, 2);
    assert.equal(bodies[0], bodies[1]);
  }
});

test('Gemini stops after the second failure and never exposes upstream details', async () => {
  let attempts = 0;
  const provider = new GeminiProvider('test-key', async () => {
    attempts++;
    return new Response('internal error', { status: 502 });
  });
  await assert.rejects(provider.generate([], [], AbortSignal.timeout(5000)), (error: any) => {
    assert.equal(error.code, 'AI_UNAVAILABLE');
    assert.doesNotMatch(error.message, /internal error|test-key/);
    return true;
  });
  assert.equal(attempts, 2);
});

test('permanent errors, quota and long Retry-After do not trigger a second request', async () => {
  for (const [status, code] of [
    [400, 'AI_PROVIDER_REQUEST_INVALID'], [403, 'AI_PROVIDER_ACCESS_DENIED'],
    [429, 'AI_PROVIDER_RATE_LIMIT'], [503, 'AI_UNAVAILABLE'],
  ] as const) {
    let attempts = 0;
    const provider = new GeminiProvider('test-key', async () => {
      attempts++;
      return new Response(null, { status, headers: status === 503 ? { 'retry-after': '60' } : {} });
    });
    await assert.rejects(provider.generate([], [], AbortSignal.timeout(5000)), { code });
    assert.equal(attempts, 1);
  }
});

test('cancelling while waiting for a retry stops the next request', async () => {
  let attempts = 0;
  const controller = new AbortController();
  const provider = new GeminiProvider('test-key', async () => {
    attempts++;
    setTimeout(() => controller.abort(), 10);
    return new Response(null, { status: 503 });
  });
  await assert.rejects(provider.embed('test', controller.signal), { code: 'AI_UNAVAILABLE' });
  assert.equal(attempts, 1);
});
