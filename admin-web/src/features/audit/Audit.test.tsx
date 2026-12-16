// @vitest-environment jsdom
import '../../test/dom';
import { afterEach, expect, it, vi } from 'vitest';
import { cleanup, render, screen } from '@testing-library/react';
import { WorkspaceContext } from '../../app/workspace';
import type { Session } from '../../shared/api/session';
import { Audit } from './Audit';

afterEach(cleanup);

function open(filter: string) {
  const call = vi.fn().mockResolvedValue({ items: [], total: 0 });
  render(
    <WorkspaceContext.Provider value={{ canOpen: () => true, can: () => true, openSection: () => {}, filter }}>
      <Audit session={{ call } as unknown as Session} />
    </WorkspaceContext.Provider>,
  );
  return call;
}

it('mở từ trang khác với "<phân hệ>|<từ khoá>" thì lọc sẵn cả phân hệ lẫn từ khoá', async () => {
  const call = open('LISTING|Hệ thống');
  expect(await screen.findByText('0 bản ghi')).toBeTruthy();
  expect(call).toHaveBeenCalledWith(
    '/admin/audit?' + new URLSearchParams({ page: '1', targetType: 'LISTING', action: '', q: 'Hệ thống' }),
  );
  expect((screen.getByLabelText('Tìm nhật ký') as HTMLInputElement).value).toBe('Hệ thống');
});

it('chỉ có phân hệ thì không điền từ khoá', async () => {
  const call = open('USER');
  expect(await screen.findByText('0 bản ghi')).toBeTruthy();
  expect(call).toHaveBeenCalledWith(
    '/admin/audit?' + new URLSearchParams({ page: '1', targetType: 'USER', action: '', q: '' }),
  );
});
