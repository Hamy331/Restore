import type { ListingCard, Source } from '../shared/ai.type.js';

export type AssistantReply = { text: string; listings: ListingCard[]; sources: Source[]; suggestions?: string[] };
/** Sự kiện tiến trình gửi cho app qua SSE trước `done`. Chữ Gemini đang viết không được gửi dần (phải kiểm tra trước). */
export type AssistantEvent = { type: 'status'; stage: 'thinking' | 'searching_listings' | 'reading_listings' | 'searching_knowledge' | 'reading_quota' };
