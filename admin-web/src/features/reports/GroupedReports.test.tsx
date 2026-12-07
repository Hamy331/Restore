// @vitest-environment jsdom
import '../../test/dom';
import { afterEach, expect, it, vi } from 'vitest';
import { cleanup, render, waitFor } from '@testing-library/react';
import type { Session } from '../../shared/api/session';
import { GroupedReports } from './GroupedReports';

afterEach(cleanup);

it('hàng chờ mặc định gồm mọi loại đối tượng, khớp số "Báo cáo đang mở" ở Tổng quan', async () => {
  const call = vi.fn().mockResolvedValue({ items: [], total: 0, page: 1, limit: 20, asOf: '2026-12-08T00:00:00Z' });
  render(<GroupedReports session={{ call } as unknown as Session} reasons={[]} revision={0} review={() => {}} />);
  await waitFor(() => expect(call).toHaveBeenCalled());
  const path = String(call.mock.calls[0][0]);
  expect(path).toContain('/admin/report-groups?');
  expect(path).toContain('status=OPEN');
  expect(path).not.toContain('targetType');
});
