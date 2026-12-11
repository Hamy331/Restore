import { deleteCallsBefore } from '../features/ai/usage/repositories/ai-usage.repository.js';

/** Giữ số liệu lượt gọi AI trong 1 năm */
export const AI_CALL_RETENTION_DAYS = 365;

/** Xoá lượt gọi AI cũ hơn 1 năm; trả về số dòng đã xoá */
export async function cleanupAiCalls(now = new Date()) {
  const before = new Date(now.getTime() - AI_CALL_RETENTION_DAYS * 24 * 60 * 60_000);
  return (await deleteCallsBefore(before)).count;
}

/** Mỗi 12 giờ dọn lượt gọi AI cũ (chạy cả khi đang tắt AI để dữ liệu cũ vẫn được dọn) */
export function startAiUsageCleanupJob(intervalMs = 12 * 60 * 60_000) {
  const tick = () => cleanupAiCalls().catch(() => console.warn('[ai:usage:cleanup]', 'CLEANUP_FAILED'));
  const timer = setInterval(() => { void tick(); }, intervalMs);
  timer.unref();
  return () => clearInterval(timer);
}
