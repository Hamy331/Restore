import type { PosterStatus, Prisma } from '@prisma/client';
import { prisma } from '../../../lib/prisma.js';
import { partnerWhere, sellerBadgeSelect } from '../seller-badges.js';

type Db = Prisma.TransactionClient;

const posterSelect = {
  id: true, userId: true, title: true, imageUrl: true, status: true, startsAt: true, endsAt: true, days: true, priceCredits: true,
  holdId: true, listingId: true, rejectReason: true, rejectNote: true, reviewedAt: true, createdAt: true, updatedAt: true,
  listing: { select: { id: true, title: true, images: true, status: true } },
} as const satisfies Prisma.PartnerPosterSelect;

export type PosterRecord = Prisma.PartnerPosterGetPayload<{ select: typeof posterSelect }>;

/** Trạng thái đang giữ chỗ: chờ duyệt hoặc đã duyệt */
const HOLDING: PosterStatus[] = ['PENDING', 'APPROVED'];

/**
 * Khóa lịch poster trang chủ trong transaction: hai lần gửi cùng lúc xếp hàng, lần sau đếm chỗ sau khi lần trước xong.
 * Lấy khóa chung trước rồi mới khóa theo người dùng (luôn cùng thứ tự để không deadlock).
 */
export const lockHomeSlots = (db: Db) => db.$executeRaw`SELECT pg_advisory_xact_lock(hashtext('poster-home-slots'))`;

/** Khóa theo người dùng: hai lần gửi / sửa / dừng cùng lúc của một Đối tác không vượt hạn mức */
export const lockUser = (db: Db, userId: string) =>
  db.$executeRaw`SELECT pg_advisory_xact_lock(hashtext(${`poster-user:${userId}`}))`;

export const findPosters = (db: Db, userId: string, take = 50) =>
  db.partnerPoster.findMany({ where: { userId }, select: posterSelect, orderBy: [{ createdAt: 'desc' }, { id: 'asc' }], take });

export const findPoster = (db: Db, userId: string, id: string) =>
  db.partnerPoster.findFirst({ where: { id, userId }, select: posterSelect });

/** Poster đã gửi trong tháng (tính theo ngày tạo, gồm cả bị từ chối hay đã dừng) */
export const countCreatedSince = (db: Db, userId: string, since: Date) =>
  db.partnerPoster.count({ where: { userId, createdAt: { gte: since } } });

/** Poster của [userId] đang giữ chỗ có khung chạy chồng lên [from, to) */
export const findOwnOverlapping = (db: Db, userId: string, from: Date, to: Date) =>
  db.partnerPoster.findMany({ where: { userId, status: { in: HOLDING }, endsAt: { gt: from }, startsAt: { lt: to } },
    select: { startsAt: true, endsAt: true } });

/** Poster của [userId] đang giữ chỗ (chưa kết thúc) */
export const countHoldingSlots = (db: Db, userId: string, now: Date) =>
  db.partnerPoster.count({ where: { userId, status: { in: HOLDING }, endsAt: { gt: now } } });

/** Khung chạy của mọi poster đang giữ chỗ trang chủ, chồng lên [from, to) */
export const findTakenRanges = (db: Db, from: Date, to: Date) =>
  db.partnerPoster.findMany({
    where: { status: { in: HOLDING }, endsAt: { gt: from }, startsAt: { lt: to } },
    select: { startsAt: true, endsAt: true },
  });

/** Poster đang giữ chỗ chưa kết thúc của [userId] (để dừng hết khi bị thu hồi Đối tác) */
export const findHoldingPosters = (db: Db, userId: string, now: Date) =>
  db.partnerPoster.findMany({
    where: { userId, status: { in: HOLDING }, endsAt: { gt: now } },
    select: { id: true, title: true, status: true, startsAt: true, endsAt: true, holdId: true },
  });

/** Poster chờ duyệt đã qua ngày kết thúc mà admin chưa xử lý (xu vẫn đang giữ) */
export const findExpiredPending = (now: Date, take = 100) =>
  prisma.partnerPoster.findMany({
    where: { status: 'PENDING', endsAt: { lte: now } },
    select: { id: true, userId: true, title: true, holdId: true },
    orderBy: { endsAt: 'asc' },
    take,
  });

