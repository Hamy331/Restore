import assert from 'node:assert/strict';
import { test } from 'node:test';
import { coreTerms, termMatch } from '../../../../../../src/features/ai/assistant/services/listing-source.service.js';
import { highlights, toCard } from '../../../../../../src/features/ai/assistant/services/listing-card.service.js';
import { detailsReply, money, searchReply } from '../../../../../../src/features/ai/assistant/services/shopping-reply.service.js';
import { applyExtraction, emptyState } from '../../../../../../src/features/ai/assistant/services/conversation-state.js';
import { decide, extractDecision } from '../../../../../../src/features/ai/assistant/services/dialogue.service.js';
import type { AiProvider, ListingCard } from '../../../../../../src/features/ai/assistant/assistant.type.js';

const shopping = (slots: any, newSearch = false, searchNow = true) => ({ intent: 'shopping' as const, slots, newSearch, searchNow });

test('chỉ tin có tên sản phẩm trong tiêu đề / thuộc tính mới khớp; mô tả và từ chung chung không tính', () => {
  assert.deepEqual(coreTerms('laptop cho sinh viên'), ['laptop']);
  assert.deepEqual(coreTerms('iPhone'), ['iphone']);
  const book = { title: 'Sách Đắc Nhân Tâm', attributes: { author: 'Dale Carnegie' } };
  assert.equal(termMatch(book, coreTerms('iPhone')), 0);
  assert.equal(termMatch(book, coreTerms('laptop cho sinh viên')), 0);
  assert.equal(termMatch({ title: 'Điện thoại Apple 13 Pro', attributes: { model: 'iPhone 13 Pro' } }, ['iphone']), 2);
  assert.equal(termMatch({ title: 'iPhone13 Pro Max 128GB', attributes: {} }, ['iphone']), 2);
  assert.equal(termMatch({ title: 'Tai nghe Sony WH-1000XM4', attributes: {} }, coreTerms('tai nghe bluetooth')), 1);
});

const metadata = {
  attributes: [{ key: 'warranty', type: 'select', label: { vi: 'Bảo hành' }, options: [{ value: 'none', label: { vi: 'Hết bảo hành' } }] }],
  subcategories: [{ id: 'dien-thoai', attributes: [
    { key: 'brand', type: 'select', label: { vi: 'Hãng' }, options: [{ value: 'Apple' }] },
    { key: 'model', type: 'text', label: { vi: 'Dòng máy' } },
    { key: 'storage', type: 'select', label: { vi: 'Dung lượng' }, options: [{ value: '128gb', label: { vi: '128 GB' } }] },
    { key: 'battery_health', type: 'number', label: { vi: 'Tình trạng pin' }, unit: '%' },
  ] }],
};

test('thẻ tin có ảnh bìa, tình trạng và thông số đã đổi nhãn, bỏ hãng / dòng máy', () => {
  const listing = {
    id: 'l1', title: 'iPhone 13 Pro', price: '8500000', areaLabel: 'Quận 1, TP.HCM', images: ['a.jpg', 'b.jpg'], condition: 'LIKE_NEW', isFree: false,
    categoryId: 'electronics', subcategoryId: 'dien-thoai', match: 'exact' as const,
    attributes: { brand: 'Apple', model: 'iPhone 13 Pro', storage: '128gb', battery_health: 89, warranty: 'none' },
  };
  assert.deepEqual(highlights(listing, metadata), ['Hết bảo hành', 'Dung lượng: 128 GB', 'Tình trạng pin: 89%']);
  assert.deepEqual(highlights({ ...listing, title: 'iPhone 13 Pro 128GB' }, metadata), ['Hết bảo hành', 'Tình trạng pin: 89%']);
  const card = toCard(listing, metadata);
  assert.equal(card.image, 'a.jpg');
  assert.equal(card.condition, 'LIKE_NEW');
  assert.equal(card.match, 'exact');
  assert.equal(toCard({ ...listing, images: [] }, undefined).image, null);
});

