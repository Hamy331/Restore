import assert from 'node:assert/strict';
import test from 'node:test';
import { prisma } from '../../../../../../src/lib/prisma.js';
import { ToolSession, validateTool } from '../../../../../../src/features/ai/assistant/services/tools.service.js';
import { requiredTools } from '../../../../../../src/features/ai/assistant/services/input-guard.service.js';
import { evidenceFallback, missingEvidence } from '../../../../../../src/features/ai/assistant/services/output-guard.service.js';
import { localDecision } from '../../../../../../src/features/ai/assistant/services/dialogue.service.js';
import { emptyState, readState } from '../../../../../../src/features/ai/assistant/services/conversation-state.js';

test('seller analytics questions bypass product extraction and retain analytics context for the previous period', () => {
  const state = { ...emptyState(), intent: 'shopping' as const, pending: 'budget' as const };
  const decision = localDecision(state, 'Hỏi về Shop của tôi')!;
  assert.equal(decision.state.intent, 'insights');
  assert.equal(decision.state.pending, null);
  const restored = readState(JSON.parse(JSON.stringify(decision.state)));
  assert.equal(localDecision(restored, 'Kỳ trước thì sao?')?.state.intent, 'insights');
  assert.equal(localDecision(emptyState(), 'Ask about my Shop')?.state.intent, 'insights');
});

test('seller insights require current evidence and rejects cross-account arguments', () => {
  assert.throws(() => validateTool('my_seller_insights', { userId: 'victim' }));
  assert.deepEqual(validateTool('my_seller_insights', {}), {});
  assert.deepEqual(requiredTools('Hỏi về Shop của tôi', []), ['my_seller_insights']);
  assert.equal(missingEvidence('Shop của tôi có bao nhiêu lượt mở?', [], []), true);
});

test('the assistant rejects expired Professional access before reading statistics', async () => {
  const subscription = prisma.professionalSubscription.findUnique;
  prisma.professionalSubscription.findUnique = (async () => ({ paidUntil: new Date('2020-01-01') })) as never;
  try {
    const session = new ToolSession('current-user', {} as never, new AbortController().signal);
    await assert.rejects(session.execute('my_seller_insights', {}), { code: 'PROFESSIONAL_REQUIRED' });
  } finally {
    prisma.professionalSubscription.findUnique = subscription;
  }
});

test('fallback uses absolute change at zero baseline, links the top listing and identifies unmeasured sources', () => {
  const answer = evidenceFallback([{ tool: 'my_seller_insights', data: {
    professional: true, periodStart: '2026-11-22', periodEnd: '2026-11-28', previousStart: '2026-11-15', previousEnd: '2026-11-21',
    totals: { views: 12, viewsPrev: 0 }, coverage: { views: { comparisonAvailable: true }, keywords: {}, feeds: {} },
    top: [{ title: 'Tủ gỗ', views: 8, location: '/listings/a' }],
    keywords: [{ keyword: 'ghế', users: 3, growing: false }],
    feeds: [{ location: '/feeds?post=p1', reach: 2, likes: 4, comments: 1 }],
  } }]);
  assert.match(answer, /tăng 12 lượt/);
  assert.doesNotMatch(answer, /%|đang tăng/);
  assert.match(answer, /\/listings\/a/);
  assert.match(answer, /Từ khoá: chưa đo đủ hai kỳ/);
  assert.match(answer, /2 tài khoản tiếp cận/);
});
