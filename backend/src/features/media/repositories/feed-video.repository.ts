import type { Prisma } from '@prisma/client';
import { prisma } from '../../../lib/prisma.js';

/** Ghi nhận video Bảng tin đã kiểm tra (đăng bài chỉ được gắn video có ở đây) */
export const createUpload = (data: { url: string; ownerId: string; bytes: number; durationSeconds: number }) =>
  prisma.feedVideoUpload.create({ data });

/** Ghi nhận video tải thẳng đã xác nhận; đã có thì giữ nguyên */
export const upsertUpload = (data: { url: string; ownerId: string; bytes: number; durationSeconds: number }) =>
  prisma.feedVideoUpload.upsert({ where: { url: data.url }, update: {}, create: data });

/** Video đã ghi nhận đầu tiên có link trong [urls] */
export const findUploadByUrls = (urls: string[]) => prisma.feedVideoUpload.findFirst({ where: { url: { in: urls } } });

/** Link đã ghi nhận trong [urls] */
export const findKnownUrls = (urls: string[]) =>
  prisma.feedVideoUpload.findMany({ where: { url: { in: urls } }, select: { url: true } });

export const findUpload = (db: Prisma.TransactionClient, url: string) => db.feedVideoUpload.findUnique({ where: { url } });
