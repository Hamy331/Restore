import { randomInt } from 'node:crypto';
import { CreditTxnType } from '@prisma/client';

/** Đơn nạp chờ trả quá 15 phút thì hết hạn */
export const TOPUP_TTL_MS = 15 * 60 * 1000;
/** Mỗi người giữ tối đa 3 đơn đang chờ trả cùng lúc */
export const MAX_PENDING_TOPUPS = 3;
/** Xu nạp hết hạn sau 12 tháng */
export const PAID_TTL_MS = 365 * 24 * 60 * 60 * 1000;

/** Bộ lọc lịch sử trên app → loại bút toán */
export const HISTORY_FILTERS: Record<string, CreditTxnType[]> = {
  topup: [CreditTxnType.TOPUP],
  spend: [CreditTxnType.SPEND, CreditTxnType.EXPIRE],
  refund: [CreditTxnType.REFUND],
};

/**
 * Số dư ví = tổng mọi bút toán. Xu giữ cho tin chờ duyệt đã bị trừ khỏi số dư
 * (bút toán SPEND), [held] chỉ để hiển thị "đang giữ".
 */
export const summarizeWallet = (total: number, held = 0) => ({ available: Math.max(0, total), held });

const CODE_ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

/**
 * Mã đơn ngắn, VD RS8F2K1X (bỏ 0/O/1/I dễ nhầm): tiền tố RS, 6 ký tự số và chữ. Dùng số ngẫu nhiên mật mã.
 * Cũng là vnp_TxnRef gửi VNPAY (duy nhất, không dấu).
 * random(n) trả về số nguyên trong [0, n).
 */
export function topupCode(random: (max: number) => number = randomInt) {
  let code = 'RS';
  for (let i = 0; i < 6; i++) code += CODE_ALPHABET[random(CODE_ALPHABET.length)];
  return code;
}

/**
 * Giả lập kết quả trả tiền chỉ bật khi PAYMENT_MODE="sandbox" được đặt rõ và không phải production.
 * Thiếu PAYMENT_MODE thì tắt (an toàn khi deploy quên biến). Không bao giờ có tiền thật đi qua đây.
 */
export const sandboxEnabled = (env: NodeJS.ProcessEnv = process.env) =>
  env.NODE_ENV !== 'production' && env.PAYMENT_MODE?.trim() === 'sandbox';
