// @vitest-environment jsdom
import '../../test/dom';
import { afterEach, expect, it, vi } from 'vitest';
import { cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react';
import type { Session } from '../../shared/api/session';
import { multiplier, planLimit } from './pricingTypes';
import { QuotaGroups } from './QuotaGroups';
import { ServicePrices } from './ServicePrices';
import { ProfessionalSettings } from './ProfessionalSettings';
import { BusinessPlans } from './BusinessPlans';

afterEach(cleanup);

it('admin chỉnh giá và hạn mức poster Đối tác, lưu cùng cấu hình Professional hiện tại (không còn dùng thử)', async () => {
  const config = { monthlyPrice: '59000', minMonths: 1, businessDiscountPercent: 7, partnerBusinessDiscountPercent: 10,
    posterActiveLimit: 2, posterMonthlyLimit: 4, posterHomeSlots: 5, posterPrice3d: 150000, posterPrice7d: 315000, posterPrice14d: 560000, updatedAt: '2026-11-30T00:00:00Z' };
  const call = vi.fn().mockResolvedValue(config);
  const put = vi.fn().mockResolvedValue({});
  render(<ProfessionalSettings session={{ call, put } as unknown as Session} />);
  const active = await screen.findByLabelText('Poster chạy hoặc chờ duyệt cùng lúc (mỗi Đối tác)');
  expect((active as HTMLInputElement).value).toBe('2');
  expect(screen.queryByLabelText(/dùng thử/)).toBeNull();
  fireEvent.change(active, { target: { value: '1' } });
  fireEvent.change(screen.getByLabelText('Poster gửi duyệt mỗi tháng (mỗi Đối tác)'), { target: { value: '3' } });
  fireEvent.change(screen.getByLabelText('Giá gói 7 ngày (xu, 1 xu = 1đ)'), { target: { value: '350000' } });
  fireEvent.change(screen.getByLabelText('Giảm giá khi Đối tác mua gói Business (%)'), { target: { value: '12' } });
  expect(screen.getByLabelText('Số tháng trả trước tối thiểu (tối đa 12)').getAttribute('aria-valuemax')).toBe('12');
  fireEvent.click(screen.getByRole('button', { name: 'Lưu cấu hình' }));
  await waitFor(() => expect(put).toHaveBeenCalledWith('/admin/professional-config', {
    monthlyPrice: '59000', minMonths: 1, businessDiscountPercent: 7, partnerBusinessDiscountPercent: 12, posterHomeSlots: 5,
    posterPrice3d: 150000, posterPrice7d: 350000, posterPrice14d: 560000, posterActiveLimit: 1, posterMonthlyLimit: 3,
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
    { service: 'DISPLAY_15D', pricingGroupId: 'other', price: '4000', active: true },
  ],
  categories: [
    { id: 'vehicles', name: 'Xe cộ', active: true, pricingGroupId: 'vehicles' },
  ],
};

it('hạn mức theo gói: gốc × hệ số, làm tròn xuống', () => {
  expect([100, 150, 200, 300].map((p) => planLimit(25, p))).toEqual([25, 37, 50, 75]);
  expect(multiplier(150)).toBe('×1,5');
});

it('bảng giá chỉ gửi ô đã sửa, có gia hạn 15 ngày; chuyên mục chỉ lưu nhóm ngành', async () => {
  const call = vi.fn().mockResolvedValue(pricing);
  const put = vi.fn().mockResolvedValue({});
  render(<ServicePrices session={{ call, put } as unknown as Session} />);
  const bump = (await screen.findByLabelText('Đẩy 24 giờ – Các ngành còn lại')) as HTMLInputElement;
  expect(bump.value).toBe('9.000');
  expect(((await screen.findByLabelText('Thêm 15 ngày – Các ngành còn lại')) as HTMLInputElement).value).toBe('4.000');
  expect(screen.queryByLabelText('Thêm 60 ngày – Các ngành còn lại')).toBeNull();

  fireEvent.change(bump, { target: { value: '10.000' } });
  fireEvent.click(await screen.findByRole('button', { name: 'Lưu 1 thay đổi' }));
  await waitFor(() =>
    expect(put).toHaveBeenCalledWith('/admin/service-prices', {
      prices: [{ service: 'BUMP_1D', pricingGroupId: 'other', price: '10000', active: true }],
    }),
  );

  // Lưu xong bảng giá tải lại dữ liệu, chờ bảng chuyên mục hiện lại
  fireEvent.mouseDown(await screen.findByRole('combobox', { name: 'Nhóm ngành của Xe cộ' }));
  fireEvent.click((await screen.findAllByTitle('Các ngành còn lại')).at(-1)!);
  expect(screen.queryByLabelText('Thời hạn cơ bản của Xe cộ')).toBeNull();
  fireEvent.click(screen.getByRole('button', { name: 'Lưu' }));
  await waitFor(() =>
    expect(put).toHaveBeenCalledWith('/admin/pricing-categories/vehicles', { pricingGroupId: 'other' }),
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

it('gói Business hiện ngày hiển thị, % giảm dịch vụ và lưu đúng trường mới', async () => {
  const plan = {
    id: 'growing', tier: 'GROWING', name: 'Growing', monthlyPrice: '99000', yearlyPrice: '990000', quotaMultiplierPercent: 200,
    draftLimit: 20, priorityLevel: 2, serviceDiscountPercent: 7, displayDays: 66, active: true,
  };
  const call = vi.fn().mockResolvedValue([plan]);
  const put = vi.fn().mockResolvedValue({});
  render(<BusinessPlans session={{ call, put } as unknown as Session} />);
  expect(await screen.findByText('66 ngày')).toBeTruthy();
  expect(screen.getByText('7%')).toBeTruthy();
  fireEvent.click(screen.getByRole('button', { name: 'Sửa gói' }));
  fireEvent.change(await screen.findByLabelText('Thời hạn hiển thị ban đầu của tin (ngày)'), { target: { value: '70' } });
  fireEvent.change(screen.getByLabelText(/^Giảm giá dịch vụ/), { target: { value: '8' } });
  fireEvent.click(screen.getByRole('button', { name: /Lưu/ }));
  await waitFor(() => expect(put).toHaveBeenCalledWith('/admin/store-packages/growing', {
    name: 'Growing', monthlyPrice: '99000', yearlyPrice: '990000', quotaMultiplierPercent: 200, draftLimit: 20,
    priorityLevel: 2, serviceDiscountPercent: 8, displayDays: 70, active: true,
  }));
});
