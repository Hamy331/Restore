import { ListingCondition } from '@prisma/client';

/** Tên tình trạng như trên app, dùng trong câu trả lời của trợ lý */
export const CONDITION_NAMES: Record<string, string> = {
  NEW: 'Mới tinh', LIKE_NEW: 'Như mới', USED_GOOD: 'Ít sử dụng', USED_FAIR: 'Đã sử dụng', FOR_PARTS: 'Sử dụng nhiều',
};

/** Giá trị lọc tình trạng: một mức cụ thể, hoặc USED (người dùng chỉ nói "đồ cũ") cho mọi mức trừ Mới tinh */
export const CONDITION_FILTERS = [...Object.values(ListingCondition), 'USED'] as const;
export type ConditionFilter = (typeof CONDITION_FILTERS)[number];

/**
 * Nhận mã chat-extract.md trả về. Chữ tự do (hội thoại cũ, Gemini trả sai) thì undefined:
 * khi đó tình trạng chỉ dùng để xếp hạng.
 */
export function conditionFilterOf(condition?: string | null): ConditionFilter | undefined {
  const code = condition?.trim().toUpperCase();
  return CONDITION_FILTERS.find((item) => item === code);
}

/** Các mức tình trạng trong database cần lấy cho [filter] */
export const conditionsFor = (filter: ConditionFilter): ListingCondition[] =>
  filter === 'USED' ? Object.values(ListingCondition).filter((item) => item !== 'NEW') : [filter];

/** Tên tình trạng để nói lại trong lời dẫn ("như mới"), undefined khi không lọc */
export function conditionNameOf(condition?: string | null): string | undefined {
  const filter = conditionFilterOf(condition);
  return filter && (filter === 'USED' ? 'đã qua sử dụng' : CONDITION_NAMES[filter].toLowerCase());
}
