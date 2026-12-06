import { expect, it } from 'vitest';
import { allowed, movedSections, sections } from './navigation';

it('menu xếp theo nhóm: Tổng quan, Cần xử lý, Kinh doanh, Dữ liệu, Hệ thống', () => {
  const groups = [...new Set(sections.map((s) => s.group))];
  expect(groups).toEqual(['', 'Cần xử lý', 'Kinh doanh', 'Dữ liệu', 'Hệ thống']);
  expect(sections.filter((s) => s.group === 'Cần xử lý').map((s) => s.key)).toEqual([
    'listings',
    'reports',
    'tickets',
    'partnerApplications',
    'partnerPosters',
    'stores',
  ]);
  expect(sections.filter((s) => s.group === 'Hệ thống').map((s) => s.key)).toEqual(['ai', 'audit']);
});

it('Kho tri thức không còn là mục riêng, link cũ chuyển sang tab trong trang AI', () => {
  expect(sections.some((s) => s.key === 'knowledge')).toBe(false);
  expect(movedSections.knowledge).toEqual({ key: 'ai', filter: 'knowledge' });
});

it('mục AI mở được với ai:manage hoặc content:manage', () => {
  const ai = sections.find((s) => s.key === 'ai')!;
  expect(allowed(ai.permission, ['admin:access', 'ai:manage'])).toBe(true);
  expect(allowed(ai.permission, ['admin:access', 'content:manage'])).toBe(true);
  expect(allowed(ai.permission, ['admin:access'])).toBe(false);
  expect(allowed('user:manage', ['user:manage'])).toBe(true);
});

it('mô tả mục dùng tên "tài khoản chuyên nghiệp", không còn "Professional"', () => {
  expect(sections.filter((s) => /Professional/.test(s.detail))).toEqual([]);
});
