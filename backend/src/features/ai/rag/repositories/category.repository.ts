import { prisma } from '../../../../lib/prisma.js';
import { z } from 'zod';
import { redactValue } from '../../../../common/security/redaction.js';

const attribute = z.object({ key: z.string().max(60), label: z.object({ vi: z.string().max(100) }).optional() });
const label = z.union([z.string().max(100), z.object({ vi: z.string().max(100) })]).optional();
const metadata = z.object({
  attributes: z.array(attribute).max(40).optional(),
  subcategories: z.array(z.object({ id: z.string().max(100), name: label, attributes: z.array(attribute).max(40).optional() })).max(60).optional(),
});

/**
 * Danh mục cho bước hiểu nhu cầu: kèm danh mục con (id, tên) để AI chọn đúng loại hàng (iPhone → Điện thoại,
 * AirPods → Tivi, âm thanh). attributes gộp thuộc tính của cha và mọi danh mục con (thuộc tính như storage, ram nằm ở con).
 */
export async function activeCategories() {
  const rows = await prisma.category.findMany({ where: { active: true }, select: { id: true, name: true, metadata: true }, orderBy: { id: 'asc' } });
  return redactValue(rows.map(row => {
    const data = metadata.safeParse(row.metadata).data;
    const subcategories = (data?.subcategories ?? []).map(sub => ({ id: sub.id, name: typeof sub.name === 'string' ? sub.name : sub.name?.vi ?? sub.id }));
    const attributes = [...(data?.attributes ?? []), ...(data?.subcategories ?? []).flatMap(sub => sub.attributes ?? [])];
    const unique = [...new Map(attributes.map(item => [item.key, item])).values()];
    return { id: row.id, name: row.name, attributes: unique, ...(subcategories.length ? { subcategories } : {}) };
  }));
}

/** Metadata (thuộc tính, danh mục con) của các danh mục [ids], để đổi thuộc tính tin sang nhãn */
export async function categoryMetadata(ids: (string | null | undefined)[]) {
  const wanted = [...new Set(ids.filter((id): id is string => !!id))];
  if (!wanted.length) return new Map<string, unknown>();
  const rows = await prisma.category.findMany({ where: { id: { in: wanted } }, select: { id: true, metadata: true } });
  return new Map<string, unknown>(rows.map(row => [row.id, row.metadata]));
}
