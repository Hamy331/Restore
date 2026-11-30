// @vitest-environment jsdom
import '../../test/dom';
import { afterEach, expect, it, vi } from 'vitest';
import { cleanup, render, screen } from '@testing-library/react';
import type { Session } from '../../shared/api/session';
import { Orders } from './Orders';

afterEach(cleanup);

it('lịch sử quảng bá giữ đơn cũ và bộ lọc nhưng không còn nút duyệt hay từ chối', async () => {
  const call = vi.fn().mockResolvedValue({ items: [{ id: 'old', status: 'PENDING', amount: '20000',
    createdAt: '2026-11-30T00:00:00Z', decidedAt: null, package: { name: 'Bump cũ' },
    user: { fullName: 'Người bán', email: 'seller@restore.test' }, listing: { title: 'Tin cũ' } }], total: 1 });
  render(<Orders kind="promotion" session={{ call } as unknown as Session} />);
  expect(await screen.findByText('Bump cũ')).toBeTruthy();
  expect(call).toHaveBeenCalledWith('/admin/promotion-orders?page=1&status=');
  expect(screen.queryByRole('button', { name: 'Đối soát' })).toBeNull();
  expect(screen.queryByRole('button', { name: 'Từ chối' })).toBeNull();
  expect(screen.getByLabelText('Trạng thái đơn')).toBeTruthy();
});
