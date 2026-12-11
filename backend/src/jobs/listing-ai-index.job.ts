import { AppError } from '../common/errors/app-error.js';
import { configuredProvider } from '../features/ai/assistant/services/gemini.provider.js';
import { syncListingIndex } from '../features/ai/assistant/services/listing-index.service.js';
import { listingIndexConfig } from '../features/ai/ai.config.js';
import { withAiContext } from '../features/ai/usage/ai-context.js';
import { aiFeatureEnabled } from '../features/ai/usage/ai-config.service.js';

/** Đưa tin mới vào chỉ mục tìm kiếm của trợ lý; admin tắt trợ lý thì tạm dừng cho đỡ tốn */
export function startListingAiIndexJob() {
  if (process.env.AI_ENABLED !== 'true') return;
  let running = false;
  const tick = async () => {
    if (running) return;
    running = true;
    try {
      if (!(await aiFeatureEnabled('assistant'))) return;
      await withAiContext({ feature: 'listing_index' }, () => syncListingIndex(configuredProvider()));
    }
    catch (error) { console.warn('[ai:listings:index]', error instanceof AppError ? error.code : 'INDEX_FAILED'); }
    finally { running = false; }
  };
  const timer = setInterval(() => { void tick(); }, listingIndexConfig().AI_LISTING_INDEX_INTERVAL_MS);
  timer.unref();
  return () => clearInterval(timer);
}
