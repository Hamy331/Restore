import { Prisma } from '@prisma/client';
import { prisma } from '../../../lib/prisma.js';
import type { ExtraTermCode } from '../content-flags.js';

type Db = Prisma.TransactionClient;

const select = { id: true, term: true, code: true, createdAt: true } as const;

/** Từ admin thêm vào bộ lọc nội dung, mới trước */
export const findAll = () => prisma.bannedTerm.findMany({ select, orderBy: { createdAt: 'desc' } });

/** Mọi từ trong bộ lọc (không sắp xếp) */
export const findTerms = () => prisma.bannedTerm.findMany({ select });

export const findByTerm = (term: string) => prisma.bannedTerm.findUnique({ where: { term } });

export const create = (db: Db, data: { term: string; code: ExtraTermCode }) => db.bannedTerm.create({ data, select });

export const findById = (db: Db, id: string) => db.bannedTerm.findUnique({ where: { id }, select });

export const remove = (db: Db, id: string) => db.bannedTerm.delete({ where: { id } });
