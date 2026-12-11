import { prisma } from '../../../lib/prisma.js';
import type { Prisma, SupportTicketStatus } from '@prisma/client';

type Db = Prisma.TransactionClient;

export const findMine = (userId: string, skip: number, take: number) =>
  prisma.supportTicket.findMany({
    where: { userId },
    skip,
    take,
    orderBy: { updatedAt: 'desc' },
    include: { messages: { orderBy: { createdAt: 'asc' } } },
  });

/** Tạo ticket kèm tin nhắn đầu tiên của người dùng (và ảnh đính kèm) */
export const createWithMessage = (userId: string, subject: string, content: string, images: string[] = []) =>
  prisma.supportTicket.create({
    data: { userId, subject, messages: { create: { authorId: userId, isAdmin: false, content, images } } },
  });

export const findOpenOf = (tx: Db, id: string, userId: string) =>
  tx.supportTicket.findFirst({ where: { id, userId, status: 'OPEN' } });

export const touch = (tx: Db, id: string) => tx.supportTicket.update({ where: { id }, data: { updatedAt: new Date() } });

export const createUserMessage = (tx: Db, ticketId: string, authorId: string, content: string) =>
  tx.supportMessage.create({ data: { ticketId, authorId, isAdmin: false, content } });

/* ---------- Quản trị ---------- */

/** Điều kiện lọc danh sách admin: trạng thái, và từ khoá khớp tiêu đề, tên hoặc email người gửi (không phân biệt hoa thường) */
export function adminWhere(status?: SupportTicketStatus, q?: string): Prisma.SupportTicketWhereInput {
  const contains = (value: string) => ({ contains: value, mode: 'insensitive' as const });
  return {
    status,
    ...(q && {
      OR: [{ subject: contains(q) }, { user: { fullName: contains(q) } }, { user: { email: contains(q) } }],
    }),
  };
}

/** Yêu cầu hỗ trợ kèm tin nhắn, cập nhật gần nhất trước; lọc theo trạng thái và từ khoá nếu có */
export function findPage(skip: number, take: number, status?: SupportTicketStatus, q?: string) {
  const where = adminWhere(status, q);
  return Promise.all([
    prisma.supportTicket.findMany({ where, skip, take, orderBy: [{ updatedAt: 'desc' }, { id: 'desc' }], include: { messages: { orderBy: { createdAt: 'asc' } } } }),
    prisma.supportTicket.count({ where }),
  ]);
}

/** Tên và email người gửi theo userId của các ticket */
export const findSenders = (ids: string[]) =>
  prisma.user.findMany({ where: { id: { in: ids } }, select: { id: true, fullName: true, email: true } });

/** Đánh dấu có hoạt động mới khi yêu cầu còn mở và updatedAt như lúc đọc; trả về số dòng đổi */
export async function touchOpenWhereVersion(tx: Db, id: string, updatedAt: Date) {
  return (await tx.supportTicket.updateMany({ where: { id, status: 'OPEN', updatedAt }, data: { updatedAt: new Date() } })).count;
}

export const createAdminMessage = (tx: Db, ticketId: string, authorId: string, content: string) =>
  tx.supportMessage.create({ data: { ticketId, authorId, isAdmin: true, content } });

/** Chủ yêu cầu và tiêu đề, để báo cho người gửi khi admin trả lời */
export const findOwner = (tx: Db, id: string) =>
  tx.supportTicket.findUnique({ where: { id }, select: { userId: true, subject: true } });

/** Đóng yêu cầu ngay sau khi trả lời trong cùng transaction (không cần so updatedAt lần nữa) */
export const resolve = (tx: Db, id: string) =>
  tx.supportTicket.update({ where: { id }, data: { status: 'RESOLVED' } });

export async function setStatusWhereVersion(tx: Db, id: string, updatedAt: Date, status: SupportTicketStatus) {
  return (await tx.supportTicket.updateMany({ where: { id, updatedAt }, data: { status } })).count;
}
