import assert from 'node:assert/strict';
import { test } from 'node:test';
import { conditionFilterOf, conditionNameOf, conditionsFor } from '../../../../../../../src/features/ai/rag/services/listings/listing-condition.service.js';
import { filters } from '../../../../../../../src/features/ai/rag/repositories/listing-index.repository.js';
import { decide, localDecision } from '../../../../../../../src/features/ai/chat/services/chat-intent.js';
import { emptyState } from '../../../../../../../src/features/ai/chat/services/chat-memory.js';
import { searchReply } from '../../../../../../../src/features/ai/chat/services/shopping.service.js';
import { searchArgs } from '../../../../../../../src/features/ai/chat/chat.validator.js';

const search = (slots: any) => decide(emptyState(), { intent: 'shopping', newSearch: true, searchNow: true, slots });

test('only known condition codes filter; free text from older conversations does not', () => {
  assert.equal(conditionFilterOf('LIKE_NEW'), 'LIKE_NEW');
  assert.equal(conditionFilterOf(' like_new '), 'LIKE_NEW');
  assert.equal(conditionFilterOf('USED'), 'USED');
  for (const value of ['như mới', 'constructor', '', null, undefined]) assert.equal(conditionFilterOf(value), undefined);
  assert.deepEqual(conditionsFor('LIKE_NEW'), ['LIKE_NEW']);
  assert.deepEqual(conditionsFor('USED'), ['LIKE_NEW', 'USED_GOOD', 'USED_FAIR', 'FOR_PARTS']);
  assert.equal(conditionNameOf('LIKE_NEW'), 'như mới');
  assert.equal(conditionNameOf('USED'), 'đã qua sử dụng');
});

test('the requested condition reaches the database filter', () => {
  const like = search({ query: 'iPhone', condition: 'LIKE_NEW' }).search!;
  assert.equal(like.condition, 'LIKE_NEW');
  assert.equal(like.q, 'iPhone');
  assert.deepEqual(filters(like).condition, { in: ['LIKE_NEW'] });
  const unfiltered = search({ query: 'iPhone', condition: 'còn đẹp' }).search!;
  assert.equal('condition' in unfiltered, false);
  assert.match(unfiltered.context!, /còn đẹp/);
  assert.equal('condition' in filters(unfiltered), false);
  assert.equal(searchArgs.safeParse({ q: 'iPhone', condition: 'như mới' }).success, false);
});

test('the reply names the condition and offers to drop it when nothing matches', () => {
  const slots = { query: 'iPhone', maxPrice: '10000000', condition: 'LIKE_NEW' };
  const card = { id: 'a', title: 'a', price: '1000000', areaLabel: '', match: 'exact' as const };
  assert.equal(searchReply(slots, [card]).text, 'Mình tìm được 1 tin iPhone như mới dưới 10 triệu đang bán:');
  const none = searchReply(slots, []);
  assert.match(none.text, /bỏ lọc tình trạng hoặc nới ngân sách/);
  assert.deepEqual(none.suggestions, ['Tình trạng nào cũng được', 'Không giới hạn ngân sách', 'Bắt đầu lại']);
  const relaxed = localDecision(search(slots).state, none.suggestions![0])!;
  assert.equal(relaxed.search?.condition, undefined);
  assert.equal(relaxed.search?.q, 'iPhone');
  assert.equal(relaxed.search?.maxPrice, '10000000');
});
