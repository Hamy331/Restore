import { Prisma } from '@prisma/client';
import { audit } from '../../../common/audit/admin-audit.js';
import { AppError } from '../../../common/errors/app-error.js';
import { prisma } from '../../../lib/prisma.js';
import { subcategoriesOf } from '../../catalog/category-tree.js';
import type {
  PricingCategoryInput, ProfessionalConfigInput, QuotaGroupInput, ServicePricesInput,
} from '../pricing-admin.validator.js';
import { withQuotaTransaction } from './quota.service.js';

/*
 * Quản trị giá bán theo chính sách người bán: cấu hình người bán Professional, giá dịch vụ theo nhóm ngành,
 * nhóm ngành + thời hạn hiển thị của chuyên mục, nhóm hạn mức đăng tin. Mọi thay đổi ghi AdminAudit
 * và chỉ áp dụng cho giao dịch mới (đơn đã mua giữ giá lúc mua).
 */

/* ---------- người bán Professional ---------- */

export async function getProfessionalConfig() {
  const config = await prisma.professionalConfig.findUnique({ where: { id: 'default' } });
  if (!config) throw new AppError(404, 'PROFESSIONAL_CONFIG_NOT_FOUND', 'Chưa có cấu hình người bán Professional.');
  return config;
}

export function updateProfessionalConfig(actorId: string, data: ProfessionalConfigInput) {
  return withQuotaTransaction(async (tx) => {
    const old = await tx.professionalConfig.findUnique({ where: { id: 'default' } });
    const item = await tx.professionalConfig.upsert({ where: { id: 'default' }, create: { id: 'default', ...data }, update: data });
    await audit(tx, actorId, 'UPDATE', 'PROFESSIONAL_CONFIG', 'default', 'Người bán Professional', old, item);
    return item;
  });
}

/* ---------- Giá dịch vụ, nhóm ngành, thời hạn hiển thị ---------- */

/**
 * Bảng giá: { groups [{ id, name, sortOrder }], prices [{ service, pricingGroupId, price, active, updatedAt }],
 *   categories [{ id, name, active, pricingGroupId, displayDays, maxDisplayDays }] }
 */
export async function getPricing() {
  const [groups, prices, categories] = await Promise.all([
    prisma.pricingGroup.findMany({ orderBy: [{ sortOrder: 'asc' }, { id: 'asc' }] }),
    prisma.servicePrice.findMany({ orderBy: [{ service: 'asc' }, { pricingGroupId: 'asc' }] }),
    prisma.category.findMany({
      orderBy: [{ active: 'desc' }, { name: 'asc' }],
      select: { id: true, name: true, active: true, pricingGroupId: true, displayDays: true, maxDisplayDays: true },
    }),
  ]);
  return { groups, prices, categories };
}

async function assertGroups(tx: Prisma.TransactionClient, ids: string[]) {
  const found = await tx.pricingGroup.findMany({ where: { id: { in: [...new Set(ids)] } }, select: { id: true } });
  const missing = [...new Set(ids)].filter((id) => !found.some((item) => item.id === id));
  if (missing.length) throw new AppError(400, 'PRICING_GROUP_NOT_FOUND', `Không có nhóm ngành: ${missing.join(', ')}.`);
}

/** Sửa nhiều giá dịch vụ một lần (tạo dòng còn thiếu); ghi một AdminAudit với giá cũ và mới */
export function updateServicePrices(actorId: string, { prices }: ServicePricesInput) {
  return withQuotaTransaction(async (tx) => {
    await assertGroups(tx, prices.map((item) => item.pricingGroupId));
    const where = { OR: prices.map(({ service, pricingGroupId }) => ({ service, pricingGroupId })) };
    const before = await tx.servicePrice.findMany({ where });
    for (const { service, pricingGroupId, price, active } of prices) {
      await tx.servicePrice.upsert({
        where: { service_pricingGroupId: { service, pricingGroupId } },
        create: { service, pricingGroupId, price, active },
        update: { price, active },
      });
    }
    const after = await tx.servicePrice.findMany({ where });
    await audit(tx, actorId, 'UPDATE', 'SERVICE_PRICE', 'bulk', `${prices.length} giá dịch vụ`, before, after);
    return after;
  });
}

/** Đổi nhóm ngành và thời hạn hiển thị của chuyên mục. Lỗi 404 CATEGORY_NOT_FOUND, 400 PRICING_GROUP_NOT_FOUND */
export function updatePricingCategory(actorId: string, id: string, data: PricingCategoryInput) {
  return withQuotaTransaction(async (tx) => {
    const old = await tx.category.findUnique({
      where: { id }, select: { id: true, name: true, pricingGroupId: true, displayDays: true, maxDisplayDays: true },
    });
    if (!old) throw new AppError(404, 'CATEGORY_NOT_FOUND', 'Không tìm thấy danh mục.');
    await assertGroups(tx, [data.pricingGroupId]);
    const item = await tx.category.update({
      where: { id }, data,
      select: { id: true, name: true, active: true, pricingGroupId: true, displayDays: true, maxDisplayDays: true },
    });
    await audit(tx, actorId, 'UPDATE', 'CATEGORY_PRICING', id, old.name, old, item);
    return item;
  });
}

/* ---------- Nhóm hạn mức đăng tin ---------- */

const groupInclude = {
  members: { orderBy: [{ subcategoryId: 'asc' }, { attributeKey: 'asc' }] },
} satisfies Prisma.QuotaGroupInclude;

