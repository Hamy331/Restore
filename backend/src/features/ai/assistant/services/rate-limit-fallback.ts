import { AppError } from '../../../../common/errors/app-error.js';
import type { Evidence } from './output-guard.service.js';

/** Gemini trả 429 (hết hạn mức gọi); gemini.provider đổi thành AppError mã này */
export const isProviderRateLimit = (error: unknown) => error instanceof AppError && error.code === 'AI_PROVIDER_RATE_LIMIT';

/** Lời báo đứng đầu câu trả lời khi trợ lý phải tìm tin không qua Gemini */
export const KEYWORD_SEARCH_NOTICE = 'Trợ lý AI đang tạm quá tải nên mình tìm theo từ khoá, kết quả có thể chưa sát như bình thường.';

/** Số tin của lần tìm / đọc tin gần nhất trong lượt này (0 nếu chưa tìm được tin nào) */
export function foundListingCount(evidence: Evidence[]) {
  const last = [...evidence].reverse().find((item) => item.tool === 'search_listings' || item.tool === 'listing_details');
  const items = (last?.data as { items?: unknown } | undefined)?.items;
  return Array.isArray(items) ? items.length : 0;
}

/** Câu trả lời thay khi Gemini 429 lúc viết câu trả lời nhưng đã tìm được tin: thẻ tin vẫn hiển thị kèm câu này */
export const foundListingsReply = (count: number) =>
  `Trợ lý AI đang tạm quá tải nên chưa viết được câu trả lời. Đây là ${count} tin mình đã tìm được cho bạn:`;
