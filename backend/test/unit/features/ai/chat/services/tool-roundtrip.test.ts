import assert from 'node:assert/strict';
import { test } from 'node:test';
import { GeminiProvider } from '../../../../../../src/features/ai/shared/gemini.provider.js';
import { runConversation } from '../../../../../../src/features/ai/chat/services/chat-conversation.js';
import { declarations } from '../../../../../../src/features/ai/chat/services/chat-tools.js';
import type { AssistantEvent } from '../../../../../../src/features/ai/chat/chat.type.js';

const signal = () => AbortSignal.timeout(5000);
const answer = (parts: unknown[], finishReason = 'STOP') => Response.json({ candidates: [{ finishReason, content: { role: 'model', parts } }] });

test('Gemini tool round trip keeps thought signatures and only sends status events to the app', async () => {
  let round = 0;
  const provider = new GeminiProvider('test', async (url, options) => {
    assert.ok(String(url).endsWith(':generateContent'));
    const body = JSON.parse(String(options?.body));
    // Lời gọi kiểm chứng (verifyGrounding) không kèm tools
    if (!body.tools) return answer([{ text: '{"supported":true}' }]);
    if (++round === 1) return answer([{ text: 'internal', thought: true }, { thoughtSignature: 'signed', functionCall: { id: 'call1', name: 'my_quota', args: {} } }]);
    assert.equal(body.contents[1].parts[1].thoughtSignature, 'signed');
    assert.equal(body.contents[2].parts[0].functionResponse.id, 'call1');
    return answer([{ text: 'Bạn còn 2 lượt.' }]);
  });
  const events: AssistantEvent[] = [];
  const result = await runConversation({
    provider,
    history: [],
    message: 'Còn mấy lượt?',
    declarations,
    execute: async () => ({ remaining: 2 }),
    signal: signal(),
    emit: (event) => events.push(event),
  });
  assert.equal(result.text, 'Theo tài khoản của bạn:\nBạn còn 2 lượt.');
  assert.ok(events.every((event) => event.type === 'status'), 'Only progress events reach the client before the answer');
  assert.ok(events.some((event) => event.type === 'status' && event.stage === 'reading_quota'));
});

test('an answer cut off by the token limit never becomes a completed answer', async () => {
  const provider = new GeminiProvider('test', async () => answer([{ text: 'partial' }], 'MAX_TOKENS'));
  await assert.rejects(provider.generate([], declarations, signal()), { code: 'AI_NO_ANSWER' });
});
