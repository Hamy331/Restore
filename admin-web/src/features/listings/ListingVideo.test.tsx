// @vitest-environment jsdom
import '../../test/dom';
import { afterEach, expect, it } from 'vitest';
import { cleanup, render, screen } from '@testing-library/react';
import { ListingVideo } from './ListingDetails';
import { listingVideoUrl } from '../../shared/api/session';

afterEach(cleanup);
const path = '/api/v1/media/listing-videos/seller_12345678-1234-1234-1234-123456789012.mp4';
it('người duyệt xem được video đã lưu và có nút điều khiển phát', () => {
  render(<ListingVideo path={path} />);
  const video = screen.getByLabelText('Video sản phẩm') as HTMLVideoElement;
  expect(video.controls).toBe(true);
  expect(video.src).toBe(listingVideoUrl(path));
  expect(video.preload).toBe('metadata');
});
it('không đưa URL ngoài kho video vào trình phát của admin', () => {
  expect(listingVideoUrl('https://other.example/video.mp4')).toBeUndefined();
  expect(listingVideoUrl(path + '?token=secret')).toBeUndefined();
  render(<ListingVideo path="/api/v1/media/listing-videos/../secret" />);
  expect(screen.getByText('Không có video')).toBeTruthy();
});
