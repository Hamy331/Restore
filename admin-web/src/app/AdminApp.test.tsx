// @vitest-environment jsdom
import '../test/dom';
import { afterEach, beforeEach, expect, it, vi } from 'vitest';
import { cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react';
import { AdminApp } from './AdminApp';

const ok = (data: unknown) => new Response(JSON.stringify({ success: true, data }), { status: 200 });
const fail = (status: number) =>
  new Response(JSON.stringify({ success: false, error: 'Lỗi ' + status }), { status });
let permissions: string[];
let cookie: string | undefined; // cookie refresh httpOnly mà trình duyệt giữ

beforeEach(() => {
  cookie = undefined;
  sessionStorage.clear();
  window.location.hash = '';
  permissions = ['admin:access', 'content:manage'];
  // Máy chủ giả: chỉ trả những API màn hình cần, còn lại báo lỗi để mục hiện thông báo lỗi
  vi.stubGlobal(
    'fetch',
    vi.fn(async (url: string) => {
      const path = url.replace('/api/v1', '');
      if (path === '/auth/login') {
        cookie = 'r1';
        return ok({ accessToken: 'a1' });
      }
      if (path === '/auth/refresh') return cookie ? ok({ accessToken: 'a2' }) : fail(401);
      if (path === '/auth/logout') {
        cookie = undefined;
        return ok(null);
      }
      if (path === '/admin/me') return ok({ fullName: 'Quản trị', email: 'a@restore.test', permissions });
      if (path.startsWith('/admin/knowledge?')) return ok({ items: [], total: 0, page: 1 });
      if (path === '/admin/badges') return ok({ tickets: 3, listings: 0 });
      return fail(503);
    }),
  );
});
afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

const heading = async (text: string) =>
  expect(await screen.findByRole('heading', { level: 1, name: text })).toBeTruthy();
// Kho tri thức nằm trong trang AI: link cũ #knowledge mở thẳng tab đó
const knowledgeTab = async () => {
  await heading('AI và kho tri thức');
  expect((await screen.findByRole('tab', { name: 'Kho tri thức' })).getAttribute('aria-selected')).toBe(
    'true',
  );
};

it('chưa đăng nhập thì hiện form đăng nhập', async () => {
  render(<AdminApp />);
  expect(await screen.findByText('Đăng nhập quản trị')).toBeTruthy();
});

it('đăng nhập xong lưu phiên và mở đúng mục trên URL', async () => {
  window.location.hash = '#knowledge';
  render(<AdminApp />);
  fireEvent.change(await screen.findByLabelText('Email'), { target: { value: 'a@restore.test' } });
  fireEvent.change(screen.getByLabelText('Mật khẩu'), { target: { value: 'x' } });
  fireEvent.click(screen.getByRole('button', { name: 'Đăng nhập' }));
  await knowledgeTab();
  expect(cookie).toBe('r1');
});

it('tải lại trang thì mở lại phiên đã lưu, không hỏi đăng nhập', async () => {
  cookie = 'r1';
  window.location.hash = '#knowledge';
  render(<AdminApp />);
  await knowledgeTab();
  expect(screen.queryByText('Đăng nhập quản trị')).toBeNull();
});

it('trang AI chỉ hiện tab đúng quyền: có content:manage mà không có ai:manage thì chỉ thấy Kho tri thức', async () => {
  cookie = 'r1';
  window.location.hash = '#ai';
  render(<AdminApp />);
  await knowledgeTab();
  expect(screen.queryByRole('tab', { name: 'Chi phí và hiệu quả' })).toBeNull();
  expect(screen.queryByRole('tab', { name: 'Cấu hình' })).toBeNull();
});

it('có ai:manage mà không có content:manage thì trang AI không có tab Kho tri thức', async () => {
  permissions = ['admin:access', 'ai:manage'];
  cookie = 'r1';
  window.location.hash = '#ai';
  render(<AdminApp />);
  await heading('AI và kho tri thức');
  expect(await screen.findByRole('tab', { name: 'Chi phí và hiệu quả' })).toBeTruthy();
  expect(screen.queryByRole('tab', { name: 'Kho tri thức' })).toBeNull();
});

it('mục không có quyền trên URL thì về Tổng quan', async () => {
  permissions = ['admin:access'];
  cookie = 'r1';
  window.location.hash = '#knowledge';
  render(<AdminApp />);
  await heading('Tổng quan');
});

it('đăng xuất thì xoá cookie phiên và quay về form đăng nhập', async () => {
  cookie = 'r1';
  render(<AdminApp />);
  await heading('Tổng quan');
  fireEvent.click(screen.getByRole('button', { name: 'Đăng xuất' }));
  expect(await screen.findByText('Đăng nhập quản trị')).toBeTruthy();
  await waitFor(() => expect(cookie).toBeUndefined());
});

it('menu hiện số việc đang chờ cạnh mục, số 0 thì ẩn', async () => {
  cookie = 'r1';
  render(<AdminApp />);
  await heading('Tổng quan');
  fireEvent.click(screen.getByRole('button', { name: 'Mở menu quản trị' }));
  const support = await screen.findByRole('menuitem', { name: /Hỗ trợ/ });
  await waitFor(() => expect(support.textContent).toContain('3'));
  expect(support.querySelector('.ant-badge-count')).toBeTruthy();
});
