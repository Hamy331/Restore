import type { Prisma } from '@prisma/client';

type Db = Prisma.TransactionClient;

/** Hạn trả phí Professional của người dùng */
export const findSubscription = (db: Db, userId: string) =>
  db.professionalSubscription.findUnique({ where: { userId }, select: { paidUntil: true } });

/** Dữ liệu để tính trạng thái Đối tác: hạn Professional, gói Business, hồ sơ Đối tác */
export const findPartnerState = (db: Db, userId: string) =>
  db.user.findUnique({ where: { id: userId }, select: {
    professionalSubscription: { select: { paidUntil: true } },
    storeSubscription: { select: { endsAt: true, package: { select: { tier: true } } } },
    partnerApplication: { select: { status: true, approvedAt: true } },
  } });

/** Hồ sơ Đối tác đã duyệt chuyển EXPIRED */
export const expireApprovedPartner = (db: Db, userId: string) =>
  db.partnerApplication.updateMany({ where: { userId, status: 'APPROVED' }, data: { status: 'EXPIRED' } });

export const upsertSubscription = (db: Db, userId: string, data: { paidUntil: Date; termsVersion: string; termsAcceptedAt: Date }) =>
  db.professionalSubscription.upsert({
    where: { userId }, create: { userId, ...data }, update: data,
  });

export const createOrder = (db: Db, data: Prisma.ProfessionalOrderUncheckedCreateInput) => db.professionalOrder.create({ data });
