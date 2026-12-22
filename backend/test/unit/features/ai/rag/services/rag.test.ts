import assert from 'node:assert/strict';
import { test } from 'node:test';
import { chunkText, readChunk } from '../../../../../../src/features/ai/rag/services/chunking.service.js';
import { keywordMatch, rankChunks } from '../../../../../../src/features/ai/rag/services/ranking.service.js';
import { buildContext } from '../../../../../../src/features/ai/rag/services/context.service.js';
import { lexicalVector } from '../../../../../../src/features/ai/rag/services/lexical.service.js';

test('plain text is cut between sentences and words, without losing any of them', () => {
  const text = 'Chính sách đăng tin. '.repeat(180).trim();
  const chunks = chunkText('Đăng tin', text);
  assert.ok(chunks.length > 1);
  assert.ok(chunks.every((chunk) => chunk.length <= 1500 && chunk.endsWith('tin.')));
  assert.equal(chunks.join(' '), text);
  assert.deepEqual(chunkText('Đăng tin', '  '), []);
  assert.equal(chunkText('Mã', 'x'.repeat(3200)).join(''), 'x'.repeat(3200));
});
test('a policy is cut by section and each chunk remembers its heading', () => {
  const rows = Array.from({ length: 60 }, (_, i) => `- Mức giá số ${i} của dịch vụ đăng tin.`);
  const content = ['Chính sách RoundStore: Xu', 'Cập nhật ngày 22/12/2026.', '', 'Tóm tắt', '- 1 xu bằng 1 đồng.', 'Ví dụ:', '- Nạp 20.000 xu.', '',
    'Bảng giá', ...rows, '', '## Hoàn xu', '- Muốn đổi xu thành tiền: Không đổi được.'].join('\r\n');
  for (const title of ['Chính sách RoundStore: Xu', 'Xu']) {
    const sections = chunkText(title, content).map(readChunk);
    assert.deepEqual([...new Set(sections.map(section => section.heading))], ['Tóm tắt', 'Bảng giá', 'Hoàn xu']);
    assert.equal(sections[0].body, 'Cập nhật ngày 22/12/2026.\n- 1 xu bằng 1 đồng.\nVí dụ:\n- Nạp 20.000 xu.');
    const prices = sections.filter(section => section.heading === 'Bảng giá');
    assert.ok(prices.length > 1);
    assert.equal(prices.map(section => section.body).join('\n'), rows.join('\n'), 'long sections split between lines');
  }
});
test('short lines on their own and parent headings are kept as text', () => {
  assert.deepEqual(chunkText('Policy', 'Original'), ['Original']);
  assert.deepEqual(chunkText('Policy', 'Giờ làm việc\n\nTừ 8 giờ đến 17 giờ'), ['Giờ làm việc\nTừ 8 giờ đến 17 giờ']);
  assert.deepEqual(chunkText('Policy', '# Phí\n\n## Phí đăng tin\n\nMiễn phí.\n\n## Liên hệ'), ['# Phí đăng tin\nPhí\nMiễn phí.', 'Liên hệ']);
});
test('a document with many tiny sections stays within the chunk limit', () => {
  const content = Array.from({ length: 90 }, (_, i) => `loai-${i}: Loại hàng\n{"id":${i}}`).join('\n\n');
  assert.ok(chunkText('Danh mục', content).length <= 40);
});
test('fusion ranking keeps low-scoring lexical-only candidates and removes duplicate points', () => {
  const chunks = [
    { id: 'dense', text: 'Đăng tin mới', score: 0.2 },
    { id: 'keyword-only', text: 'DRAFT_LIMIT_REACHED', score: 0.5 },
  ];
  assert.deepEqual(rankChunks([...chunks, chunks[0]]), [chunks[1], chunks[0]]);
  assert.deepEqual(rankChunks([]), []);
});

test('sparse tokens normalize Vietnamese while retaining product numbers and error terms', () => {
  assert.deepEqual(lexicalVector('GIỚI HẠN ĐĂNG TIN'), lexicalVector('gioi han dang tin'));
  assert.deepEqual(lexicalVector('  và là của ???'), { indices: [], values: [] });
  assert.notDeepEqual(lexicalVector('S23 Ultra'), lexicalVector('S24 Ultra'));
  assert.ok(lexicalVector('DRAFT_LIMIT_REACHED').indices.length === 3);
  const repeated = lexicalVector('Samsung Samsung');
  assert.equal(repeated.indices.length, 1);
  assert.ok(repeated.values[0] > 1 && repeated.values[0] < 2);
});
test('weak lexical overlap is insufficient but codes and unaccented phrases remain searchable', () => {
  const guide = 'Hướng dẫn đăng tin. Hạn mức giữ bản nháp. Cách làm hồ sơ bán hàng. Mã DRAFT_LIMIT_REACHED.';
  assert.equal(keywordMatch('Công thức làm bánh mì nguyên cám?')(guide), false);
  assert.equal(keywordMatch('Cách trồng hoa hồng ngoài ban công?')(guide), false);
  assert.equal(keywordMatch('của và là')(guide), false);
  assert.equal(keywordMatch('han muc ban nhap')(guide), true);
  assert.equal(keywordMatch('DRAFT_LIMIT_REACHED')(guide), true);
});

test('context uses only stored document metadata, without generated URLs', () => {
  const row = { id: 'chunk', documentId: 'policy', document: { title: 'Quy định' } };
  const source = { id: 'chunk', documentId: 'policy', title: 'Quy định', text: 'Nguồn thật' };
  assert.deepEqual(buildContext([{ ...row, text: 'Nguồn thật' }]), [source]);
  assert.deepEqual(buildContext([{ ...row, text: '# Phạm vi\nNguồn thật' }]), [{ ...source, section: 'Phạm vi' }]);
});