const card = (id: string, match: 'exact' | 'related' = 'exact'): ListingCard => ({ id, title: id, price: '1000000', areaLabel: '', match });

test('lời dẫn nói rõ số tin đúng sản phẩm, tin cùng loại hoặc chưa có tin; không ghi mã tin', () => {
  assert.equal(money('10000000'), '10 triệu');
  assert.equal(money('2500000'), '2,5 triệu');
  const slots = { query: 'iPhone', maxPrice: '10000000' };
  const found = searchReply(slots, [card('a'), card('b'), card('c', 'related')]);
  assert.equal(found.text, 'Mình tìm được 2 tin iPhone dưới 10 triệu đang bán, kèm 1 tin cùng loại để bạn tham khảo:');
  assert.deepEqual(found.suggestions, ['So sánh cái 1 và cái 2', 'Xem chi tiết cái 1']);
  assert.match(searchReply(slots, [card('c', 'related')]).text, /^Hiện chưa có tin iPhone dưới 10 triệu đúng như bạn tìm/);
  const none = searchReply({ query: 'laptop', preferences: 'cho sinh viên', maxPrice: '10000000' }, []);
  assert.match(none.text, /^Hiện chưa có tin laptop dưới 10 triệu nào/);
  assert.deepEqual(none.suggestions, ['Không giới hạn ngân sách', 'Bắt đầu lại']);
  assert.match(searchReply({ query: 'laptop', preferences: 'cho sinh viên' }, [card('a')]).text, /“cho sinh viên”/);
  const details = detailsReply([{ ...card('a'), title: 'iPhone 13', condition: 'LIKE_NEW', specs: ['Dung lượng: 128 GB'], description: 'Máy đẹp' }], 1);
  assert.equal(details, 'Thông tin chính của tin bạn chọn:\n\niPhone 13\n1.000.000 đ · Như mới\nDung lượng: 128 GB\nMáy đẹp');
  assert.doesNotMatch(details, /mã tin/);
});

test('nhu cầu thêm không vào câu so khớp; danh mục con đi cùng bộ lọc và bị bỏ khi đổi sản phẩm', async () => {
  const laptop = decide(emptyState(), shopping({ query: 'laptop', categoryId: 'electronics', subcategoryId: 'laptop', preferences: 'cho sinh viên', maxPrice: '10000000' }, true));
  assert.equal(laptop.search?.q, 'laptop');
  assert.equal(laptop.search?.context, 'cho sinh viên');
  assert.equal(laptop.search?.subcategoryId, 'laptop');
  assert.equal(applyExtraction(laptop.state, shopping({ query: 'máy ảnh' })).slots.subcategoryId, undefined);
  assert.equal(applyExtraction(laptop.state, shopping({ maxPrice: '8000000' })).slots.subcategoryId, 'laptop');

  const categories = [{ id: 'electronics', name: 'Điện tử', attributes: [], subcategories: [{ id: 'dien-thoai', name: 'Điện thoại' }] }];
  const provider: AiProvider = { embeddingModel: 'test', embed: async () => [], generate: async () => { throw Error('unexpected'); },
    extractNeeds: async () => shopping({ query: 'iPhone', categoryId: 'electronics', subcategoryId: 'dien-thoai', maxPrice: '10000000' }, true) };
  const signal = AbortSignal.timeout(5000);
  assert.equal((await extractDecision(emptyState(), 'iphone dưới 10 triệu', provider, categories, signal)).search?.subcategoryId, 'dien-thoai');
  provider.extractNeeds = async () => shopping({ query: 'iPhone', categoryId: 'electronics', subcategoryId: 'invented' }, true);
  const unknown = await extractDecision(emptyState(), 'iphone', provider, categories, signal);
  assert.equal(unknown.search?.subcategoryId, undefined);
  assert.equal(unknown.search?.categoryId, 'electronics');
});
