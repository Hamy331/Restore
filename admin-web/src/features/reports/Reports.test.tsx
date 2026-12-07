// @vitest-environment jsdom
import '../../test/dom';
import { afterEach, expect, it, vi } from 'vitest';
import { cleanup, render, screen } from '@testing-library/react';
import { WorkspaceContext } from '../../app/workspace';
import type { Session } from '../../shared/api/session';
import { Review, type Report } from './Reports';

afterEach(cleanup);

const report = (targetType: Report['targetType']): Report => ({
  id: 'r1',
  reporterId: 'u2',
  reporter: { fullName: 'Người Báo', email: 'bao@example.com' },
  targetId: 't1',
  targetType,
  reason: 'Lừa đảo',
  evidence: '',
  status: 'OPEN',
  updatedAt: '2026-11-22T00:00:00Z',
  createdAt: '2026-11-22T00:00:00Z',
});

function open(targetType: Report['targetType'], target: unknown) {
  const call = vi.fn().mockResolvedValue(target);
  // Ảnh bài viết tải qua phiên: trả byte rỗng để không gọi mạng
  const feedImage = vi.fn().mockResolvedValue({ blob: new Blob() });
  render(
    <WorkspaceContext.Provider value={{ canOpen: () => true, can: () => true, openSection: () => {}, filter: '' }}>
      <Review report={report(targetType)} session={{ call, feedImage } as unknown as Session} close={() => {}} reload={() => {}} />
    </WorkspaceContext.Provider>,
  );
}

it('người dùng bị báo cáo: bấm được để mở hồ sơ, trạng thái bằng tiếng Việt', async () => {
  open('USER', { fullName: 'Kẻ Gian', email: 'gian@example.com', status: 'SUSPENDED', updatedAt: '' });
  expect(await screen.findByRole('button', { name: 'Kẻ Gian · gian@example.com' })).toBeTruthy();
  expect(screen.getByText(/Tạm khóa$/)).toBeTruthy();
});

it('tác giả bài viết bị báo cáo: bấm được và không hiện mã trạng thái thô', async () => {
  open('FEED_POST', {
    id: 'p1',
    text: 'Bán hàng giả',
    media: [
      { type: 'IMAGE', url: '/api/v1/media/feeds/u3_12345678-1234-1234-1234-123456789012.jpg' },
      { type: 'VIDEO', url: '/api/v1/media/feed-videos/u3_12345678-1234-1234-1234-123456789012.mp4' },
    ],
    createdAt: '2026-11-22T00:00:00Z',
    updatedAt: '2026-11-22T00:00:00Z',
    author: { id: 'u3', fullName: 'Tác Giả', email: 'tacgia@example.com', status: 'ACTIVE' },
  });
  expect(await screen.findByRole('button', { name: 'Tác Giả · tacgia@example.com' })).toBeTruthy();
  expect(screen.queryByText(/ACTIVE/)).toBeNull();
  expect(screen.getByText(/Hoạt động/)).toBeTruthy();
  const video = screen.getByLabelText('Video 2 trong bài viết bị báo cáo') as HTMLVideoElement;
  expect(video.src).toMatch(/\/api\/v1\/media\/feed-videos\/u3_/);
  expect(video.controls).toBe(true);
});
