import { Prisma, StoreTier } from '@prisma/client';
import { prisma } from '../../../lib/prisma.js';
import type { Db } from './quota.repository.js';

const orderUser = { select: { id: true, email: true, fullName: true } } as const;

export const findAllCategories = () => prisma.category.findMany({ orderBy: { name: 'asc' } });

export const findPackagesByTier = (tiers: StoreTier[]) =>
  prisma.storePackage.findMany({ where: { tier: { in: tiers }, active: true }, orderBy: { priorityLevel: 'asc' } });

export const findPackage = (tx: Db, id: string) => tx.storePackage.findUnique({ where: { id } });

export const findPendingOrder = (tx: Db, userId: string) => tx.storeOrder.findFirst({ where: { userId, status: 'PENDING' } });

export const findLatestPendingOrderSummary = (tx: Db, userId: string) =>
  tx.storeOrder.findFirst({
    where: { userId, status: 'PENDING' },
    select: { id: true, createdAt: true, amount: true },
    orderBy: { createdAt: 'desc' },
  });

export const createOrder = (tx: Db, data: Prisma.StoreOrderUncheckedCreateInput) =>
  tx.storeOrder.create({ data, include: { package: true } });

export const findPendingOrders = () =>
  prisma.storeOrder.findMany({
    where: { status: 'PENDING' },
    include: { user: orderUser, package: true },
    orderBy: { createdAt: 'asc' },
    take: 100,
  });

export const findOrderForApproval = (tx: Db, id: string) =>
  tx.storeOrder.findUnique({
    where: { id },
    include: { user: { select: { role: true, status: true } } },
  });

/** Đổi trạng thái đơn khi còn PENDING; trả về số dòng đổi */
export async function decidePendingOrder(tx: Db, id: string, status: 'CONFIRMED' | 'REJECTED', decidedAt: Date) {
  return (await tx.storeOrder.updateMany({ where: { id, status: 'PENDING' }, data: { status, decidedAt } })).count;
}

/** Mua / gia hạn / nâng gói: kỳ mới, [autoRenew] theo lựa chọn lúc mua, bỏ hẹn gói kỳ sau */
export const upsertSubscription = (tx: Db, userId: string,
  { autoRenew, ...period }: { packageId: string; periodMonths: number; startsAt: Date; endsAt: Date; autoRenew: boolean }) => {
  const data = { ...period, autoRenew, nextPackageId: null, nextPeriodMonths: null };
  return tx.storeSubscription.upsert({
    where: { userId },
    create: { userId, ...data },
    update: data,
    include: { package: true },
  });
};

export const findSubscription = (tx: Db, userId: string) =>
  tx.storeSubscription.findUnique({ where: { userId }, include: { package: true } });

/** Đổi lựa chọn kỳ sau của gói đang dùng */
export const updateRenewal = (tx: Db, userId: string,
  data: { autoRenew: boolean; nextPackageId: string | null; nextPeriodMonths: number | null }) =>
  tx.storeSubscription.update({ where: { userId }, data });

/** Gia hạn xong: gói / kỳ mới nối tiếp ngày hết hạn cũ, bỏ hẹn kỳ sau. Chỉ đổi khi hạn chưa bị đổi (chống chạy trùng) */
export async function renewSubscription(tx: Db, userId: string, oldEndsAt: Date,
  data: { packageId: string; periodMonths: number; startsAt: Date; endsAt: Date }) {
  return (await tx.storeSubscription.updateMany({
    where: { userId, endsAt: oldEndsAt, autoRenew: true },
    data: { ...data, nextPackageId: null, nextPeriodMonths: null },
  })).count;
}

/** Gói trả phí bật tự gia hạn, hết hạn trong (from, to] (job gia hạn) */
export const findSubscriptionsToRenew = (from: Date, to: Date) =>
  prisma.storeSubscription.findMany({
    where: { autoRenew: true, endsAt: { gt: from, lte: to }, package: { tier: { not: 'PERSONAL' } } },
    select: { userId: true, endsAt: true },
    orderBy: { endsAt: 'asc' },
    take: 200,
  });

/* ---------- Quản trị ---------- */

/** Mọi gói cửa hàng (kể cả PERSONAL), ưu tiên thấp trước */
export const findAllPackages = () => prisma.storePackage.findMany({ orderBy: { priorityLevel: 'asc' } });

/** Đơn mua gói, mới trước, kèm người mua, gói */
export function findOrderPage(status: Prisma.StoreOrderWhereInput['status'] | undefined, skip: number, take: number) {
  const where: Prisma.StoreOrderWhereInput = status ? { status } : {};
  return Promise.all([
    prisma.storeOrder.findMany({ where, take, skip, orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
      include: { user: { select: { fullName: true, email: true } }, package: true } }),
    prisma.storeOrder.count({ where }),
  ]);
}

export const findPackageOrThrow = (tx: Db, id: string) => tx.storePackage.findUniqueOrThrow({ where: { id } });

export const updatePackage = (tx: Db, id: string, data: Prisma.StorePackageUpdateInput) => tx.storePackage.update({ where: { id }, data });

/** Đơn kèm tên gói, để báo người mua khi đơn bị từ chối */
export const findOrderSummary = (tx: Db, id: string) =>
  tx.storeOrder.findUnique({ where: { id }, select: { userId: true, package: { select: { name: true } } } });

/** Gói cửa hàng (không phải Cá nhân) hết hạn trong (from, to], kèm tên gói (job nhắc gói) */
export const findSubscriptionsEnding = (from: Date, to: Date) =>
  prisma.storeSubscription.findMany({
    where: { endsAt: { gt: from, lte: to }, package: { tier: { not: 'PERSONAL' } } },
    select: { userId: true, packageId: true, endsAt: true, autoRenew: true, package: { select: { name: true } } },
    take: 500,
  });
