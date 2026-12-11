import type { Prisma } from '@prisma/client';
import { prisma } from '../../../../lib/prisma.js';

type Db = Prisma.TransactionClient;

/* ---------- Cấu hình AI (một dòng 'default') ---------- */

export const findConfig = (db: Db = prisma) => db.aiConfig.findUnique({ where: { id: 'default' } });

export const upsertConfig = (db: Db, data: Omit<Prisma.AiConfigUncheckedCreateInput, 'id'>) =>
  db.aiConfig.upsert({ where: { id: 'default' }, create: { id: 'default', ...data }, update: data });

/* ---------- Lượt gọi AI (AiCall) ---------- */

export const createCall = (data: Prisma.AiCallUncheckedCreateInput) => prisma.aiCall.create({ data });

export const updateCall = (id: string, data: Prisma.AiCallUncheckedUpdateInput) => prisma.aiCall.update({ where: { id }, data });

/** Đánh dấu lượt soạn thành công [composeId] của [userId] đã được dùng; trả về số dòng đã đổi */
export const markComposeApplied = (userId: string, composeId: string) =>
  prisma.aiCall.updateMany({
    where: { id: composeId, userId, feature: 'compose', status: 'OK' }, data: { applied: true },
  });

/** Xoá lượt gọi tạo trước [before] */
export const deleteCallsBefore = (before: Date) => prisma.aiCall.deleteMany({ where: { createdAt: { lt: before } } });
