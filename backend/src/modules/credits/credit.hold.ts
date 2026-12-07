import { CreditBucket, CreditHoldStatus, CreditTxnType } from '@prisma/client';
import { AppError } from '../../common/errors/app-error.js';
import type { Db } from './repositories/credit.repository.js';
import { BONUS_TTL_MS, PAID_TTL_MS, summarizeWallet } from './credit.type.js';

/** Số xu có dấu chấm ngăn cách nghìn: 20.000 */
const xu = (amount: number) => amount.toLocaleString('vi-VN');

/**
 * Giữ xu khi đăng tin vượt hạn mức. Xu bị trừ khỏi số dư ngay lúc gửi tin (bút toán SPEND),
 * admin duyệt thì tiêu hẳn (CAPTURED), từ chối thì hoàn đúng loại xu đã trừ (bút toán REFUND).
 * Mọi hàm chạy trong transaction của luồng đăng tin / kiểm duyệt.
 */

async function balance(tx: Db, userId: string) {
  const rows = await tx.creditTransaction.groupBy({ by: ['bucket'], where: { userId }, _sum: { amount: true } });
  return summarizeWallet(rows.map((row) => ({ bucket: row.bucket, amount: row._sum.amount ?? 0 })), null);
}

/** Số xu đang dùng được của người dùng (trong transaction) */
export const availableCredits = async (tx: Db, userId: string) => (await balance(tx, userId)).available;

/** Chia số xu cần trừ: xu tặng trước, xu nạp sau */
export function splitSpend(amount: number, bonus: number) {
  const bonusAmount = Math.min(Math.max(0, bonus), amount);
  return { bonusAmount, paidAmount: amount - bonusAmount };
}

/**
 * Trừ [amount] xu cho tin [listingId]. Không đủ xu thì 409 NOT_ENOUGH_CREDITS; [purpose] là việc
 * người dùng đang làm, ghép vào câu báo lỗi "Cần N xu để [purpose]" (mặc định: đăng tin này).
 */
export async function holdForListing(tx: Db, { userId, listingId, amount, note, purpose = 'đăng tin này' }:
  { userId: string; listingId: string; amount: number; note: string; purpose?: string }) {
  const wallet = await balance(tx, userId);
  if (wallet.available < amount) {
    throw new AppError(409, 'NOT_ENOUGH_CREDITS', `Cần ${xu(amount)} xu để ${purpose}, ví của bạn còn ${xu(wallet.available)} xu.`,
      undefined, { required: amount, available: wallet.available, missing: amount - wallet.available });
  }
  const { bonusAmount, paidAmount } = splitSpend(amount, wallet.bonus);
  const hold = await tx.creditHold.create({ data: { userId, listingId, amount, bonusAmount, paidAmount } });
  const base = { userId, holdId: hold.id, type: CreditTxnType.SPEND, note };
  await tx.creditTransaction.createMany({
    data: [
      ...(bonusAmount > 0 ? [{ ...base, bucket: CreditBucket.BONUS, amount: -bonusAmount }] : []),
      ...(paidAmount > 0 ? [{ ...base, bucket: CreditBucket.PAID, amount: -paidAmount }] : []),
    ],
  });
  return hold;
}

/**
 * Trừ hẳn [amount] xu cho dịch vụ không gắn với tin (mua / nâng cấp gói). Không đủ xu thì 409 NOT_ENOUGH_CREDITS.
 * Ghi một CreditHold đã CAPTURED để sổ cái giữ được phần xu tặng / xu nạp đã trừ.
 * [held]: giữ xu chờ duyệt (CreditHold HELD, VD poster Đối tác), duyệt thì captureHold, từ chối thì releaseHold.
 */
