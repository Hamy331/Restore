// @vitest-environment jsdom
import '../../test/dom';
import { afterEach, expect, it, vi } from 'vitest';
import { cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react';
import { WorkspaceContext } from '../../app/workspace';
import type { Session } from '../../shared/api/session';
import { AiSettings, toPrices } from './AiSettings';
import { AiUsage, bucketKeys } from './AiUsage';
import type { AiConfig, AiSummary } from './aiTypes';

afterEach(cleanup);

const summary: AiSummary = {
  range: '7d',
  since: '2026-11-26T03:00:00.000Z',
  bucket: 'day',
  usdToVnd: 25000,
  totals: {
    calls: 120,
    tokens: 1_250_000,
    costVnd: 48_500,
    errors: 6,
    errorRate: 5,
    errorsByStatus: [{ status: 'USER_RATE_LIMIT', count: 6 }],
  },
  series: [
    { at: '2026-12-03', feature: 'compose', calls: 30, costVnd: 20_000 },
    { at: '2026-12-03', feature: 'chat', calls: 10, costVnd: 3_000 },
  ],
  features: [{ feature: 'compose', calls: 80, tokens: 900_000, costVnd: 40_000, errors: 2, latencyMs: 4200 }],
  compose: {
    suggestions: 70, matched: 60, applied: 45, appliedRate: 75, mismatch: 7, mismatchRate: 10,
    prohibited: 3, prohibitedRate: 4.3, avgFilledFields: 3.5,
  },
  review: { verdicts: { OK: 40, SUSPECT: 5, UNKNOWN: 1 }, autoApproved: 30, autoRefused: 4, checked: 12, overrides: 2, overrideRate: 16.7 },
  assisted: {
    listings: 20, totalListings: 90,
    withAi: { approved: 18, decided: 20, approvalRate: 90 },
    withoutAi: { approved: 50, decided: 70, approvalRate: 71.4 },
  },
  topUsers: [{ id: 'u1', fullName: 'Người Bán', email: 'ban@example.com', calls: 40, tokens: 300_000, costVnd: 12_000, limited: 6 }],
  unpricedModels: ['gemini-embedding-001'],
};

const workspace = () => ({ canOpen: () => true, can: () => true, openSection: vi.fn(), filter: '' });

it('ô biểu đồ theo ngày kết thúc ở hôm nay (giờ Việt Nam), 24 giờ thì theo giờ', () => {
  const days = bucketKeys(summary);
  expect(days).toHaveLength(7);
  expect(days.at(-1)).toBe('2026-12-03');
  const hours = bucketKeys({ range: '1d', since: '2026-12-02T03:00:00.000Z', bucket: 'hour' });
  expect(hours).toHaveLength(24);
  expect(hours.at(-1)).toBe('2026-12-03T10');
});

it('trang chi phí hiện số tổng, hiệu quả, người dùng nhiều nhất và đổi khoảng thời gian', async () => {
  const call = vi.fn().mockResolvedValue(summary);
  const onOpenSettings = vi.fn();
  render(
    <WorkspaceContext.Provider value={workspace()}>
      <AiUsage session={{ call } as unknown as Session} onOpenSettings={onOpenSettings} />
    </WorkspaceContext.Provider>,
  );
  expect(await screen.findByText('Lượt gọi AI')).toBeTruthy();
  expect(call).toHaveBeenCalledWith('/admin/ai/summary?range=7d');
  expect(screen.getByText('1,3 triệu')).toBeTruthy();
  expect(screen.getByText('Người dùng gọi quá nhiều: 6')).toBeTruthy();
  expect(screen.getByText('75% (45/60)')).toBeTruthy();
  expect(screen.getByText('16,7% (2/12)')).toBeTruthy();
  expect(screen.getByRole('button', { name: 'Người Bán · ban@example.com' })).toBeTruthy();
  expect(screen.getByLabelText('03/12 · 40 lượt')).toBeTruthy();

  // Model chưa có giá: nhắc điền bảng giá
  fireEvent.click(screen.getByRole('button', { name: 'Điền bảng giá' }));
  expect(onOpenSettings).toHaveBeenCalled();

  fireEvent.click(screen.getByText('30 ngày'));
  await waitFor(() => expect(call).toHaveBeenLastCalledWith('/admin/ai/summary?range=30d'));
});

it('xem danh sách tin admin quyết định ngược AI', async () => {
  const call = vi.fn((path: string) =>
    Promise.resolve(
      path.startsWith('/admin/ai/review-overrides')
        ? {
            items: [
              {
                id: 'a1', action: 'REMOVE', reason: 'Hàng giả', createdAt: '2026-12-02T08:00:00Z', aiVerdict: 'OK',
                aiReason: 'Ảnh túi xách bình thường', listingId: 'l1', title: 'Túi hiệu', image: null, status: 'REJECTED',
                actor: { id: 'ad', fullName: 'Quản trị', email: 'admin@example.com' },
              },
            ],
            total: 1,
          }
        : summary,
    ),
  );
  render(
    <WorkspaceContext.Provider value={workspace()}>
      <AiUsage session={{ call } as unknown as Session} onOpenSettings={() => {}} />
    </WorkspaceContext.Provider>,
  );
  fireEvent.click(await screen.findByRole('button', { name: 'Xem 2 tin admin đảo kết quả AI' }));
  const drawer = await screen.findByRole('dialog');
  expect(await within(drawer).findByText('Túi hiệu')).toBeTruthy();
  expect(call).toHaveBeenCalledWith('/admin/ai/review-overrides?range=7d&page=1');
  expect(within(drawer).getByText('AI thấy bình thường')).toBeTruthy();
  expect(within(drawer).getByText('Ảnh túi xách bình thường')).toBeTruthy();
  expect(within(drawer).getByText('Gỡ bỏ')).toBeTruthy();
});

it('bảng giá chỉ gửi model đã điền đủ hai giá', () => {
  expect(
    toPrices([
      { model: ' gemini-2.5-flash ', input: 0.3, output: 2.5 },
      { model: 'gemini-embedding-001', input: null, output: null },
      { model: '', input: 1, output: 1 },
    ]),
  ).toEqual({ 'gemini-2.5-flash': { input: 0.3, output: 2.5 } });
});

it('tắt AI soạn tin và điền giá model mới rồi lưu', async () => {
  const config: AiConfig = {
    composeEnabled: true, assistantEnabled: true, reviewEnabled: true, usdToVnd: 25000,
    prices: { 'gemini-2.5-flash': { input: 0.3, output: 2.5 } },
    updatedAt: null, aiConfigured: true, models: ['gemini-2.5-flash', 'gemini-embedding-001'],
  };
  const call = vi.fn().mockResolvedValue(config);
  const put = vi.fn().mockResolvedValue(config);
  render(<AiSettings session={{ call, put } as unknown as Session} />);
  fireEvent.click(await screen.findByRole('switch', { name: 'AI soạn tin' }));
  fireEvent.change(screen.getByLabelText('Giá đầu vào gemini-embedding-001'), { target: { value: '0.15' } });
  fireEvent.change(screen.getByLabelText('Giá trả lời gemini-embedding-001'), { target: { value: '0' } });
  fireEvent.click(screen.getByRole('button', { name: 'Lưu cấu hình AI' }));
  await waitFor(() =>
    expect(put).toHaveBeenCalledWith('/admin/ai/config', {
      composeEnabled: false, assistantEnabled: true, reviewEnabled: true, usdToVnd: 25000,
      prices: { 'gemini-2.5-flash': { input: 0.3, output: 2.5 }, 'gemini-embedding-001': { input: 0.15, output: 0 } },
    }),
  );
  expect(await screen.findByText('Đã lưu cấu hình AI.')).toBeTruthy();
});
