import { z } from 'zod';
import { optionalStr, str, strictBody } from '../../common/validation/schemas.js';

/** Giới hạn độ dài các trường của shop */
export const SHOP_LIMITS = { name: [2, 60], tagline: 80, description: 1000, address: 120, url: 300 } as const;

const fail = (ctx: z.RefinementCtx, field: string, message: string) => {
  ctx.addIssue({ code: 'custom', message, params: { field } });
  return z.NEVER;
};

/** Trường sửa được và xoá được: không gửi = giữ nguyên, null hoặc "" = xoá, chuỗi thì trim và kiểm tra độ dài */
const clearable = (field: string, max: number, pattern?: { regex: RegExp; message: string }) =>
  z.unknown().optional().transform((value, ctx): string | null | undefined => {
    if (value === undefined) return undefined;
    if (value === null || value === '') return null;
    if (typeof value !== 'string' || value.trim().length > max) {
      return fail(ctx, field, `${field} phải là chuỗi tối đa ${max} ký tự.`);
    }
    const text = value.trim();
    if (!text) return null;
    if (pattern && !pattern.regex.test(text)) return fail(ctx, field, pattern.message);
    return text;
  });

/** Bỏ trống tên thì lưu chuỗi rỗng để dùng tên hiển thị của chủ shop. */
const name = () => z.unknown().optional().transform((value, ctx): string => {
  if (value === undefined || (typeof value === 'string' && !value.trim())) return '';
  const result = str('name', { min: SHOP_LIMITS.name[0], max: SHOP_LIMITS.name[1] }).safeParse(value);
  return result.success ? result.data : fail(ctx, 'name', result.error.issues[0].message);
});

/** Chữ thường, bỏ dấu tiếng Việt (kể cả đ) */
const fold = (input: string) => input.toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/đ/g, 'd');

/** Từ quảng cáo quá mức hoặc mạo danh (so khớp sau khi bỏ dấu) */
const BANNED_WORDS = /\b(so (1|mot)|top 1|no\.? ?1|tot nhat|re nhat|uy tin nhat|chinh hang|admin|round ?store|restore)\b/;

/**
 * Tên shop bị chặn ngay khi lưu (theo quy định kiểm duyệt cửa hàng): số điện thoại, đường dẫn web,
 * từ quảng cáo quá mức hoặc mạo danh. Trả về luật vi phạm, null = được. Phần còn lại admin duyệt tay.
 */
export function shopNameProblem(value: string): 'PHONE' | 'LINK' | 'WORDING' | null {
  if (/(\d[\s.-]?){9,}/.test(value)) return 'PHONE';
  if (/https?:\/\/|www\.|\.(com|vn|net|org|info|biz|shop|store)\b/i.test(value)) return 'LINK';
  return BANNED_WORDS.test(fold(value)) ? 'WORDING' : null;
}

/** Phiên bản hợp đồng Cửa hàng hiện hành; đổi nội dung hợp đồng ở app thì tăng số này ở cả hai bên */
export const SHOP_TERMS_VERSION = '2026-12-professional';

/** Phí gửi hồ sơ cửa hàng (xu): miễn phí theo chính sách người bán; phí Shop Professional tính sau tháng dùng thử */
export const SHOP_REGISTRATION_CREDITS = 0;

/** Đăng ký lên cửa hàng: name?, categoryId (danh mục chính), tagline?, description?, address?, termsVersion (hợp đồng hiện hành) */
export const shopCreateBody = strictBody({
  name: name(),
  categoryId: str('categoryId', { max: 100 }),
  tagline: optionalStr('tagline', { max: SHOP_LIMITS.tagline }),
  description: optionalStr('description', { max: SHOP_LIMITS.description }),
  address: optionalStr('address', { max: SHOP_LIMITS.address }),
  termsVersion: z.unknown().transform((value, ctx) =>
    value === SHOP_TERMS_VERSION ? SHOP_TERMS_VERSION : fail(ctx, 'termsVersion', 'Bạn cần đồng ý hợp đồng Cửa hàng hiện hành.')),
});

