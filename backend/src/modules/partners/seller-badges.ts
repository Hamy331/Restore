import { Prisma } from '@prisma/client';

/**
 * Nhãn người bán (không có trang cửa hàng riêng, nhãn hiện trên trang cá nhân và thẻ tin):
 * - Professional: đã đồng ý hợp đồng và trả phí hạng (xu), paidUntil còn hạn. Nhãn Professional và ảnh bìa trên trang cá nhân.
 * - Đối tác: Professional còn hạn, gói Business trả phí (Basic / Growing / Pro) còn hạn và hồ sơ Đối tác đã được admin duyệt.
 *   Thêm nhãn Đối tác, chính sách bảo hành / đổi trả trên chi tiết tin, mục Đối Tác RoundStore và poster quảng cáo.
 * Thiếu một trong hai điều kiện phí thì ẩn nhãn Đối tác; đủ lại trong PARTNER_GRACE_DAYS ngày thì nhãn hiện lại,
 * quá hạn thì hồ sơ thành EXPIRED và phải gửi lại giấy phép.
 */
export const PARTNER_GRACE_DAYS = 14;
const DAY_MS = 86_400_000;

/** Cột cần có trên User để tính nhãn */
export const sellerBadgeSelect = {
  professionalSubscription: { select: { paidUntil: true } },
  storeSubscription: { select: { startsAt: true, endsAt: true, package: { select: { tier: true } } } },
  partnerApplication: { select: { status: true, warrantyMonths: true, returnDays: true, approvedAt: true } },
} as const satisfies Prisma.UserSelect;

export type SellerBadgeRecord = Prisma.UserGetPayload<{ select: typeof sellerBadgeSelect }>;

/** Chính sách cam kết của Đối tác, hiện trên chi tiết tin: "🛡 Bảo hành 3 tháng · Đổi trả 7 ngày" */
export type PartnerPolicy = { warrantyMonths: number; returnDays: number };

/** Hạn gói Business trả phí của người dùng (null = chưa từng có hoặc đang ở gói Miễn phí) */
export const businessPaidUntil = (subscription: { endsAt: Date; package: { tier: string } } | null | undefined) =>
  subscription && subscription.package.tier !== 'PERSONAL' ? subscription.endsAt : null;

/** Đủ điều kiện phí của Đối tác: Professional và gói Business trả phí cùng còn hạn */
export const partnerFeesActive = (paidUntil: Date | null | undefined, businessUntil: Date | null | undefined, now: Date) =>
  !!paidUntil && paidUntil > now && !!businessUntil && businessUntil > now;

export type PartnerState = 'NONE' | 'PENDING' | 'APPROVED' | 'SUSPENDED' | 'REJECTED' | 'EXPIRED';

/**
 * Trạng thái Đối tác: hồ sơ đã duyệt mà thiếu Professional hoặc gói Business còn hạn thì SUSPENDED (ẩn nhãn, bổ sung trong
 * PARTNER_GRACE_DAYS ngày là hiện lại), quá hạn thì EXPIRED (phải gửi lại giấy phép). Mốc tính hạn là lúc điều kiện đầu tiên hết
 * (điều kiện chưa từng có thì tính từ lúc duyệt). Chưa gửi hồ sơ: NONE. Trả kèm graceEndsAt khi SUSPENDED.
 */
export function partnerStatus(application: { status: string; approvedAt?: Date | null } | null | undefined,
  paidUntil: Date | null | undefined, businessUntil: Date | null | undefined, now: Date) {
  if (!application) return { state: 'NONE' as PartnerState, graceEndsAt: null };
  if (application.status !== 'APPROVED') return { state: application.status as PartnerState, graceEndsAt: null };
  if (partnerFeesActive(paidUntil, businessUntil, now)) return { state: 'APPROVED' as PartnerState, graceEndsAt: null };
  const approved = application.approvedAt?.getTime() ?? 0;
  const ends = [paidUntil, businessUntil].map((date) => (date && date > now ? Infinity : date?.getTime() ?? -Infinity));
  const lapsedAt = Math.max(approved, Math.min(...ends));
  const graceEndsAt = new Date(lapsedAt + PARTNER_GRACE_DAYS * DAY_MS);
  return graceEndsAt > now ? { state: 'SUSPENDED' as PartnerState, graceEndsAt } : { state: 'EXPIRED' as PartnerState, graceEndsAt: null };
}

/** { isProfessional, isPartner, partnerPolicy (chỉ khi isPartner), partnerSince (lần duyệt gần nhất, chỉ khi isPartner) } */
export function sellerBadges(user: Partial<SellerBadgeRecord> | null | undefined, now: Date = new Date()) {
  const paidUntil = user?.professionalSubscription?.paidUntil;
  const isProfessional = !!paidUntil && paidUntil.getTime() > now.getTime();
  const application = user?.partnerApplication;
  const isPartner = application?.status === 'APPROVED' && partnerFeesActive(paidUntil, businessPaidUntil(user?.storeSubscription), now);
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

/** Điều kiện Prisma: gói Business trả phí còn hạn */
export const businessWhere = (now: Date) =>
  ({ storeSubscription: { is: { endsAt: { gt: now }, package: { tier: { not: 'PERSONAL' } } } } }) satisfies Prisma.UserWhereInput;

/** Điều kiện Prisma: người dùng đang là Đối tác (Professional và gói Business còn hạn, hồ sơ đã duyệt, tài khoản hoạt động) */
export const partnerWhere = (now: Date) =>
  ({ status: 'ACTIVE', ...professionalWhere(now), ...businessWhere(now), partnerApplication: { is: { status: 'APPROVED' } } }) satisfies Prisma.UserWhereInput;

/** SQL: [userId] (cột hoặc biểu thức) đang là Professional */
export const professionalSql = (userId: Prisma.Sql, now: Date) => Prisma.sql`EXISTS (SELECT 1 FROM "ProfessionalSubscription" ps
  WHERE ps."userId" = ${userId} AND ps."paidUntil" > ${now})`;

/** SQL: [userId] đang là Đối tác */
export const partnerSql = (userId: Prisma.Sql, now: Date) => Prisma.sql`(${professionalSql(userId, now)} AND EXISTS (
  SELECT 1 FROM "PartnerApplication" pa WHERE pa."userId" = ${userId} AND pa.status = 'APPROVED') AND EXISTS (
  SELECT 1 FROM "StoreSubscription" ss JOIN "StorePackage" sp ON sp.id = ss."packageId"
  WHERE ss."userId" = ${userId} AND ss."endsAt" > ${now} AND sp.tier <> 'PERSONAL'))`;
