// @vitest-environment jsdom
import '../../test/dom';
import { afterEach, expect, it, vi } from 'vitest';
import { cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react';
import type { Session } from '../../shared/api/session';
import { multiplier, planLimit } from './pricingTypes';
import { QuotaGroups } from './QuotaGroups';
import { ServicePrices } from './ServicePrices';
import { ProfessionalSettings } from './ProfessionalSettings';

afterEach(cleanup);

it('admin chỉnh hạn mức poster của Professional và lưu cùng cấu hình hiện tại', async () => {
  const config = { monthlyPrice: '99000', minMonths: 3, trialDays: 30, businessDiscountPercent: 3,
    posterActiveLimit: 2, posterMonthlyLimit: 4, updatedAt: '2026-11-30T00:00:00Z' };
  const call = vi.fn().mockResolvedValue(config);
  const put = vi.fn().mockResolvedValue({});
  render(<ProfessionalSettings session={{ call, put } as unknown as Session} />);
  const active = await screen.findByLabelText('Poster chạy hoặc chờ duyệt cùng lúc');
  expect((active as HTMLInputElement).value).toBe('2');
  fireEvent.change(active, { target: { value: '3' } });
  fireEvent.change(screen.getByLabelText('Poster gửi duyệt mỗi tháng'), { target: { value: '8' } });
  fireEvent.click(screen.getByRole('button', { name: 'Lưu cấu hình' }));
  await waitFor(() => expect(put).toHaveBeenCalledWith('/admin/professional-config', {
    monthlyPrice: '99000', minMonths: 3, trialDays: 30, businessDiscountPercent: 3,
    posterActiveLimit: 3, posterMonthlyLimit: 8,
  }));
});

const pricing = {
  groups: [
    { id: 'vehicles', name: 'Xe cộ', sortOrder: 1 },
    { id: 'other', name: 'Các ngành còn lại', sortOrder: 3 },
  ],
  prices: [
    { service: 'BUMP_1D', pricingGroupId: 'vehicles', price: '20000', active: true },
    { service: 'BUMP_1D', pricingGroupId: 'other', price: '9000', active: true },
  ],
  categories: [
    { id: 'vehicles', name: 'Xe cộ', active: true, pricingGroupId: 'vehicles', displayDays: 30, maxDisplayDays: 180 },
  ],
};

it('hạn mức theo gói: gốc × hệ số, làm tròn xuống', () => {
  expect([100, 150, 200, 300].map((p) => planLimit(25, p))).toEqual([25, 37, 50, 75]);
  expect(multiplier(150)).toBe('×1,5');
});

it('bảng giá chỉ gửi ô đã sửa, chuyên mục lưu nhóm ngành và thời hạn', async () => {
  const call = vi.fn().mockResolvedValue(pricing);
  const put = vi.fn().mockResolvedValue({});
  render(<ServicePrices session={{ call, put } as unknown as Session} />);
  const bump = (await screen.findByLabelText('Đẩy 24 giờ – Các ngành còn lại')) as HTMLInputElement;
  expect(bump.value).toBe('9.000');

  fireEvent.change(bump, { target: { value: '10.000' } });
  fireEvent.click(await screen.findByRole('button', { name: 'Lưu 1 thay đổi' }));
  await waitFor(() =>
    expect(put).toHaveBeenCalledWith('/admin/service-prices', {
      prices: [{ service: 'BUMP_1D', pricingGroupId: 'other', price: '10000', active: true }],
    }),
  );

  // Lưu xong bảng giá tải lại dữ liệu, chờ bảng chuyên mục hiện lại
  fireEvent.change(await screen.findByLabelText('Thời hạn cơ bản của Xe cộ'), { target: { value: '35' } });
  fireEvent.click(screen.getByRole('button', { name: 'Lưu' }));
  await waitFor(() =>
    expect(put).toHaveBeenCalledWith('/admin/pricing-categories/vehicles', {
      pricingGroupId: 'vehicles', displayDays: 35, maxDisplayDays: 180,
    }),
  );
});

it('nhóm hạn mức hiện hạn mức từng gói và danh mục con chưa có nhóm', async () => {
  const call = vi.fn((path: string) =>
    Promise.resolve(
      path === '/admin/quota-groups'
        ? {
            groups: [
              {
                id: 'car-parts', name: 'Phụ tùng ô tô', baseLimit: 25, cycleMonths: 1, sortOrder: 3,
                members: [{ subcategoryId: 'phu-tung-xe', attributeKey: 'part_type', attributeValue: 'car' }],
              },
            ],
            subcategories: [
              { id: 'phu-tung-xe', name: 'Phụ tùng xe', categoryId: 'vehicles', categoryName: 'Xe cộ', active: true },
              { id: 'sach', name: 'Sách', categoryId: 'hobbies', categoryName: 'Sở thích', active: true },
            ],
            unassigned: ['sach'],
          }
        : [
            { id: 'personal', name: 'Miễn phí', quotaMultiplierPercent: 100, priorityLevel: 0, active: true },
            { id: 'pro', name: 'Pro', quotaMultiplierPercent: 300, priorityLevel: 3, active: true },
          ],
    ),
  );
  render(<QuotaGroups session={{ call } as unknown as Session} />);
  expect(await screen.findByText('Phụ tùng xe (part_type = car)')).toBeTruthy();
  expect(screen.getByText('75')).toBeTruthy();
  expect(screen.getByText('Sách')).toBeTruthy();
});