const TIME = /^([01]\d|2[0-3]):[0-5]\d$/;

/** Một ngày mở cửa: day 1-7 (1 = thứ Hai, 7 = Chủ nhật), open < close dạng "HH:MM" */
const openingDay = z.object({ day: z.number().int().min(1).max(7), open: z.string().regex(TIME), close: z.string().regex(TIME) }).strict();

/** Giờ mở cửa: mỗi thứ một khung giờ, xếp theo thứ; null hoặc [] = xoá */
const openingHours = z.unknown().optional().transform((value, ctx) => {
  if (value === undefined) return undefined;
  if (value === null) return null;
  const parsed = z.array(openingDay).max(7).safeParse(value);
  if (!parsed.success) return fail(ctx, 'openingHours', 'openingHours phải là danh sách { day 1-7, open, close "HH:MM" }.');
  const days = parsed.data;
  if (new Set(days.map((item) => item.day)).size !== days.length) return fail(ctx, 'openingHours', 'Mỗi thứ chỉ có một khung giờ.');
  if (days.some((item) => item.open >= item.close)) return fail(ctx, 'openingHours', 'Giờ mở cửa phải trước giờ đóng cửa.');
  return days.length ? [...days].sort((a, b) => a.day - b.day) : null;
});

/**
 * Sửa shop: mọi trường không bắt buộc. logoUrl / coverUrl là ảnh tải lên qua /media/images?purpose=shop;
 * accentColor dạng "#RRGGBB"; openingHours [{ day, open, close }]. Gửi null hoặc "" để xoá; name chỉ nhận chuỗi, "" dùng tên chủ shop.
 */
export const shopUpdateBody = strictBody({
  name: z.unknown().optional().transform((value, ctx): string | undefined => {
    if (value === undefined) return undefined;
    const result = name().safeParse(value);
    return result.success ? result.data : fail(ctx, 'name', result.error.issues[0].message);
  }),
  tagline: clearable('tagline', SHOP_LIMITS.tagline),
  description: clearable('description', SHOP_LIMITS.description),
  address: clearable('address', SHOP_LIMITS.address),
  logoUrl: clearable('logoUrl', SHOP_LIMITS.url),
  coverUrl: clearable('coverUrl', SHOP_LIMITS.url),
  accentColor: clearable('accentColor', 7, { regex: /^#[0-9A-Fa-f]{6}$/, message: 'accentColor phải có dạng #RRGGBB.' }),
  openingHours,
  // Liên hệ công khai (mục Thông tin doanh nghiệp)
  contactPhone: clearable('contactPhone', 20, { regex: /^(\+84|0)\d{9,10}$/, message: 'Số điện thoại không hợp lệ (VD 0901234567).' }),
  businessEmail: clearable('businessEmail', 120, { regex: /^[^\s@]+@[^\s@]+\.[^\s@]+$/, message: 'Email không hợp lệ.' }),
  website: clearable('website', SHOP_LIMITS.url, { regex: /^https?:\/\/[^\s.]+\.[^\s]+$/i, message: 'Website phải bắt đầu bằng http:// hoặc https://.' }),
});

/** Mã số doanh nghiệp / mã số thuế: 10 số, chi nhánh thêm "-001" */
const TAX_CODE = /^\d{10}(-\d{3})?$/;

/** Xin xác minh shop: businessName, taxCode, documentUrls (1-3 ảnh tải lên qua /media/images?purpose=verification) */
export const shopVerificationBody = strictBody({
  businessName: str('businessName', { min: 2, max: 120 }),
  taxCode: str('taxCode', { max: 14 }).refine((value) => TAX_CODE.test(value), {
    message: 'Mã số thuế gồm 10 số, chi nhánh thêm "-001".', params: { field: 'taxCode' },
  }),
  documentUrls: z.array(z.string().max(SHOP_LIMITS.url)).min(1).max(3),
});

export type ShopVerificationBody = z.infer<typeof shopVerificationBody>;
export type ShopCreateBody = z.infer<typeof shopCreateBody>;
export type ShopUpdateBody = z.infer<typeof shopUpdateBody>;
