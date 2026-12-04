import { Prisma } from '@prisma/client';
import { prisma } from '../../lib/prisma.js';
import { AppError } from '../errors/app-error.js';

type Db = Prisma.TransactionClient | typeof prisma;

/**
 * Đăng tin, nhắn tin, trả giá và chấp nhận đề nghị cần số điện thoại đã xác minh.
 * Tắt bằng REQUIRE_VERIFIED_PHONE=false (VD khi dịch vụ SMS tạm hỏng).
 */
export const phoneVerificationRequired = () => process.env.REQUIRE_VERIFIED_PHONE?.trim().toLowerCase() !== 'false';

export const phoneNotVerified = () =>
  new AppError(403, 'PHONE_NOT_VERIFIED', 'Vui lòng xác minh số điện thoại trước khi đăng tin, nhắn tin hoặc giao dịch.');

/**
 * Chặn [userId] nếu chưa xác minh số điện thoại. Admin không bị chặn; [peerIds] có admin
 * (VD admin nhắn hỏi về tin vi phạm) thì người dùng vẫn trả lời được.
 */
export async function assertVerifiedPhone(userId: string, { db = prisma, peerIds = [] }: { db?: Db; peerIds?: string[] } = {}) {
  if (!phoneVerificationRequired()) return;
  const users = await db.user.findMany({
    where: { id: { in: [userId, ...peerIds] } },
    select: { id: true, role: true, phoneVerifiedAt: true },
  });
  const self = users.find((user) => user.id === userId);
  if (self?.phoneVerifiedAt || self?.role === 'ADMIN') return;
  if (users.some((user) => user.id !== userId && user.role === 'ADMIN')) return;
  throw phoneNotVerified();
}
