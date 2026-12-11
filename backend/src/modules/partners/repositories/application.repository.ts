import type { PartnerStatus, Prisma } from '@prisma/client';
import { prisma } from '../../../lib/prisma.js';
import { sellerBadgeSelect } from '../seller-badges.js';

type Db = Prisma.TransactionClient;

export const applicationSelect = {
  id: true, status: true, businessName: true, taxCode: true, documentUrls: true, warrantyMonths: true, returnDays: true,
  termsVersion: true, submittedAt: true, reviewedAt: true, rejectNote: true, approvedAt: true,
} as const satisfies Prisma.PartnerApplicationSelect;

export type ApplicationRecord = Prisma.PartnerApplicationGetPayload<{ select: typeof applicationSelect }>;

export const adminSelect = {
  ...applicationSelect,
  user: {
    select: {
      id: true, email: true, fullName: true, username: true, avatarUrl: true, phone: true, phoneVerifiedAt: true, status: true,
      professionalSubscription: { select: { paidUntil: true } },
      storeSubscription: { select: { endsAt: true, package: { select: { tier: true } } } },
    },
  },
} as const satisfies Prisma.PartnerApplicationSelect;

export type AdminApplicationRecord = Prisma.PartnerApplicationGetPayload<{ select: typeof adminSelect }>;

/** Hồ sơ Đối tác của người dùng */
export const findApplication = (userId: string) =>
  prisma.partnerApplication.findUnique({ where: { userId }, select: applicationSelect });

/** Trạng thái hồ sơ của người dùng (trong transaction gửi hồ sơ) */
export const findApplicationState = (db: Db, userId: string) =>
  db.partnerApplication.findUnique({ where: { userId }, select: { status: true, approvedAt: true } });

/** Gói Business của người dùng (hạn và hạng gói) */
export const findStoreSubscription = (userId: string, db: Db = prisma) =>
  db.storeSubscription.findUnique({
    where: { userId }, select: { endsAt: true, package: { select: { tier: true } } },
  });

export const upsertApplication = (db: Db, userId: string, data: Omit<Prisma.PartnerApplicationUncheckedCreateInput, 'userId'>) =>
  db.partnerApplication.upsert({ where: { userId }, create: { userId, ...data }, update: data });

/** Sửa chính sách khi hồ sơ đã duyệt và Professional còn hạn; trả về số dòng đã sửa */
export const updateApprovedPolicy = (userId: string, now: Date, data: { warrantyMonths: number; returnDays: number }) =>
  prisma.partnerApplication.updateMany({
    where: { userId, status: 'APPROVED', user: { professionalSubscription: { is: { paidUntil: { gt: now } } } } },
    data,
  });

/** Vai trò và dữ liệu nhãn người bán của người dùng */
export const findSellerAccess = (userId: string) =>
  prisma.user.findUnique({ where: { id: userId }, select: { role: true, ...sellerBadgeSelect } });

export const findAdminApplications = (where: Prisma.PartnerApplicationWhereInput,
  orderBy: Prisma.PartnerApplicationOrderByWithRelationInput[], take: number) =>
  prisma.partnerApplication.findMany({ where, select: adminSelect, orderBy, take });

export const countPending = () => prisma.partnerApplication.count({ where: { status: 'PENDING' } });

export const findApplicationOwner = (db: Db, id: string) =>
  db.partnerApplication.findUnique({ where: { id }, select: { status: true, userId: true } });

/** Đổi hồ sơ đang ở trạng thái [from]; trả về số dòng đã đổi */
export const decideApplication = (db: Db, id: string, from: PartnerStatus, data: Prisma.PartnerApplicationUncheckedUpdateManyInput) =>
  db.partnerApplication.updateMany({ where: { id, status: from }, data });

export const findAdminApplication = (db: Db, id: string) =>
  db.partnerApplication.findUniqueOrThrow({ where: { id }, select: adminSelect });
