import { AppError } from '../common/errors/app-error.js';
import { configuredProvider } from '../features/ai/assistant/services/gemini.provider.js';
import { syncListingIndex } from '../features/ai/assistant/services/listing-index.service.js';
import { aiConfigured, listingIndexConfig } from '../features/ai/ai.config.js';

/** Định kỳ đưa tin mới vào chỉ mục tìm kiếm của trợ lý (chỉ chạy khi máy chủ bật AI) */
export function startListingAiIndexJob() {
  if (!aiConfigured()) return;
  let running = false;
  const tick = async () => {
    if (running) return; // lượt trước chưa xong thì bỏ qua, tránh 2 lượt chạy chồng
    running = true;
    try { await syncListingIndex(configuredProvider()); }
    catch (error) { console.warn('[ai:listings:index]', error instanceof AppError ? error.code : 'INDEX_FAILED'); }
    finally { running = false; }
  };
  const timer = setInterval(() => { void tick(); }, listingIndexConfig().AI_LISTING_INDEX_INTERVAL_MS);
  timer.unref();
  return () => clearInterval(timer);
}
