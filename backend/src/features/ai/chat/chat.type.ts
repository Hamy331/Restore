import type { ListingCard } from '../shared/ai.type.js';

/**
 * Một tài liệu được dẫn trong câu trả lời. Số [1] trong text là thứ tự trong sources. quotes là các dòng cần tô sáng.
 * Lịch sử chat cũ và app cũ chỉ có id, title, text.
 */
export type CitedSource = { id: string; title: string; text: string; sections: { title: string; text: string; quotes: string[] }[] };
export type AssistantReply = { text: string; listings: ListingCard[]; sources: CitedSource[]; suggestions?: string[] };
/** Sự kiện tiến trình gửi cho app qua SSE trước `done`. Chữ Gemini đang viết không được gửi dần (phải kiểm tra trước). */
export type AssistantEvent = { type: 'status'; stage: 'thinking' | 'searching_listings' | 'reading_listings' | 'searching_knowledge' | 'reading_quota' };
