import assert from 'node:assert/strict';
import { test } from 'node:test';
import { citeSources, READ_POLICY } from '../../../../../../src/features/ai/chat/services/citations.js';
import type { Source } from '../../../../../../src/features/ai/shared/ai.type.js';

const refund: Source = { id: 'a', documentId: 'points', title: 'Xu', section: 'Khi nào được hoàn xu', text: [
  '- Tin đăng bằng xu bị từ chối: Hoàn toàn bộ xu đang giữ về ví.',
  '- Tin bị gỡ vì vi phạm: Không hoàn xu đã dùng cho Đẩy tin và Spotlight.',
  '- Thời gian Đẩy tin và Spotlight vẫn tính tiếp trong lúc tin bị gỡ.',
].join('\n') };
const topUp: Source = { id: 'b', documentId: 'points', title: 'Xu', section: 'Nạp xu', text: '- Xu không đổi lại thành tiền.' };
const reports: Source = { id: 'c', documentId: 'reports', title: 'Báo cáo', section: 'Khiếu nại', text: '- Bạn được khiếu nại mỗi quyết định một lần.' };
const found = [topUp, refund, reports];

test('source codes become numbers after the punctuation and only cited sections are listed', () => {
  const { text, sources } = citeSources(
    'Không. Tin bị gỡ vì vi phạm thì không được hoàn xu đã dùng cho Đẩy tin và Spotlight [nguồn:a].\nThời gian quảng bá vẫn tính tiếp trong lúc tin bị gỡ. [nguồn:a]', found);
  assert.equal(text, 'Không. Tin bị gỡ vì vi phạm thì không được hoàn xu đã dùng cho Đẩy tin và Spotlight. [1]\nThời gian quảng bá vẫn tính tiếp trong lúc tin bị gỡ. [1]');
  assert.equal(sources.length, 1);
  assert.equal(sources[0].id, 'points');
  assert.deepEqual(sources[0].sections, [{ title: 'Khi nào được hoàn xu', text: refund.text, quotes: refund.text.split('\n').slice(1) }]);
  assert.ok(sources[0].text.startsWith('Khi nào được hoàn xu\n'), 'older apps still get readable text');
});
test('sections of one document share a number; documents are numbered in reading order', () => {
  const { text, sources } = citeSources('Bạn được khiếu nại một lần [nguồn:c]. Xu không đổi thành tiền [nguồn:a][nguồn:b]. Cả hai [nguồn:b, nguồn:c].', found);
  assert.equal(text, 'Bạn được khiếu nại một lần. [1] Xu không đổi thành tiền. [2] Cả hai. [2] [1]');
  assert.deepEqual(sources.map(source => source.sections.map(section => section.title)), [['Khiếu nại'], ['Khi nào được hoàn xu', 'Nạp xu']]);
});
test('an unverified answer lists the sections to read, other answers list nothing they did not cite', () => {
  const fallback = citeSources(READ_POLICY, found);
  assert.equal(fallback.text, READ_POLICY);
  assert.deepEqual(fallback.sources.map(source => source.id), ['points', 'reports']);
  assert.ok(fallback.sources.every(source => source.sections.every(section => !section.quotes.length)));
  assert.deepEqual(citeSources('Bạn còn 2 lượt.', found), { text: 'Bạn còn 2 lượt.', sources: [] });
});