export async function spendCredits(tx: Db, { userId, amount, note, held = false }:
  { userId: string; amount: number; note: string; held?: boolean }) {
  if (amount <= 0) return null;
  const wallet = await balance(tx, userId);
  if (wallet.available < amount) {
    throw new AppError(409, 'NOT_ENOUGH_CREDITS', `Cần ${xu(amount)} xu, ví của bạn còn ${xu(wallet.available)} xu.`,
      undefined, { required: amount, available: wallet.available, missing: amount - wallet.available });
  }
  const { bonusAmount, paidAmount } = splitSpend(amount, wallet.bonus);
  const hold = await tx.creditHold.create({
    data: { userId, amount, bonusAmount, paidAmount, status: held ? CreditHoldStatus.HELD : CreditHoldStatus.CAPTURED },
  });
  const base = { userId, holdId: hold.id, type: CreditTxnType.SPEND, note: note.slice(0, 200) };
  await tx.creditTransaction.createMany({
    data: [
      ...(bonusAmount > 0 ? [{ ...base, bucket: CreditBucket.BONUS, amount: -bonusAmount }] : []),
      ...(paidAmount > 0 ? [{ ...base, bucket: CreditBucket.PAID, amount: -paidAmount }] : []),
    ],
  });
  return hold;
}

/** Tin được duyệt: xu đang giữ tiêu hẳn */
export const captureListingHold = (tx: Db, listingId: string) =>
  tx.creditHold.updateMany({ where: { listingId, status: CreditHoldStatus.HELD }, data: { status: CreditHoldStatus.CAPTURED } });

/** Tin bị từ chối: hoàn xu đang giữ về đúng loại. Trả về số xu đã hoàn (0 nếu không có gì giữ). */
export async function releaseListingHold(tx: Db, listingId: string, note: string, now: Date = new Date()) {
  const holds = await tx.creditHold.findMany({ where: { listingId, status: CreditHoldStatus.HELD } });
  let refunded = 0;
  for (const hold of holds) {
    const changed = await tx.creditHold.updateMany({ where: { id: hold.id, status: CreditHoldStatus.HELD }, data: { status: CreditHoldStatus.RELEASED } });
    if (!changed.count) continue;
    const base = { userId: hold.userId, holdId: hold.id, type: CreditTxnType.REFUND, note };
    await tx.creditTransaction.createMany({
      data: [
        ...(hold.bonusAmount > 0 ? [{ ...base, bucket: CreditBucket.BONUS, amount: hold.bonusAmount, expiresAt: new Date(now.getTime() + BONUS_TTL_MS) }] : []),
        ...(hold.paidAmount > 0 ? [{ ...base, bucket: CreditBucket.PAID, amount: hold.paidAmount, expiresAt: new Date(now.getTime() + PAID_TTL_MS) }] : []),
      ],
    });
    refunded += hold.amount;
  }
  return refunded;
}


/** Duyệt dịch vụ đang giữ xu (VD poster Đối tác): xu tiêu hẳn. Trả true khi vừa chuyển HELD → CAPTURED */
export async function captureHold(tx: Db, holdId: string) {
  const { count } = await tx.creditHold.updateMany({ where: { id: holdId, status: CreditHoldStatus.HELD }, data: { status: CreditHoldStatus.CAPTURED } });
  return count > 0;
}

/**
 * Hoàn xu của [holdId] về đúng loại (từ chối / hủy trước khi chạy). Mặc định chỉ hoàn xu còn giữ (HELD);
 * [captured] thì hoàn cả xu đã tiêu (VD poster đã duyệt mà Đối tác hủy trước ngày chạy).
 * Trả số xu đã hoàn (0 nếu đã hoàn rồi).
 */
export async function releaseHold(tx: Db, holdId: string, note: string, now: Date = new Date(), { captured = false } = {}) {
  const hold = await tx.creditHold.findUnique({ where: { id: holdId } });
  if (!hold) return 0;
  const from = captured ? [CreditHoldStatus.HELD, CreditHoldStatus.CAPTURED] : [CreditHoldStatus.HELD];
  const changed = await tx.creditHold.updateMany({ where: { id: hold.id, status: { in: from } }, data: { status: CreditHoldStatus.RELEASED } });
  if (!changed.count) return 0;
  const base = { userId: hold.userId, holdId: hold.id, type: CreditTxnType.REFUND, note: note.slice(0, 200) };
  await tx.creditTransaction.createMany({
    data: [
      ...(hold.bonusAmount > 0 ? [{ ...base, bucket: CreditBucket.BONUS, amount: hold.bonusAmount, expiresAt: new Date(now.getTime() + BONUS_TTL_MS) }] : []),
      ...(hold.paidAmount > 0 ? [{ ...base, bucket: CreditBucket.PAID, amount: hold.paidAmount, expiresAt: new Date(now.getTime() + PAID_TTL_MS) }] : []),
    ],
  });
  return hold.amount;
}
