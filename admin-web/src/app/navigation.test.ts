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
    'stores',
  ]);
  expect(sections.filter((s) => s.group === 'Hệ thống').map((s) => s.key)).toEqual(['knowledge', 'audit']);
});

it('không còn trang AI (chi phí, cấu hình); link cũ #ai chuyển sang mục Kho tri thức', () => {
  expect(sections.some((s) => s.key === 'ai')).toBe(false);
  expect(movedSections.ai).toEqual({ key: 'knowledge', filter: '' });
});

it('mục Kho tri thức cần content:manage', () => {
  const knowledge = sections.find((s) => s.key === 'knowledge')!;
  expect(allowed(knowledge.permission, ['admin:access', 'content:manage'])).toBe(true);
  expect(allowed(knowledge.permission, ['admin:access', 'ai:manage'])).toBe(false);
  expect(allowed(knowledge.permission, ['admin:access'])).toBe(false);
  expect(allowed('user:manage', ['user:manage'])).toBe(true);
});

it('mô tả mục dùng tên "tài khoản chuyên nghiệp", không còn "Professional"', () => {
  expect(sections.filter((s) => /Professional/.test(s.detail))).toEqual([]);
});
