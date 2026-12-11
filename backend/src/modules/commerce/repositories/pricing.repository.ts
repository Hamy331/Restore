import { Prisma } from '@prisma/client';
import { prisma } from '../../../lib/prisma.js';
import type { ProfessionalConfigInput, QuotaGroupInput } from '../pricing-admin.validator.js';

type Db = Prisma.TransactionClient;

/* ---------- người bán Professional ---------- */

export const findProfessionalConfig = (db: Db = prisma) => db.professionalConfig.findUnique({ where: { id: 'default' } });

export const upsertProfessionalConfig = (db: Db, data: ProfessionalConfigInput) =>
  db.professionalConfig.upsert({ where: { id: 'default' }, create: { id: 'default', ...data }, update: data });

/* ---------- Giá dịch vụ, nhóm ngành ---------- */

export const findPricingGroups = () => prisma.pricingGroup.findMany({ orderBy: [{ sortOrder: 'asc' }, { id: 'asc' }] });

export const findServicePrices = () => prisma.servicePrice.findMany({ orderBy: [{ service: 'asc' }, { pricingGroupId: 'asc' }] });

/** Chuyên mục kèm nhóm ngành tính giá, đang bật trước */
export const findPricingCategories = () =>
  prisma.category.findMany({
    orderBy: [{ active: 'desc' }, { name: 'asc' }],
    select: { id: true, name: true, active: true, pricingGroupId: true },
  });

/** Nhóm ngành có trong [ids] */
export const findPricingGroupIds = (db: Db, ids: string[]) =>
  db.pricingGroup.findMany({ where: { id: { in: ids } }, select: { id: true } });

export const findServicePricesWhere = (db: Db, where: Prisma.ServicePriceWhereInput) => db.servicePrice.findMany({ where });

export const upsertServicePrice = (db: Db, { service, pricingGroupId, price, active }: Prisma.ServicePriceUncheckedCreateInput) =>
  db.servicePrice.upsert({
    where: { service_pricingGroupId: { service, pricingGroupId } },
    create: { service, pricingGroupId, price, active },
    update: { price, active },
  });

export const findCategoryPricing = (db: Db, id: string) =>
  db.category.findUnique({
    where: { id }, select: { id: true, name: true, pricingGroupId: true },
  });

export const updateCategoryPricing = (db: Db, id: string, data: { pricingGroupId: string }) =>
  db.category.update({
    where: { id }, data,
    select: { id: true, name: true, active: true, pricingGroupId: true },
  });

/* ---------- Nhóm hạn mức đăng tin ---------- */

const groupInclude = {
  members: { orderBy: [{ subcategoryId: 'asc' }, { attributeKey: 'asc' }] },
} satisfies Prisma.QuotaGroupInclude;

/** Chuyên mục kèm metadata (để đọc danh mục con), theo tên */
export const findCategoriesWithMetadata = () =>
  prisma.category.findMany({ orderBy: { name: 'asc' }, select: { id: true, name: true, active: true, metadata: true } });

export const findQuotaGroups = () =>
  prisma.quotaGroup.findMany({ orderBy: [{ sortOrder: 'asc' }, { id: 'asc' }], include: groupInclude });

type Member = QuotaGroupInput['members'][number];

/** Danh mục con / thuộc tính trong [members] đã thuộc nhóm khác [groupId] */
export const findTakenMembers = (db: Db, groupId: string, members: Member[]) =>
  db.quotaGroupMember.findMany({
    where: { groupId: { not: groupId }, OR: members.map(({ subcategoryId, attributeKey, attributeValue }) => ({ subcategoryId, attributeKey, attributeValue })) },
    select: { subcategoryId: true, attributeKey: true, attributeValue: true, group: { select: { name: true } } },
  });

export const deleteMembers = (db: Db, groupId: string) => db.quotaGroupMember.deleteMany({ where: { groupId } });

export const createMembers = (db: Db, groupId: string, members: Member[]) =>
  db.quotaGroupMember.createMany({ data: members.map((member) => ({ groupId, ...member })) });

export const quotaGroupExists = async (db: Db, id: string) =>
  !!await db.quotaGroup.findUnique({ where: { id }, select: { id: true } });

export const createQuotaGroup = (db: Db, data: Prisma.QuotaGroupUncheckedCreateInput) => db.quotaGroup.create({ data });

export const findQuotaGroup = (db: Db, id: string) => db.quotaGroup.findUnique({ where: { id }, include: groupInclude });

export const findQuotaGroupOrThrow = (db: Db, id: string) => db.quotaGroup.findUniqueOrThrow({ where: { id }, include: groupInclude });

export const updateQuotaGroup = (db: Db, id: string, data: Prisma.QuotaGroupUncheckedUpdateInput) =>
  db.quotaGroup.update({ where: { id }, data });

export const deleteQuotaGroup = (db: Db, id: string) => db.quotaGroup.delete({ where: { id } });

/* ---------- Bảng giá cho một thao tác (price-book.service) ---------- */

/** Giá dịch vụ đang bật theo nhóm ngành */
export const findActivePrices = (db: Db) =>
  db.servicePrice.findMany({ where: { active: true }, select: { service: true, pricingGroupId: true, price: true } });

/** Nhóm ngành tính giá của mọi chuyên mục */
export const findCategoryGroups = (db: Db) => db.category.findMany({ select: { id: true, pricingGroupId: true } });
