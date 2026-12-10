// @vitest-environment jsdom
import '../../test/dom';
import { afterEach, expect, it, vi } from 'vitest';
import { cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react';
import { WorkspaceContext } from '../../app/workspace';
import { ApiError, type Session } from '../../shared/api/session';
import { Tickets, ticketsPath } from './Tickets';

afterEach(cleanup);

const ticket = {
  id: 't1',
  subject: 'Không đăng được tin',
  userId: 'u1',
  status: 'OPEN',
  updatedAt: '2026-11-21T08:00:00Z',
  awaitingAdmin: true,
  sender: { fullName: 'Ngô Tường Phát', email: 'phat@example.com' },
  messages: [
    { id: 'm1', isAdmin: false, content: 'Ứng dụng báo lỗi khi đăng.', createdAt: '2026-11-21T07:00:00Z' },
  ],
};
const answered = {
  ...ticket,
  id: 't2',
  subject: 'Hỏi về Xu',
  awaitingAdmin: false,
  messages: [...ticket.messages, { id: 'm2', isAdmin: true, content: 'Bạn thử lại nhé.', createdAt: '2026-11-21T09:00:00Z' }],
};

function open(filter = '', call = vi.fn().mockResolvedValue({ items: [ticket, answered], total: 2, page: 1 })) {
  render(
    <WorkspaceContext.Provider value={{ canOpen: () => true, can: () => true, openSection: () => {}, filter }}>
      <Tickets session={{ call } as unknown as Session} />
    </WorkspaceContext.Provider>,
  );
  return call;
}

it('mở từ menu (không có bộ lọc) thì chỉ xem yêu cầu đang mở', async () => {
  const call = open();
  await waitFor(() => expect(call).toHaveBeenCalledWith('/admin/tickets?status=OPEN&page=1'));
  expect((await screen.findAllByText('Ngô Tường Phát · phat@example.com')).length).toBeGreaterThan(0);
});

it('bộ lọc trên URL được dùng, giá trị lạ thì về Đang mở', async () => {
  const resolved = open('RESOLVED');
  await waitFor(() => expect(resolved).toHaveBeenCalledWith('/admin/tickets?status=RESOLVED&page=1'));
  cleanup();
  const junk = open('rac');
  await waitFor(() => expect(junk).toHaveBeenCalledWith('/admin/tickets?status=OPEN&page=1'));
});

it('chọn Tất cả thì bỏ lọc trạng thái', async () => {
  const call = open();
  fireEvent.click(await screen.findByText('Tất cả'));
  await waitFor(() => expect(call).toHaveBeenLastCalledWith('/admin/tickets?page=1'));
});

it('ô tìm gửi q kèm trạng thái', async () => {
  expect(ticketsPath('OPEN', '  phat ')).toBe('/admin/tickets?status=OPEN&q=phat');
  expect(ticketsPath('', '')).toBe('/admin/tickets');
  const call = open();
  const search = await screen.findByLabelText('Tìm yêu cầu');
  fireEvent.change(search, { target: { value: 'phat@example.com' } });
  fireEvent.keyDown(search, { key: 'Enter', code: 'Enter', keyCode: 13 });
  await waitFor(() =>
    expect(call).toHaveBeenLastCalledWith('/admin/tickets?status=OPEN&q=phat%40example.com&page=1'),
  );
});

it('danh sách có nhãn Chờ trả lời / Đã trả lời, bấm để xem hội thoại', async () => {
  open();
  const list = await screen.findByRole('complementary', { name: 'Danh sách yêu cầu' });
  expect(await within(list).findByText('Chờ trả lời')).toBeTruthy();
  expect(within(list).getByText('Đã trả lời')).toBeTruthy();
  const thread = screen.getByRole('region', { name: 'Hội thoại hỗ trợ' });
  expect(within(thread).getByRole('heading', { name: 'Không đăng được tin' })).toBeTruthy();
  fireEvent.click(within(list).getByText('Hỏi về Xu'));
  expect(await within(screen.getByRole('region', { name: 'Hội thoại hỗ trợ' })).findByText('Bạn thử lại nhé.')).toBeTruthy();
});

it('Gửi và đánh dấu đã giải quyết gửi resolve: true cùng updatedAt đã đọc', async () => {
  const call = open();
  const box = await screen.findByLabelText('Nội dung trả lời');
  fireEvent.change(box, { target: { value: '  Bạn cập nhật ứng dụng nhé. ' } });
  fireEvent.click(screen.getByRole('button', { name: 'Gửi và đánh dấu đã giải quyết' }));
  await waitFor(() =>
    expect(call).toHaveBeenCalledWith('/admin/tickets/t1/reply', {
      updatedAt: ticket.updatedAt,
      content: 'Bạn cập nhật ứng dụng nhé.',
      resolve: true,
    }),
  );
});

it('Gửi trả lời không đóng yêu cầu; ô trống thì không gửi được', async () => {
  const call = open();
  const send = await screen.findByRole('button', { name: 'Gửi trả lời' });
  expect(send.hasAttribute('disabled')).toBe(true);
  fireEvent.change(screen.getByLabelText('Nội dung trả lời'), { target: { value: 'Đã nhận' } });
  fireEvent.click(screen.getByRole('button', { name: 'Gửi trả lời' }));
  await waitFor(() =>
    expect(call).toHaveBeenCalledWith('/admin/tickets/t1/reply', { updatedAt: ticket.updatedAt, content: 'Đã nhận' }),
  );
});

it('ảnh người dùng đính kèm tải qua session ở khu support', async () => {
  const withImages = {
    ...ticket,
    messages: [{ ...ticket.messages[0], images: ['/api/v1/media/support/u1_a.jpg', '/api/v1/media/support/u1_b.jpg'] }],
  };
  const uploadedImage = vi.fn().mockResolvedValue({ url: 'https://cdn.example/x.jpg' });
  render(
    <WorkspaceContext.Provider value={{ canOpen: () => true, can: () => true, openSection: () => {}, filter: '' }}>
      <Tickets
        session={
          {
            call: vi.fn().mockResolvedValue({ items: [withImages], total: 1, page: 1 }),
            uploadedImage,
          } as unknown as Session
        }
      />
    </WorkspaceContext.Provider>,
  );
  expect(await screen.findByAltText('Ảnh đính kèm 2')).toBeTruthy();
  expect(uploadedImage).toHaveBeenCalledWith('support', 'u1_a.jpg');
  expect(uploadedImage).toHaveBeenCalledWith('support', 'u1_b.jpg');
});

it('Enter gửi trả lời, Shift + Enter không gửi', async () => {
  const call = open();
  const box = await screen.findByLabelText('Nội dung trả lời');
  fireEvent.keyDown(box, { key: 'Enter', code: 'Enter', keyCode: 13 });
  fireEvent.change(box, { target: { value: 'Dòng một' } });
  fireEvent.keyDown(box, { key: 'Enter', code: 'Enter', keyCode: 13, shiftKey: true });
  expect(call).not.toHaveBeenCalledWith('/admin/tickets/t1/reply', expect.anything());
  fireEvent.keyDown(box, { key: 'Enter', code: 'Enter', keyCode: 13 });
  await waitFor(() =>
    expect(call).toHaveBeenCalledWith('/admin/tickets/t1/reply', { updatedAt: ticket.updatedAt, content: 'Dòng một' }),
  );
});

it('dữ liệu cũ (409) thì báo, tải lại danh sách và giữ chữ đang soạn', async () => {
  const call = vi.fn((path: string) =>
    path.endsWith('/reply')
      ? Promise.reject(new ApiError(409, 'Dữ liệu đã đổi. Tải lại trước khi thao tác.', 'ADMIN_STALE'))
      : Promise.resolve({ items: [ticket], total: 1, page: 1 }),
  );
  open('', call as never);
  const box = await screen.findByLabelText('Nội dung trả lời');
  fireEvent.change(box, { target: { value: 'Đang soạn dở' } });
  fireEvent.click(screen.getByRole('button', { name: 'Gửi trả lời' }));
  expect(await screen.findByText('Đã tải lại yêu cầu. Xem tin mới rồi gửi lại.')).toBeTruthy();
  await waitFor(() => expect(call.mock.calls.filter(([p]) => p.startsWith('/admin/tickets?')).length).toBe(2));
  expect((screen.getByLabelText('Nội dung trả lời') as HTMLTextAreaElement).value).toBe('Đang soạn dở');
});

it('yêu cầu đã giải quyết thì khoá ô trả lời, có nút Mở lại yêu cầu', async () => {
  const call = open('RESOLVED', vi.fn().mockResolvedValue({ items: [{ ...answered, status: 'RESOLVED' }], total: 1, page: 1 }));
  fireEvent.click(await screen.findByRole('button', { name: 'Mở lại yêu cầu' }));
  expect(screen.queryByLabelText('Nội dung trả lời')).toBeNull();
  await waitFor(() =>
    expect(call).toHaveBeenCalledWith('/admin/tickets/t2/status', { updatedAt: ticket.updatedAt, status: 'OPEN' }),
  );
});