/** Thời điểm admin từ chối poster của [userId] từ [since], mới nhất trước (lấy từ nhật ký admin nên sửa poster không xóa được) */
export async function findRejectionTimes(db: Db, userId: string, since: Date) {
  const rows = await db.$queryRaw<{ createdAt: Date }[]>`
    SELECT a."createdAt" FROM "AdminAudit" a
    JOIN "PartnerPoster" p ON p.id = a."targetId"
    WHERE a.action = 'POSTER_REJECT' AND p."userId" = ${userId} AND a."createdAt" >= ${since}
    ORDER BY a."createdAt" DESC`;
  return rows.map((row) => row.createdAt);
}

/** Tin còn đang bán của [ownerId] (để poster mở tin đó) */
export const findOwnAvailableListing = (db: Db, ownerId: string, id: string) =>
  db.listing.findFirst({ where: { id, ownerId, status: 'AVAILABLE' }, select: { id: true } });

export const createPoster = (db: Db, data: Prisma.PartnerPosterUncheckedCreateInput) =>
  db.partnerPoster.create({ data, select: posterSelect });

export const updatePoster = (db: Db, id: string, data: Prisma.PartnerPosterUncheckedUpdateInput) =>
  db.partnerPoster.update({ where: { id }, data, select: posterSelect });

/* ---------- hiển thị ---------- */

const ownerCard = { select: { id: true, fullName: true, username: true, avatarUrl: true } } as const;

const runningPosterSelect = {
  id: true, title: true, imageUrl: true, startsAt: true, endsAt: true, listingId: true, user: ownerCard,
} as const satisfies Prisma.PartnerPosterSelect;

export type RunningPosterRecord = Prisma.PartnerPosterGetPayload<{ select: typeof runningPosterSelect }>;

/** Poster đã duyệt đang chạy của Đối tác còn hiệu lực (của [userId] nếu có), cũ trước để ai đặt trước hiện trước */
export const findRunningPosters = (now: Date, { userId, take }: { userId?: string; take: number }) =>
  prisma.partnerPoster.findMany({
    where: {
      status: 'APPROVED', startsAt: { lte: now }, endsAt: { gt: now },
      user: { ...partnerWhere(now), ...(userId ? { id: userId } : {}) },
    },
    select: runningPosterSelect,
    orderBy: [{ startsAt: 'asc' }, { id: 'asc' }],
    take,
  });

/* ---------- admin ---------- */

const adminPosterSelect = {
  ...posterSelect,
  reviewedById: true,
  user: { select: { id: true, email: true, fullName: true, avatarUrl: true, partnerApplication: { select: { businessName: true, status: true } } } },
} as const satisfies Prisma.PartnerPosterSelect;

export type AdminPosterRecord = Prisma.PartnerPosterGetPayload<{ select: typeof adminPosterSelect }>;

/** Danh sách duyệt: chờ duyệt cũ nhất trước, trạng thái khác mới nhất trước */
export const findPostersForAdmin = (status: PosterStatus | undefined, take = 100) =>
  prisma.partnerPoster.findMany({
    where: status ? { status } : {},
    select: adminPosterSelect,
    orderBy: status === 'PENDING' ? [{ createdAt: 'asc' }, { id: 'asc' }] : [{ updatedAt: 'desc' }, { id: 'asc' }],
    take,
  });

export const findPosterForAdmin = (db: Db, id: string) =>
  db.partnerPoster.findUnique({ where: { id }, select: adminPosterSelect });

export const countPending = () => prisma.partnerPoster.count({ where: { status: 'PENDING' } });

/** Dữ liệu nhãn người bán (Đối tác, Professional, gói Business) của [userId] */
export const findSellerBadges = (db: Db, userId: string) =>
  db.user.findUnique({ where: { id: userId }, select: sellerBadgeSelect });

/** Dừng poster nếu vẫn chờ duyệt; trả về số dòng đã đổi */
export const stopIfPending = (db: Db, id: string) =>
  db.partnerPoster.updateMany({ where: { id, status: 'PENDING' }, data: { status: 'STOPPED' } });

export const findPosterOwner = (db: Db, id: string) =>
  db.partnerPoster.findUnique({ where: { id }, select: { userId: true } });
