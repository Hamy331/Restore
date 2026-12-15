import { AppError } from '../common/errors/app-error.js';
import { configuredProvider } from '../features/ai/assistant/services/gemini.provider.js';
import { reviewPendingListings } from '../features/listings/services/ai-review.service.js';
import { aiConfigured } from '../features/ai/ai.config.js';

/** Mỗi phút cho AI xem ảnh và nội dung vài tin chờ duyệt (chỉ chạy khi máy chủ bật AI) */
export function startListingAiReviewJob(intervalMs = 60_000) {
  if (!aiConfigured()) return;
  let running = false;
  const tick = async () => {
    if (running) return; // lượt trước chưa xong thì bỏ qua, tránh 2 lượt chạy chồng
    running = true;
    try { await reviewPendingListings(configuredProvider()); }
    catch (error) { console.warn('[ai:listings:review]', error instanceof AppError ? error.code : 'REVIEW_FAILED'); }
    finally { running = false; }
  };
  const timer = setInterval(() => { void tick(); }, intervalMs);
  timer.unref();
  return () => clearInterval(timer);
}
