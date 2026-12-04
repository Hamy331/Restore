import { Prisma } from '@prisma/client';
import { prisma } from '../../../lib/prisma.js';
import { adminUserSelect } from '../../users/index.js';
import { sellerBadgeSelect } from '../../partners/index.js';
import { MEMBER_TYPES, type MemberType } from '../admin.type.js';

/** Điều kiện lọc theo phân loại; gói hết hạn tính là Cá nhân */
function typeWhere(type: MemberType | undefined, now: Date): Prisma.UserWhereInput {
  if (type === 'ADMIN') return { role: 'ADMIN' };
  if (type === 'BASIC' || type === 'GROWING' || type === 'PRO') return { role: 'USER', storeSubscription: { is: { endsAt: { gt: now }, package: { tier: type } } } };
  if (type === 'PERSONAL') {
    return { role: 'USER', NOT: { storeSubscription: { is: { endsAt: { gt: now }, package: { tier: { in: ['BASIC', 'GROWING', 'PRO'] } } } } } };
  }
  return { role: 'USER' };
}

/**
 * Thành viên, tìm theo họ tên hoặc email; mới đăng ký trước.
 * Không có type: chỉ role USER (như cũ). details: thêm sđt, số tin, gói đang dùng, nhãn Professional / Đối tác.
 */
export function findMemberPage(
  q: { name: string; email: string } | undefined,
  status: 'UNVERIFIED' | 'ACTIVE' | 'SUSPENDED' | 'BANNED' | undefined,
  skip: number,
  take: number,
  details: boolean,
  type?: MemberType,
  now = new Date(),
) {
  const where: Prisma.UserWhereInput = {
    ...typeWhere(type, now),
    ...(status ? { status } : {}),
    ...(q ? { OR: [{ fullName: { contains: q.name, mode: 'insensitive' } }, { email: { contains: q.email, mode: 'insensitive' } }, ...(details ? [{ username: { contains:q.name, mode:'insensitive' as const } }, { phone: { contains:q.name } }] : [])] } : {}),
  };
  const extra = details ? {
    phone: true, _count: { select: { listings: true } },
    storeSubscription: { select: { endsAt: true, package: { select: { tier: true } } } },
    ...sellerBadgeSelect,
  } : {};
  // Promise.all thay $transaction: chạy song song trên pool thay vì lần lượt trong một giao dịch
  return Promise.all([
    prisma.user.findMany({ where, select: { ...adminUserSelect, ...extra }, take, skip, orderBy: [{ createdAt: 'desc' }, { id: 'desc' }] }),
    prisma.user.count({ where }),
  ]);
}

/** Số tài khoản mỗi phân loại (cùng ô tìm kiếm và trạng thái như findMemberPage), gộp một câu thay vì mỗi loại một câu đếm */
export async function countMemberTypes(q: { name: string; email: string } | undefined,
  status: 'UNVERIFIED' | 'ACTIVE' | 'SUSPENDED' | 'BANNED' | undefined, now = new Date()) {
  // contains của Prisma không thoát ký tự % và _, ở đây giữ như vậy để số đếm khớp danh sách
  const name = q && `%${q.name}%`;
  const rows = await prisma.$queryRaw<{ type: MemberType; count: number }[]>`
    SELECT CASE WHEN u.role = 'ADMIN' THEN 'ADMIN' ELSE coalesce(p.tier::text, 'PERSONAL') END AS type, count(*)::int AS count
    FROM "User" u
    LEFT JOIN "StoreSubscription" s ON s."userId" = u.id AND s."endsAt" > ${now}
    LEFT JOIN "StorePackage" p ON p.id = s."packageId"
    WHERE ${status ? Prisma.sql`u.status::text = ${status}` : Prisma.sql`TRUE`}
      AND ${q ? Prisma.sql`(u."fullName" ILIKE ${name} OR u.email ILIKE ${`%${q.email}%`} OR u.username ILIKE ${name} OR u.phone LIKE ${name})` : Prisma.sql`TRUE`}
    GROUP BY 1`;
  const counts = new Map(rows.map((row) => [row.type, row.count]));
  return Object.fromEntries(MEMBER_TYPES.map((type) => [type, counts.get(type) ?? 0])) as Record<MemberType, number>;
}
