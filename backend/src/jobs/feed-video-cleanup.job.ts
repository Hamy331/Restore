import { removeUnconfirmedVideos } from '../features/media/services/feed-video.service.js';

/** Mỗi giờ xoá video app đã tải thẳng lên CDN mà không xác nhận (chỉ có khi lưu trên Cloudinary) */
export function startFeedVideoCleanupJob(intervalMs = 60 * 60_000) {
  const tick = () => removeUnconfirmedVideos().catch(() => console.warn('[feed-video:cleanup]', 'CLEANUP_FAILED'));
  const timer = setInterval(() => { void tick(); }, intervalMs);
  timer.unref();
  return () => clearInterval(timer);
}
