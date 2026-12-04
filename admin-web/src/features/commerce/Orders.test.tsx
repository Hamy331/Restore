// @vitest-environment jsdom
import '../../test/dom';
import { afterEach, expect, it, vi } from 'vitest';
import { cleanup, render, screen } from '@testing-library/react';
import type { Session } from '../../shared/api/session';
import { Orders } from './Orders';

afterEach(cleanup);

it('đơn gói Business mặc định lọc đơn chờ và có nút đối soát, từ chối', async () => {
  const call = vi.fn().mockResolvedValue({ items: [{ id: 'order-1', status: 'PENDING', amount: '99000',
    createdAt: '2026-11-30T00:00:00Z', decidedAt: null, package: { name: 'Business Basic' },
    user: { fullName: 'Người bán', email: 'seller@restore.test' } }], total: 1 });
  render(<Orders session={{ call } as unknown as Session} />);
  expect(await screen.findByText('Business Basic')).toBeTruthy();
  expect(call).toHaveBeenCalledWith('/admin/store-orders?page=1&status=PENDING');
  expect(screen.getByRole('button', { name: 'Đối soát' })).toBeTruthy();
  expect(screen.getByRole('button', { name: 'Từ chối' })).toBeTruthy();
  expect(screen.getByLabelText('Trạng thái đơn')).toBeTruthy();
});
