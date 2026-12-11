import assert from 'node:assert/strict';
import test from 'node:test';
import { quotaGroupNames } from '../../../../src/features/listings/quota-group-names.js';

const sub = (id: string, en: string, extra: object = {}) => ({ id, name: { vi: id, en }, ...extra });
const rules = [
  { id: 'home', metadata: { name: { vi: 'Nhà cửa', en: 'Home & garden' }, subcategories: [sub('ban-ghe', 'Tables & chairs'), sub('quat', 'Fans')] } },
  { id: 'fashion', metadata: { name: { vi: 'Thời trang', en: 'Fashion' }, subcategories: [sub('quan-ao', 'Clothing'), sub('dong-ho', 'Watches')] } },
  { id: 'vehicles', metadata: { name: { vi: 'Xe cộ', en: 'Vehicles' }, subcategories: [
    sub('o-to', 'Cars'),
    sub('phu-tung-xe', 'Vehicle parts', { attributes: [{ key: 'part_type', options: [
      { value: 'car', label: { vi: 'Phụ tùng ô tô', en: 'Car parts' } },
      { value: 'motorbike', label: { vi: 'Phụ tùng xe máy', en: 'Motorbike parts' } },
    ] }] }),
  ] } },
];
const member = (subcategoryId: string, attributeKey = '', attributeValue = '') => ({ subcategoryId, attributeKey, attributeValue });

test('English group names come from category metadata; Vietnamese keeps the admin name', () => {
  const names = quotaGroupNames([
    { id: 'home-accessories', name: 'Nội thất · Đồng hồ', members: [member('ban-ghe'), member('quat'), member('dong-ho')] },
    { id: 'car-parts', name: 'Phụ tùng ô tô', members: [member('phu-tung-xe', 'part_type', 'car')] },
    { id: 'other-parts', name: 'Phụ tùng xe còn lại', members: [member('phu-tung-xe')] },
    { id: 'cars', name: 'Ô tô', members: [member('o-to')] },
  ], rules);
  assert.deepEqual(names.get('home-accessories'), { vi: 'Nội thất · Đồng hồ', en: 'Home & garden · Watches' });
  assert.deepEqual(names.get('car-parts'), { vi: 'Phụ tùng ô tô', en: 'Car parts' });
  assert.deepEqual(names.get('other-parts'), { vi: 'Phụ tùng xe còn lại', en: 'Vehicle parts (other types)' });
  assert.deepEqual(names.get('cars'), { vi: 'Ô tô', en: 'Cars' }, 'không gộp thành danh mục cha khi chưa đủ mọi danh mục con');
});

test('missing English labels fall back to the admin name only', () => {
  const names = quotaGroupNames([
    { id: 'unknown', name: 'Lạ', members: [member('khong-co')] },
    { id: 'empty', name: 'Trống', members: [] },
  ], rules);
  assert.deepEqual(names.get('unknown'), { vi: 'Lạ' });
  assert.deepEqual(names.get('empty'), { vi: 'Trống' });
});
