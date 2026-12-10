import { CreditHoldStatus, CreditTxnType } from '@prisma/client';
import { AppError } from '../../common/errors/app-error.js';
import type { Db } from './repositories/credit.repository.js';
import { PAID_TTL_MS } from './credit.type.js';

/** Số xu có dấu chấm ngăn cách nghìn: 20.000 */
const xu = (amount: number) => amount.toLocaleString('vi-VN');

/**
 * Giữ xu khi đăng tin vượt hạn mức. Xu bị trừ khỏi số dư ngay lúc gửi tin (bút toán SPEND),
 * admin duyệt thì tiêu hẳn (CAPTURED), từ chối thì hoàn lại số xu đã trừ (bút toán REFUND).
 * Mọi hàm chạy trong transaction của luồng đăng tin / kiểm duyệt.
 */

/** Số xu đang dùng được của người dùng (trong transaction) */
export async function availableCredits(tx: Db, userId: string) {
  const sum = await tx.creditTransaction.aggregate({ where: { userId }, _sum: { amount: true } });
  return Math.max(0, sum._sum.amount ?? 0);
}

/**
 * Trừ [amount] xu cho tin [listingId]. Không đủ xu thì 409 NOT_ENOUGH_CREDITS; [purpose] là việc
 * người dùng đang làm, ghép vào câu báo lỗi "Cần N xu để [purpose]" (mặc định: đăng tin này).
 */
export async function holdForListing(tx: Db, { userId, listingId, amount, note, purpose = 'đăng tin này' }:
  { userId: string; listingId: string; amount: number; note: string; purpose?: string }) {
  const available = await availableCredits(tx, userId);
  if (available < amount) {
    throw new AppError(409, 'NOT_ENOUGH_CREDITS', `Cần ${xu(amount)} xu để ${purpose}, ví của bạn còn ${xu(available)} xu.`,
      undefined, { required: amount, available, missing: amount - available });
  }
  const hold = await tx.creditHold.create({ data: { userId, listingId, amount } });
  await tx.creditTransaction.create({ data: { userId, holdId: hold.id, type: CreditTxnType.SPEND, note, amount: -amount } });
  return hold;
}

/**
 * Trừ hẳn [amount] xu cho dịch vụ không gắn với tin (mua / nâng cấp gói). Không đủ xu thì 409 NOT_ENOUGH_CREDITS.
 * Ghi một CreditHold đã CAPTURED để sổ cái biết số xu đã trừ cho việc gì.
 * [held]: giữ xu chờ duyệt (CreditHold HELD, VD poster Đối tác), duyệt thì captureHold, từ chối thì releaseHold.
 */
export async function spendCredits(tx: Db, { userId, amount, note, held = false }:
  { userId: string; amount: number; note: string; held?: boolean }) {
  if (amount <= 0) return null;
  const available = await availableCredits(tx, userId);
  if (available < amount) {
    throw new AppError(409, 'NOT_ENOUGH_CREDITS', `Cần ${xu(amount)} xu, ví của bạn còn ${xu(available)} xu.`,
      undefined, { required: amount, available, missing: amount - available });
  }
  const hold = await tx.creditHold.create({
    data: { userId, amount, status: held ? CreditHoldStatus.HELD : CreditHoldStatus.CAPTURED },
  });
  await tx.creditTransaction.create({ data: { userId, holdId: hold.id, type: CreditTxnType.SPEND, note: note.slice(0, 200), amount: -amount } });
  return hold;
}

/** Bút toán hoàn [hold.amount] xu (hạn dùng như xu nạp mới); giữ 0 xu thì không ghi gì */
async function refund(tx: Db, hold: { id: string; userId: string; amount: number }, note: string, now: Date) {
  if (hold.amount <= 0) return;
  await tx.creditTransaction.create({ data: {
    userId: hold.userId, holdId: hold.id, type: CreditTxnType.REFUND, note: note.slice(0, 200),
    amount: hold.amount, expiresAt: new Date(now.getTime() + PAID_TTL_MS),
  } });
}

/** Tin được duyệt: xu đang giữ tiêu hẳn */
export const captureListingHold = (tx: Db, listingId: string) =>
  tx.creditHold.updateMany({ where: { listingId, status: CreditHoldStatus.HELD }, data: { status: CreditHoldStatus.CAPTURED } });

/** Tin bị từ chối: hoàn xu đang giữ về ví. Trả về số xu đã hoàn (0 nếu không có gì giữ). */
export async function releaseListingHold(tx: Db, listingId: string, note: string, now: Date = new Date()) {
  const holds = await tx.creditHold.findMany({ where: { listingId, status: CreditHoldStatus.HELD } });
  let refunded = 0;
  for (const hold of holds) {
    const changed = await tx.creditHold.updateMany({ where: { id: hold.id, status: CreditHoldStatus.HELD }, data: { status: CreditHoldStatus.RELEASED } });
    if (!changed.count) continue;
    await refund(tx, hold, note, now);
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
 * Hoàn xu của [holdId] về ví (từ chối / hủy trước khi chạy). Mặc định chỉ hoàn xu còn giữ (HELD);
 * [captured] thì hoàn cả xu đã tiêu (VD poster đã duyệt mà Đối tác hủy trước ngày chạy).
 * Trả số xu đã hoàn (0 nếu đã hoàn rồi).
 */
export async function releaseHold(tx: Db, holdId: string, note: string, now: Date = new Date(), { captured = false } = {}) {
  const hold = await tx.creditHold.findUnique({ where: { id: holdId } });
  if (!hold) return 0;
  const from = captured ? [CreditHoldStatus.HELD, CreditHoldStatus.CAPTURED] : [CreditHoldStatus.HELD];
  const changed = await tx.creditHold.updateMany({ where: { id: hold.id, status: { in: from } }, data: { status: CreditHoldStatus.RELEASED } });
  if (!changed.count) return 0;
  await refund(tx, hold, note, now);
  return hold.amount;
}
