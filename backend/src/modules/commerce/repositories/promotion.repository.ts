import { Prisma, PromotionKind } from '@prisma/client';
import { randomUUID } from 'node:crypto';
import { prisma } from '../../../lib/prisma.js';
import type { Db } from './quota.repository.js';

/* ---------- Gói đẩy tin ---------- */

export const findAllPackages = () =>
  prisma.promotionPackage.findMany({ orderBy: [{ kind: 'asc' }, { durationDays: 'asc' }] });

export const findActivePackage = (tx: Db, id: string) => tx.promotionPackage.findFirst({ where: { id, active: true } });

/** Gói đang bán của một loại, thời lượng ngắn trước */
export const findActivePackagesOfKind = (tx: Db, kind: PromotionKind) =>
  tx.promotionPackage.findMany({ where: { kind, active: true }, orderBy: [{ durationDays: 'asc' }, { id: 'asc' }] });

export const createPackage = (tx: Db, data: Omit<Prisma.PromotionPackageCreateInput, 'id'>) =>
  tx.promotionPackage.create({ data: { id: randomUUID(), ...data } });

export const findPackageWithUsage = (tx: Db, id: string) =>
  tx.promotionPackage.findUnique({ where: { id }, include: { _count: { select: { promotions: true, orders: true } } } });

export async function updatePackage(tx: Db, id: string, data: Prisma.PromotionPackageUpdateManyMutationInput) {
  return (await tx.promotionPackage.updateMany({ where: { id }, data })).count;
}

export const findPackage = (tx: Db, id: string) => tx.promotionPackage.findUniqueOrThrow({ where: { id } });

/* ---------- Đẩy tin ---------- */

export const findMyPromotions = (userId: string) =>
  prisma.promotion.findMany({
    where: { userId },
    include: { package: true, listing: { select: { id: true, title: true, status: true } } },
    orderBy: { createdAt: 'desc' },
    take: 50,
  });

/** Quảng cáo cùng loại còn hiệu lực trên tin, hết hạn muộn nhất trước */
export const findRunningPromotion = (tx: Db, listingId: string, kind: PromotionKind, now: Date) =>
  tx.promotion.findFirst({
    where: { listingId, endsAt: { gt: now }, package: { kind } },
    orderBy: { endsAt: 'desc' },
  });

/** Lượt quảng bá gần nhất của một tin (đẩy tin, Hot sale), mới trước */
export const findListingPromotions = (tx: Db, listingId: string, take = 10) =>
  tx.promotion.findMany({
    where: { listingId },
    include: { package: { select: { kind: true, durationDays: true } } },
    orderBy: { startsAt: 'desc' },
    take,
  });

/** Quảng bá còn hiệu lực của nhiều tin (trang Boost) */
export const findRunningPromotionsOf = (tx: Db, listingIds: string[], now: Date) =>
  tx.promotion.findMany({
    where: { listingId: { in: listingIds }, endsAt: { gt: now } },
    select: { listingId: true, endsAt: true, package: { select: { kind: true } } },
  });

/** Loại các lượt quảng bá người dùng đã dùng từ [since] (đếm theo tháng) */
export const findPromotionKindsSince = (tx: Db, userId: string, since: Date) =>
  tx.promotion.findMany({ where: { userId, startsAt: { gte: since } }, select: { package: { select: { kind: true } } } });

export const createPromotion = (tx: Db, data: Prisma.PromotionUncheckedCreateInput) =>
  tx.promotion.create({ data, include: { package: true } });

/* ---------- Đơn mua đẩy tin ---------- */

/** Đơn đẩy tin cho trang quản trị, mới trước, kèm người mua, gói, tin */
export function findOrderPage(status: Prisma.PromotionOrderWhereInput['status'] | undefined, skip: number, take: number) {
  const where: Prisma.PromotionOrderWhereInput = status ? { status } : {};
  return Promise.all([
    prisma.promotionOrder.findMany({ where, take, skip, orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
      include: { user: { select: { fullName: true, email: true } }, package: true, listing: { select: { id: true, title: true } } } }),
    prisma.promotionOrder.count({ where }),
  ]);
}

/**
 * Lượt quảng bá đã kết thúc trong [since, now] của tin còn hiển thị, kèm gói và tin
 * (job báo hết thời gian đẩy tin / Hot sale)
 */
export const findEndedPromotions = (since: Date, now: Date, take = 500) =>
  prisma.promotion.findMany({
    where: { endsAt: { gt: since, lte: now }, listing: { status: 'AVAILABLE' } },
    include: { package: { select: { kind: true } }, listing: { select: { id: true, ownerId: true, title: true, images: true } } },
    orderBy: { endsAt: 'asc' },
    take,
  });
