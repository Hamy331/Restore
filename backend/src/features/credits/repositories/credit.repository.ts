import { CreditTxnType, Prisma, TopupStatus } from '@prisma/client';
import { prisma } from '../../../lib/prisma.js';

export type Db = Prisma.TransactionClient;

export const findActivePackages = () =>
  prisma.creditPackage.findMany({ where: { active: true }, orderBy: [{ sortOrder: 'asc' }, { priceVnd: 'asc' }] });

export const findActivePackage = (tx: Db, id: string) => tx.creditPackage.findFirst({ where: { id, active: true } });

/** Tổng mọi bút toán của một người = số dư ví */
export async function sumBalance(userId: string) {
  const sum = await prisma.creditTransaction.aggregate({ where: { userId }, _sum: { amount: true } });
  return sum._sum.amount ?? 0;
}

/** Tổng xu đang giữ cho tin chờ duyệt */
export async function sumHeld(userId: string) {
  const sum = await prisma.creditHold.aggregate({ where: { userId, status: 'HELD' }, _sum: { amount: true } });
  return sum._sum.amount ?? 0;
}

export const countTransactions = (userId: string, types?: CreditTxnType[]) =>
  prisma.creditTransaction.count({ where: { userId, ...(types && { type: { in: types } }) } });

export const findTransactions = (userId: string, types: CreditTxnType[] | undefined, skip: number, take: number) =>
  prisma.creditTransaction.findMany({
    where: { userId, ...(types && { type: { in: types } }) },
    orderBy: { createdAt: 'desc' },
    skip,
    take,
    include: { topupOrder: { select: { code: true, method: true, amountVnd: true } } },
  });

/** Đơn chờ trả đã quá hạn của người dùng → EXPIRED */
export const expireStalePending = (tx: Db, userId: string, now: Date) =>
  tx.creditTopupOrder.updateMany({ where: { userId, status: TopupStatus.PENDING, expiresAt: { lte: now } }, data: { status: TopupStatus.EXPIRED } });

export const countPending = (tx: Db, userId: string) =>
  tx.creditTopupOrder.count({ where: { userId, status: TopupStatus.PENDING } });

export const createOrder = (tx: Db, data: Prisma.CreditTopupOrderUncheckedCreateInput) => tx.creditTopupOrder.create({ data });

export const findOrder = (tx: Db, id: string) => tx.creditTopupOrder.findUnique({ where: { id } });

export const findOrderByCode = (tx: Db, code: string) => tx.creditTopupOrder.findUnique({ where: { code } });

/**
 * Đổi sang PAID khi đã nhận tiền, kể cả khi đơn đã hết hạn hoặc bị huỷ trước đó.
 */
export const markOrderPaid = async (tx: Db, id: string, data: {
  providerTxnId: string; paidAt: Date; providerBankCode: string | null; providerCardType: string | null; providerResponseCode: string | null;
}) =>
  (await tx.creditTopupOrder.updateMany({
    where: { id, status: { in: [TopupStatus.PENDING, TopupStatus.EXPIRED, TopupStatus.FAILED] } },
    data: { ...data, status: TopupStatus.PAID },
  })).count;

/** Đổi trạng thái chỉ khi đơn còn PENDING; trả về số dòng đã đổi (0 = người khác đã xử lý) */
export const decidePending = async (tx: Db, id: string, data: Prisma.CreditTopupOrderUncheckedUpdateInput) =>
  (await tx.creditTopupOrder.updateMany({ where: { id, status: TopupStatus.PENDING }, data })).count;

export const createTransactions = (tx: Db, data: Prisma.CreditTransactionUncheckedCreateInput[]) =>
  tx.creditTransaction.createMany({ data });

/** Đơn chờ trả đã quá hạn, quá hạn lâu nhất trước */
export const findExpiredPending = (now: Date, take: number) =>
  prisma.creditTopupOrder.findMany({
    where: { status: TopupStatus.PENDING, expiresAt: { lte: now } },
    select: { id: true, userId: true, code: true },
    orderBy: { expiresAt: 'asc' },
    take,
  });
