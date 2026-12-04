import { z } from 'zod';
import { idParam, oneOf, str, strictBody } from '../../common/validation/schemas.js';

/** Phiên bản cam kết Đối tác hiện hành; đổi nội dung cam kết ở app thì tăng số này ở cả hai bên */
export const PARTNER_TERMS_VERSION = '2026-12-partner';

/** Chính sách Đối tác: bảo hành tối thiểu 3 tháng, đổi trả 7 / 15 / 30 ngày khi hàng lỗi hoặc sai mô tả */
export const PARTNER_POLICY = { warrantyMinMonths: 3, warrantyMaxMonths: 36, returnDays: [7, 15, 30] } as const;

const fail = (ctx: z.RefinementCtx, field: string, message: string) => {
  ctx.addIssue({ code: 'custom', message, params: { field } });
  return z.NEVER;
};

const warrantyMonths = z.unknown().transform((value, ctx) => {
  const months = Number(value);
  const { warrantyMinMonths: min, warrantyMaxMonths: max } = PARTNER_POLICY;
  return Number.isInteger(months) && months >= min && months <= max
    ? months : fail(ctx, 'warrantyMonths', `Bảo hành từ ${min} đến ${max} tháng.`);
});

const returnDays = z.unknown().transform((value, ctx) => {
  const days = Number(value);
  return (PARTNER_POLICY.returnDays as readonly number[]).includes(days)
    ? days : fail(ctx, 'returnDays', `Đổi trả ${PARTNER_POLICY.returnDays.join(', ')} ngày.`);
});

/** Mã số doanh nghiệp / mã số thuế: 10 số, chi nhánh thêm "-001" */
const TAX_CODE = /^\d{10}(-\d{3})?$/;

/**
 * Gửi hồ sơ Đối tác: businessName, taxCode, documentUrls (1-3 ảnh tải lên qua /media/images?purpose=verification),
 * warrantyMonths (≥ 3), returnDays (7 | 15 | 30), termsVersion (cam kết Đối tác hiện hành)
 */
export const partnerApplicationBody = strictBody({
  businessName: str('businessName', { min: 2, max: 120 }),
  taxCode: str('taxCode', { max: 14 }).refine((value) => TAX_CODE.test(value), {
    message: 'Mã số thuế gồm 10 số, chi nhánh thêm "-001".', params: { field: 'taxCode' },
  }),
  documentUrls: z.array(z.string().max(300)).min(1).max(3),
  warrantyMonths,
  returnDays,
  termsVersion: z.unknown().transform((value, ctx) =>
    value === PARTNER_TERMS_VERSION ? PARTNER_TERMS_VERSION : fail(ctx, 'termsVersion', 'Bạn cần đồng ý cam kết Đối tác hiện hành.')),
});

/** Đối tác sửa chính sách: warrantyMonths (≥ 3), returnDays (7 | 15 | 30) */
export const partnerPolicyBody = strictBody({ warrantyMonths, returnDays });

/** Query danh sách hồ sơ của admin: status (mặc định PENDING) */
export const adminApplicationQuery = z.object({
  status: oneOf('status', ['PENDING', 'APPROVED', 'REJECTED', 'EXPIRED', 'ALL'] as const, 'PENDING'),
});

/** Admin từ chối hồ sơ: note (lý do gửi người bán, 1-300 ký tự) */
export const applicationRejectBody = strictBody({ note: str('note', { max: 300 }) });

/** :id của hồ sơ / poster / người dùng */
export const partnerIdParams = idParam(100);

export type PartnerApplicationBody = z.infer<typeof partnerApplicationBody>;
export type PartnerPolicyBody = z.infer<typeof partnerPolicyBody>;
export type AdminApplicationQuery = z.infer<typeof adminApplicationQuery>;
export type ApplicationRejectBody = z.infer<typeof applicationRejectBody>;
export type PartnerIdParams = z.infer<typeof partnerIdParams>;