/** Danh mục con của mọi chuyên mục: [{ id, name, categoryId, categoryName, active }] */
async function subcategoryCatalog() {
  const categories = await prisma.category.findMany({ orderBy: { name: 'asc' }, select: { id: true, name: true, active: true, metadata: true } });
  return categories.flatMap((category) => subcategoriesOf(category.metadata).map((sub) => {
    const name = sub.name as { vi?: string } | string | undefined;
    return {
      id: sub.id, name: typeof name === 'string' ? name : name?.vi ?? sub.id,
      categoryId: category.id, categoryName: category.name, active: category.active,
    };
  }));
}

/**
 * Nhóm hạn mức kèm danh mục con và danh sách danh mục con để chọn:
 * { groups [{ id, name, baseLimit, cycleMonths, sortOrder, members [{ subcategoryId, attributeKey, attributeValue }] }],
 *   subcategories [{ id, name, categoryId, categoryName, active }], unassigned [subcategoryId] }
 */
export async function getQuotaGroups() {
  const [groups, subcategories] = await Promise.all([
    prisma.quotaGroup.findMany({ orderBy: [{ sortOrder: 'asc' }, { id: 'asc' }], include: groupInclude }),
    subcategoryCatalog(),
  ]);
  const covered = new Set(groups.flatMap((group) => group.members.filter((m) => !m.attributeKey).map((m) => m.subcategoryId)));
  return { groups, subcategories, unassigned: subcategories.filter((sub) => sub.active && !covered.has(sub.id)).map((sub) => sub.id) };
}

async function assertSubcategories(members: QuotaGroupInput['members']) {
  const known = new Set((await subcategoryCatalog()).map((sub) => sub.id));
  const missing = [...new Set(members.map((m) => m.subcategoryId))].filter((id) => !known.has(id));
  if (missing.length) throw new AppError(400, 'SUBCATEGORY_NOT_FOUND', `Không có danh mục con: ${missing.join(', ')}.`);
}

/** Danh mục con đã thuộc nhóm khác thì 409 QUOTA_MEMBER_TAKEN (mỗi danh mục con / thuộc tính chỉ thuộc một nhóm) */
async function replaceMembers(tx: Prisma.TransactionClient, groupId: string, members: QuotaGroupInput['members']) {
  const taken = members.length ? await tx.quotaGroupMember.findMany({
    where: { groupId: { not: groupId }, OR: members.map(({ subcategoryId, attributeKey, attributeValue }) => ({ subcategoryId, attributeKey, attributeValue })) },
    select: { subcategoryId: true, attributeKey: true, attributeValue: true, group: { select: { name: true } } },
  }) : [];
  if (taken.length) {
    const first = taken[0];
    const label = first.attributeKey ? `${first.subcategoryId} (${first.attributeKey} = ${first.attributeValue})` : first.subcategoryId;
    throw new AppError(409, 'QUOTA_MEMBER_TAKEN', `Danh mục con ${label} đã thuộc nhóm "${first.group.name}".`, 'members',
      { taken: taken.map(({ subcategoryId, attributeKey, attributeValue }) => ({ subcategoryId, attributeKey, attributeValue })) });
  }
  await tx.quotaGroupMember.deleteMany({ where: { groupId } });
  if (members.length) await tx.quotaGroupMember.createMany({ data: members.map((member) => ({ groupId, ...member })) });
}

/** Tạo nhóm hạn mức. Lỗi 409 QUOTA_GROUP_EXISTS | QUOTA_MEMBER_TAKEN, 400 SUBCATEGORY_NOT_FOUND */
export async function createQuotaGroup(actorId: string, { id, members, ...data }: QuotaGroupInput & { id: string }) {
  await assertSubcategories(members);
  return withQuotaTransaction(async (tx) => {
    if (await tx.quotaGroup.findUnique({ where: { id }, select: { id: true } })) {
      throw new AppError(409, 'QUOTA_GROUP_EXISTS', 'Mã nhóm đã tồn tại.', 'id');
    }
    await tx.quotaGroup.create({ data: { id, ...data } });
    await replaceMembers(tx, id, members);
    const item = await tx.quotaGroup.findUniqueOrThrow({ where: { id }, include: groupInclude });
    await audit(tx, actorId, 'CREATE', 'QUOTA_GROUP', id, data.name, null, item);
    return item;
  });
}

/** Sửa nhóm hạn mức và thay toàn bộ danh mục con. Lỗi 404 QUOTA_GROUP_NOT_FOUND, 409 QUOTA_MEMBER_TAKEN */
export async function updateQuotaGroup(actorId: string, id: string, { members, ...data }: QuotaGroupInput) {
  await assertSubcategories(members);
  return withQuotaTransaction(async (tx) => {
    const old = await tx.quotaGroup.findUnique({ where: { id }, include: groupInclude });
    if (!old) throw new AppError(404, 'QUOTA_GROUP_NOT_FOUND', 'Không tìm thấy nhóm hạn mức.');
    await tx.quotaGroup.update({ where: { id }, data });
    await replaceMembers(tx, id, members);
    const item = await tx.quotaGroup.findUniqueOrThrow({ where: { id }, include: groupInclude });
    await audit(tx, actorId, 'UPDATE', 'QUOTA_GROUP', id, data.name, old, item);
    return item;
  });
}

/** Xoá nhóm hạn mức: danh mục con của nhóm không còn giới hạn cho tới khi được gán nhóm khác */
export function deleteQuotaGroup(actorId: string, id: string) {
  return withQuotaTransaction(async (tx) => {
    const old = await tx.quotaGroup.findUnique({ where: { id }, include: groupInclude });
    if (!old) throw new AppError(404, 'QUOTA_GROUP_NOT_FOUND', 'Không tìm thấy nhóm hạn mức.');
    await tx.quotaGroup.delete({ where: { id } });
    await audit(tx, actorId, 'DELETE', 'QUOTA_GROUP', id, old.name, old, null);
    return { id };
  });
}
