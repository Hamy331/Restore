import assert from 'node:assert/strict';
import { test } from 'node:test';
import { GeminiProvider } from '../../../../../src/features/ai/assistant/services/gemini.provider.js';
import { inspectListing } from '../../../../../src/features/ai/listing-review/listing-inspection.js';
import { verdictOf } from '../../../../../src/features/listings/services/ai-review.service.js';

const JPEG = { mimeType: 'image/jpeg', data: Buffer.from([0xff, 0xd8, 0xff, 0xe0]) };
const signal = () => AbortSignal.timeout(5000);

/** Provider giả trả [value] làm JSON của AI; gom body các lượt gọi */
function fake(value: unknown) {
  const bodies: { generationConfig: { responseJsonSchema: { required: string[] } } }[] = [];
  const provider = new GeminiProvider('test-key', (async (_url: unknown, init?: RequestInit) => {
    bodies.push(JSON.parse(String(init?.body)));
    return Response.json({ candidates: [{ finishReason: 'STOP', content: { role: 'model', parts: [{ text: JSON.stringify(value) }] } }] });
  }) as typeof fetch);
  return { provider, bodies };
}

const answer = { title: 'Máy giặt cửa trước', description: 'Máy giặt màu xám.', condition: 'USED_GOOD', prohibited: false, reason: '' };
const context = { category: 'Thú cưng', title: 'Tủ lạnh đời mới', description: 'Tủ lạnh còn mới' };

test('inspection: photos of another item than the title is a mismatch, not auto-approvable', async () => {
  const { provider, bodies } = fake({ ...answer, mismatch: true, reason: 'Ảnh là máy giặt, tiêu đề ghi tủ lạnh, danh mục Thú cưng.' });
  const result = await inspectListing(provider, [JPEG], context, signal());
  assert.equal(result?.mismatch, true);
  assert.equal(result?.reason, 'Ảnh là máy giặt, tiêu đề ghi tủ lạnh, danh mục Thú cưng.');
  assert.equal(verdictOf(result), 'MISMATCH');
  assert.ok(bodies[0].generationConfig.responseJsonSchema.required.includes('mismatch'));
});

test('inspection: matching photos stay OK and drop the reason', async () => {
  const { provider } = fake({ ...answer, mismatch: false, reason: 'thừa' });
  const result = await inspectListing(provider, [JPEG], context, signal());
  assert.equal(result?.mismatch, false);
  assert.equal(result?.reason, '');
  assert.equal(verdictOf(result), 'OK');
});

test('inspection: prohibited wins over mismatch; an answer without mismatch reads as false', async () => {
  const banned = await inspectListing(fake({ ...answer, prohibited: true, mismatch: true, reason: 'Ảnh có súng.' }).provider, [JPEG], context, signal());
  assert.equal(banned?.mismatch, false);
  assert.equal(verdictOf(banned), 'SUSPECT');
  const old = await inspectListing(fake(answer).provider, [JPEG], context, signal());
  assert.equal(verdictOf(old), 'OK');
  assert.equal(verdictOf(null), 'UNKNOWN');
});
