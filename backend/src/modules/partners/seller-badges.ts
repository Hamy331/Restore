import { Prisma } from '@prisma/client';

/**
 * Nhãn người bán (không có trang cửa hàng riêng, nhãn hiện trên trang cá nhân và thẻ tin):
 * - Professional: đã đồng ý hợp đồng và trả xu, paidUntil còn hạn. Nhãn "Người bán chuyên nghiệp" và ảnh bìa trên trang cá nhân.
 * - Đối tác: Professional còn hạn và hồ sơ giấy phép kinh doanh đã duyệt. Thêm nhãn Đối tác, chính sách bảo hành / đổi trả
 *   trên chi tiết tin, mục Đối Tác RoundStore và poster quảng cáo.
 * Professional hết hạn thì ẩn cả hai nhãn; gia hạn trong PARTNER_GRACE_DAYS ngày thì nhãn Đối tác hiện lại,
 * quá hạn thì hồ sơ thành EXPIRED và phải gửi lại giấy phép.
 */
export const PARTNER_GRACE_DAYS = 7;

/** Cột cần có trên User để tính nhãn */
export const sellerBadgeSelect = {
  professionalSubscription: { select: { paidUntil: true } },
  partnerApplication: { select: { status: true, warrantyMonths: true, returnDays: true, approvedAt: true } },
} as const satisfies Prisma.UserSelect;

export type SellerBadgeRecord = Prisma.UserGetPayload<{ select: typeof sellerBadgeSelect }>;

/** Chính sách cam kết của Đối tác, hiện trên chi tiết tin: "🛡 Bảo hành 3 tháng · Đổi trả 7 ngày" */
export type PartnerPolicy = { warrantyMonths: number; returnDays: number };

/** { isProfessional, isPartner, partnerPolicy (chỉ khi isPartner), partnerSince (lần duyệt gần nhất, chỉ khi isPartner) } */
export function sellerBadges(user: Partial<SellerBadgeRecord> | null | undefined, now: Date = new Date()) {
  const paidUntil = user?.professionalSubscription?.paidUntil;
  const isProfessional = !!paidUntil && paidUntil.getTime() > now.getTime();
  const application = user?.partnerApplication;
  const isPartner = isProfessional && application?.status === 'APPROVED';
  return {
    isProfessional,
    isPartner,
    partnerPolicy: isPartner ? { warrantyMonths: application!.warrantyMonths, returnDays: application!.returnDays } as PartnerPolicy : null,
    partnerSince: isPartner ? application!.approvedAt ?? null : null,
  };
}

/** Điều kiện Prisma: người dùng đang là Professional */
export const professionalWhere = (now: Date) =>
  ({ professionalSubscription: { is: { paidUntil: { gt: now } } } }) satisfies Prisma.UserWhereInput;

/** Điều kiện Prisma: người dùng đang là Đối tác (Professional còn hạn, hồ sơ đã duyệt, tài khoản hoạt động) */
export const partnerWhere = (now: Date) =>
  ({ status: 'ACTIVE', ...professionalWhere(now), partnerApplication: { is: { status: 'APPROVED' } } }) satisfies Prisma.UserWhereInput;

/** SQL: [userId] (cột hoặc biểu thức) đang là Professional */
export const professionalSql = (userId: Prisma.Sql, now: Date) => Prisma.sql`EXISTS (SELECT 1 FROM "ProfessionalSubscription" ps
  WHERE ps."userId" = ${userId} AND ps."paidUntil" > ${now})`;

/** SQL: [userId] đang là Đối tác */
export const partnerSql = (userId: Prisma.Sql, now: Date) => Prisma.sql`(${professionalSql(userId, now)} AND EXISTS (
  SELECT 1 FROM "PartnerApplication" pa WHERE pa."userId" = ${userId} AND pa.status = 'APPROVED'))`;
