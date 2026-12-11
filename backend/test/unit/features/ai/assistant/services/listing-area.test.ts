import assert from 'node:assert/strict';
import { test } from 'node:test';
import { provinceCodeOf, provinceNameOf } from '../../../../../../src/features/ai/assistant/services/listing-area.service.js';
import { decide } from '../../../../../../src/features/ai/assistant/services/dialogue.service.js';
import { emptyState } from '../../../../../../src/features/ai/assistant/services/conversation-state.js';
import { searchReply } from '../../../../../../src/features/ai/assistant/services/shopping-reply.service.js';

test('area text resolves to one province code; unknown or mixed areas stay unfiltered', () => {
  for (const area of ['Ho Chi Minh City', 'TP.HCM', 'tp hcm', 'Sài Gòn', 'Thành phố Hồ Chí Minh', 'HCMC']) assert.equal(provinceCodeOf(area), '79', area);
  for (const area of ['Hà Nội', 'Hanoi', 'Cầu Giấy, Hà Nội']) assert.equal(provinceCodeOf(area), '01', area);
  assert.equal(provinceCodeOf('Đà Nẵng'), '48');
  assert.equal(provinceCodeOf('Cầu Giấy'), undefined);
  assert.equal(provinceCodeOf('Hà Nội hoặc TP.HCM'), undefined);
  assert.equal(provinceCodeOf(undefined), undefined);
  assert.equal(provinceNameOf('Saigon'), 'Hồ Chí Minh');
});

test('the shopping search carries the area and the reply names the province', () => {
  const decision = decide(emptyState(), { intent: 'shopping', newSearch: true, searchNow: true,
    slots: { query: 'iPhone', maxPrice: '10000000', area: 'Ho Chi Minh City', condition: 'used' } });
  assert.equal(decision.search?.area, 'Ho Chi Minh City');
  assert.equal(searchReply(decision.state.slots, []).text.includes('dưới 10 triệu ở Hồ Chí Minh'), true);
});
