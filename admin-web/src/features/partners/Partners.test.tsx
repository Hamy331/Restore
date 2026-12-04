// @vitest-environment jsdom
import '../../test/dom';
import { afterEach, expect, it, vi } from 'vitest';
import { cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react';
import type { Session } from '../../shared/api/session';
import { PartnerApplications, type PartnerApplication } from './PartnerApplications';
import { PartnerPosters } from './PartnerPosters';

afterEach(cleanup);

const application = (status: PartnerApplication['status']): PartnerApplication => ({
  id: 'a1',
  status,
  state: status,
  businessName: 'Hộ kinh doanh Minh Anh',
  taxCode: '0312345678',
  documentUrls: [],
  warrantyMonths: 6,
  returnDays: 15,
  termsVersion: '2026-12-partner',
  submittedAt: '2026-12-01T08:00:00Z',
  reviewedAt: null,
  rejectNote: null,
  approvedAt: status === 'APPROVED' ? '2026-12-02T08:00:00Z' : null,
  user: {
    id: 'u1', email: 'minhanh@example.com', fullName: 'Minh Anh', username: 'minhanh', phone: '0901234567',
    phoneVerified: true, status: 'ACTIVE', professionalUntil: '2027-03-01T00:00:00Z',
  },
});

function openApplications(status: PartnerApplication['status']) {
  const call = vi.fn((path: string) =>
    Promise.resolve(path.startsWith('/admin/partner-applications?') ? { pendingCount: 1, items: [application(status)] } : {}),
  );
  render(<PartnerApplications session={{ call } as unknown as Session} />);
  return call;
}

it('hồ sơ chờ duyệt hiện chính sách cam kết; duyệt gửi đúng đường dẫn', async () => {
  const call = openApplications('PENDING');
  expect(await screen.findByText('Bảo hành 6 tháng · Đổi trả 15 ngày')).toBeTruthy();
  expect(screen.getByText('Mã số thuế: 0312345678')).toBeTruthy();
  fireEvent.click(screen.getByRole('button', { name: 'Duyệt' }));
  fireEvent.click((await screen.findAllByRole('button', { name: 'Duyệt' })).at(-1)!);
  await waitFor(() => expect(call).toHaveBeenCalledWith('/admin/partner-applications/a1/approve', {}));
});

it('từ chối hồ sơ phải có lý do', async () => {
  const call = openApplications('PENDING');
  fireEvent.click(await screen.findByRole('button', { name: 'Từ chối' }));
  fireEvent.click((await screen.findAllByRole('button', { name: 'Từ chối' })).at(-1)!);
  expect(await screen.findByText('Hãy ghi lý do.')).toBeTruthy();
  expect(call).not.toHaveBeenCalledWith('/admin/partner-applications/a1/reject', expect.anything());
});

it('Đối tác đã duyệt có nút thu hồi kèm lý do', async () => {
  const call = openApplications('APPROVED');
  fireEvent.click(await screen.findByRole('button', { name: 'Thu hồi' }));
  fireEvent.change(await screen.findByLabelText('Lý do gửi người bán'), { target: { value: 'Không bảo hành như cam kết' } });
  fireEvent.click((await screen.findAllByRole('button', { name: 'Thu hồi' })).at(-1)!);
  await waitFor(() =>
    expect(call).toHaveBeenCalledWith('/admin/partner-applications/a1/revoke', { note: 'Không bảo hành như cam kết' }),
  );
});

it('poster chờ duyệt hiện gói, giá xu và Đối tác', async () => {
  const poster = {
    id: 'p1', title: 'Sale cuối tuần', imageUrl: 'assets/images/banners/x.jpg', status: 'PENDING', state: 'PENDING',
    startsAt: '2026-12-05T00:00:00Z', endsAt: '2026-12-12T00:00:00Z', days: 7, priceCredits: 315,
    rejectReason: null, rejectNote: null, reviewedAt: null, createdAt: '2026-12-04T08:00:00Z', listing: null,
    partner: { id: 'u1', email: 'minhanh@example.com', fullName: 'Minh Anh', businessName: 'Hộ kinh doanh Minh Anh', applicationStatus: 'APPROVED' },
  };
  const call = vi.fn(() => Promise.resolve({ pendingCount: 1, items: [poster] }));
  render(<PartnerPosters session={{ call } as unknown as Session} />);
  expect(await screen.findByText('Gói 7 ngày · 315 xu')).toBeTruthy();
  expect(screen.getByText('Hộ kinh doanh Minh Anh')).toBeTruthy();
  expect(screen.getByText('Mở trang cá nhân Đối tác')).toBeTruthy();
  expect(call).toHaveBeenCalledWith('/admin/partner-posters?status=PENDING');
});
