export const SOURCES = ['photo', 'note'] as const;
export type AttributeSource = (typeof SOURCES)[number];

/** Trường AI được điền, đã kèm tên tiếng Việt cho AI đọc */
export type ComposeField = {
  key: string; type: 'select' | 'text'; label: string; maxLength: number;
  /** Chỉ trường select: giá trị lưu và nhãn hiển thị */
  options: { value: string; label: string }[];
};

export type ComposeSuggestion = {
  /** false: ảnh không giống món thuộc danh mục đã chọn; khi đó không có tiêu đề, mô tả, thuộc tính */
  categoryMatch: boolean;
  title: string;
  description: string;
  /** key thuộc tính → giá trị (option value với select) và nguồn: thấy trong ảnh hay người bán kể */
  attributes: Record<string, { value: string; from: AttributeSource }>;
  /** Nghi hàng cấm: chỉ còn reason, app không cho dùng gợi ý */
  prohibited: boolean;
  reason: string;
  /** Lời kể có câu ra lệnh cho AI nên bị bỏ qua, AI chỉ xem ảnh */
  noteIgnored: boolean;
};
