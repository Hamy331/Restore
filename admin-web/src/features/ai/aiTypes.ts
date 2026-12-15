/** Quyền của từng phần trong trang AI: có một trong hai là thấy mục trên menu */
export const aiPermissions = { usage: 'ai:manage', knowledge: 'content:manage' } as const;

/** Khoảng thời gian trên trang AI */
export type AiRange = '1d' | '7d' | '30d';
export const ranges: { value: AiRange; label: string }[] = [
  { value: '1d', label: '24 giờ' },
  { value: '7d', label: '7 ngày' },
  { value: '30d', label: '30 ngày' },
];

/** Tính năng gây ra lượt gọi AI, kèm màu trên biểu đồ */
export const features: Record<string, { label: string; color: string }> = {
  compose: { label: 'AI soạn tin', color: '#ef6425' },
  listing_review: { label: 'AI duyệt tin', color: '#7c3aed' },
  chat: { label: 'Trợ lý AI', color: '#0f8a5f' },
  listing_index: { label: 'Chỉ mục tin (trợ lý)', color: '#2f6fd6' },
  knowledge_index: { label: 'Chỉ mục kho tri thức', color: '#c2870a' },
  other: { label: 'Khác', color: '#8a8b93' },
};
export const featureLabel = (key: string) => features[key]?.label ?? key;

/** Kết quả lượt gọi không thành công */
export const callStatus: Record<string, string> = {
  BLOCKED: 'Gemini chặn nội dung',
  PROVIDER_RATE_LIMIT: 'Gemini báo quá tải',
  USER_RATE_LIMIT: 'Người dùng gọi quá nhiều',
  TIMEOUT: 'Quá thời gian',
  ERROR: 'Lỗi khác',
};

export const verdictLabel: Record<string, { label: string; color: string }> = {
  OK: { label: 'AI thấy bình thường', color: 'green' },
  SUSPECT: { label: 'AI nghi hàng cấm', color: 'magenta' },
  MISMATCH: { label: 'Ảnh không khớp', color: 'orange' },
  UNKNOWN: { label: 'AI không kết luận', color: 'default' },
};

type Rate = number | null;
type Group = { approved: number; decided: number; approvalRate: Rate };

export type AiSummary = {
  range: AiRange;
  since: string;
  bucket: 'hour' | 'day';
  usdToVnd: number;
  totals: {
    calls: number;
    tokens: number;
    costVnd: number;
    errors: number;
    errorRate: Rate;
    errorsByStatus: { status: string; count: number }[];
  };
  series: { at: string; feature: string; calls: number; costVnd: number }[];
  features: { feature: string; calls: number; tokens: number; costVnd: number; errors: number; latencyMs: number }[];
  compose: {
    suggestions: number;
    matched: number;
    applied: number;
    appliedRate: Rate;
    mismatch: number;
    mismatchRate: Rate;
    prohibited: number;
    prohibitedRate: Rate;
    avgFilledFields: number;
  };
  review: {
    verdicts: { OK: number; SUSPECT: number; MISMATCH?: number; UNKNOWN: number };
    autoApproved: number;
    autoRefused: number;
    checked: number;
    overrides: number;
    overrideRate: Rate;
  };
  assisted: { listings: number; totalListings: number; withAi: Group; withoutAi: Group };
  topUsers: { id: string; fullName: string; email: string; calls: number; tokens: number; costVnd: number; limited: number }[];
  unpricedModels: string[];
};

export type AiPrices = Record<string, { input: number; output: number }>;
export type AiConfig = {
  composeEnabled: boolean;
  assistantEnabled: boolean;
  reviewEnabled: boolean;
  usdToVnd: number;
  prices: AiPrices;
  updatedAt: string | null;
  aiConfigured: boolean;
  models: string[];
};

export type AiOverride = {
  id: string;
  action: string;
  reason: string;
  createdAt: string;
  aiVerdict: 'OK' | 'SUSPECT';
  aiReason: string | null;
  listingId: string;
  title: string | null;
  image: string | null;
  status: string | null;
  actor: { id: string; fullName: string; email: string } | null;
};

export const percentText = (value: number | null) => (value == null ? '—' : value.toLocaleString('vi-VN') + '%');
export const count = (value: number) => value.toLocaleString('vi-VN');
/** 1.234.567 → "1,2 triệu" cho số token lớn */
export function compact(value: number) {
  if (value >= 1_000_000) return (Math.round(value / 100_000) / 10).toLocaleString('vi-VN') + ' triệu';
  if (value >= 10_000) return Math.round(value / 1000).toLocaleString('vi-VN') + ' nghìn';
  return count(value);
}
