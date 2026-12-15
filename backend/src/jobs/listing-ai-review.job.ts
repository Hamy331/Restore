import { AppError } from '../common/errors/app-error.js';
import { configuredProvider } from '../features/ai/assistant/services/gemini.provider.js';
import { reviewPendingListings } from '../features/listings/services/ai-review.service.js';
import { withAiContext } from '../features/ai/usage/ai-context.js';
import { aiFeatureEnabled } from '../features/ai/usage/ai-config.service.js';

/** Mỗi phút cho AI xem ảnh và nội dung vài tin chờ duyệt (khi bật AI_ENABLED và admin chưa tắt AI duyệt tin) */
export function startListingAiReviewJob(intervalMs = 60_000) {
  if (process.env.AI_ENABLED !== 'true') return;
  let running = false;
  const tick = async () => {
    if (running) return;
    running = true;
    try {
      // Tắt thì không xem tin nào, nên cũng không tự duyệt / tự từ chối: mọi tin chờ admin
      if (!(await aiFeatureEnabled('review'))) return;
      await withAiContext({ feature: 'listing_review' }, () => reviewPendingListings(configuredProvider()));
    }
    catch (error) { console.warn('[ai:listings:review]', error instanceof AppError ? error.code : 'REVIEW_FAILED'); }
    finally { running = false; }
  };
  const timer = setInterval(() => { void tick(); }, intervalMs);
  timer.unref();
  return () => clearInterval(timer);
}
