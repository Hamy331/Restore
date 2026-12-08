import { Alert, Space, Tag } from 'antd';
import { vnd } from '../commerce/PackageFields';

/** Cờ nội dung tự động của tin (backend quét tiêu đề và mô tả); chỉ để admin duyệt kỹ hơn */
export type ContentFlag = { code: 'CONTACT' | 'LINK' | 'BANNED'; match: string };

const labels: Record<ContentFlag['code'], { label: string; color: string; detail: string }> = {
  CONTACT: { label: 'Có SĐT / liên hệ ngoài', color: 'orange', detail: 'Số điện thoại hoặc rủ liên hệ ngoài ứng dụng' },
  LINK: { label: 'Có đường link', color: 'orange', detail: 'Đường dẫn web hoặc tên miền' },
  BANNED: { label: 'Nghi hàng cấm', color: 'red', detail: 'Từ ngữ về hàng cấm hoặc hàng giả' },
};

/** Giá bất thường (backend tính): dưới 10.000đ, hoặc dưới 1/10 giá thường gặp của chuyên mục */
export type PriceWarning = { reason: 'TOO_LOW' } | { reason: 'BELOW_TYPICAL'; typical: string };

const priceText = (warning: PriceWarning) =>
  warning.reason === 'TOO_LOW'
    ? 'Giá dưới 10.000đ, dễ là giá ảo để câu khách'
    : `Giá thấp hơn nhiều so với giá thường gặp của chuyên mục (khoảng ${vnd(warning.typical)})`;

/**
 * AI xem ảnh và nội dung lúc chờ duyệt (khi backend bật AI): SUSPECT = nghi hàng cấm, MISMATCH = ảnh không khớp
 * tiêu đề hoặc danh mục, cả hai kèm lý do.
 * Chỉ để tham khảo, AI có thể nhầm. null: chưa xem hoặc nội dung vừa đổi, đang chờ xem lại.
 */
export type AiReview = { verdict: 'OK' | 'SUSPECT' | 'MISMATCH' | 'UNKNOWN'; reason: string; checkedAt: string };

const aiText = (review: AiReview) =>
  `${review.verdict === 'MISMATCH' ? 'AI thấy ảnh không khớp tiêu đề hoặc danh mục' : 'AI xem ảnh nghi là hàng cấm'}: ${
    review.reason || 'không nêu lý do'
  } (AI có thể nhầm)`;

/** AI nghi hàng cấm hoặc ảnh không khớp: hiện thẻ và giải thích */
const aiWarns = (review?: AiReview | null): review is AiReview =>
  review?.verdict === 'SUSPECT' || review?.verdict === 'MISMATCH';

const IGNORED = 'Người đăng đã được cảnh báo nhưng vẫn gửi';

/** Người bán đã dùng gợi ý của AI soạn tin (tiêu đề, mô tả, thông tin chi tiết do AI điền, có thể đã sửa lại) */
export function AiAssistedTag({ on }: { on?: boolean }) {
  return on ? (
    <Tag color="purple" title="Người bán đã dùng gợi ý của AI soạn tin, có thể đã sửa lại. Kiểm tra kỹ mô tả với ảnh.">
      Có dùng AI soạn
    </Tag>
  ) : null;
}

/**
 * Thẻ cờ cho bảng; trùng loại (tin và bản sửa cùng bị gắn) chỉ hiện một thẻ.
 * ignored: người đăng đã được cảnh báo lúc gửi mà vẫn gửi (cột flagged của tin / bản sửa)
 */
export function FlagTags({
  flags,
  ignored,
  price,
  ai,
}: {
  flags: (ContentFlag[] | undefined)[];
  ignored?: boolean;
  price?: PriceWarning | null;
  ai?: AiReview | null;
}) {
  const codes = [...new Set(flags.flatMap((list) => list ?? []).map((flag) => flag.code))];
  const warned = aiWarns(ai);
  if (!codes.length && !ignored && !price && !warned) return null;
  return (
    <Space size={4} wrap>
      {warned && (
        <Tag color={ai.verdict === 'MISMATCH' ? 'orange' : 'magenta'} title={aiText(ai)}>
          {ai.verdict === 'MISMATCH' ? 'Ảnh không khớp' : 'AI nghi hàng cấm'}
        </Tag>
      )}
      {price && (
        <Tag color="gold" title={priceText(price)}>
          Giá bất thường
        </Tag>
      )}
      {ignored && (
        <Tag color="volcano" title={IGNORED}>
          Bỏ qua cảnh báo
        </Tag>
      )}
      {codes.map((code) => (
        <Tag key={code} color={labels[code].color}>
          {labels[code].label}
        </Tag>
      ))}
    </Space>
  );
}

/** Giải thích trong chi tiết tin: loại cờ và đoạn bị khớp */
export function FlagNotice({
  flags,
  ignored,
  price,
  ai,
  title = 'Tin bị gắn cờ tự động',
}: {
  flags?: ContentFlag[];
  ignored?: boolean;
  price?: PriceWarning | null;
  ai?: AiReview | null;
  title?: string;
}) {
  const warned = aiWarns(ai);
  if (!flags?.length && !ignored && !price && !warned) return null;
  return (
    <Alert
      type="warning"
      className="notice"
      title={title}
      description={
        <ul style={{ margin: 0, paddingInlineStart: 18 }}>
          {warned && <li>{aiText(ai)}.</li>}
          {ignored && <li>{IGNORED}.</li>}
          {price && <li>{priceText(price)}.</li>}
          {flags?.map((flag) => (
            <li key={flag.code}>
              {labels[flag.code].detail}: <strong>“{flag.match}”</strong>
            </li>
          ))}
        </ul>
      }
    />
  );
}
