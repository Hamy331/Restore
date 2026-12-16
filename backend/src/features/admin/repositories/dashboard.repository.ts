import { prisma } from '../../../lib/prisma.js';
import { AUTO_APPROVER } from '../../listings/index.js';
import { LOG_WITH_ACTOR, type LogWithActor } from './audit.repository.js';

type Overview = {
  pendingListings: number; pendingEdits: number; openReports: number; activeUsers: number; activeListings: number;
  pendingStores: number; pendingPartners: number;
  /** Tin / bản sửa hệ thống tự từ chối hoặc yêu cầu sửa trong 30 ngày gần nhất */
  autoRefused: number;
};

/**
 * Các con số và nhật ký mới nhất trên dashboard: hai câu chạy song song, mỗi câu một vòng tới DB
 * (trước đây 9 câu tranh nhau pool 5 kết nối, rồi thêm một câu tìm tên người xử lý)
 */
export async function countOverview(logCount: number) {
  const [[counts], logs] = await Promise.all([
    prisma.$queryRaw<[Overview]>`
      SELECT
        (SELECT count(*) FROM "Listing" WHERE status = 'PENDING')::int AS "pendingListings",
        (SELECT count(*) FROM "ListingRevision" WHERE status = 'PENDING')::int AS "pendingEdits",
        (SELECT count(*) FROM "ViolationReport" WHERE status = 'OPEN')::int AS "openReports",
        (SELECT count(*) FROM "User" WHERE role = 'USER' AND status = 'ACTIVE')::int AS "activeUsers",
        (SELECT count(*) FROM "Listing" WHERE status = 'AVAILABLE')::int AS "activeListings",
        (SELECT count(*) FROM "StoreOrder" WHERE status = 'PENDING')::int AS "pendingStores",
        (SELECT count(*) FROM "PartnerApplication" WHERE status = 'PENDING')::int AS "pendingPartners",
        (SELECT count(*) FROM "AdminAudit" WHERE "actorId" = ${AUTO_APPROVER} AND "targetType" = 'LISTING'
          AND action IN ('REJECT', 'REJECT_EDIT', 'REQUEST_CHANGES', 'REQUEST_CHANGES_EDIT')
          AND "createdAt" >= now() - interval '30 days')::int AS "autoRefused"`,
    prisma.$queryRaw<LogWithActor[]>`
      SELECT ${LOG_WITH_ACTOR}
      FROM "AdminAudit" a LEFT JOIN "User" u ON u.id = a."actorId"
      ORDER BY a."createdAt" DESC, a.id DESC LIMIT ${logCount}`,
  ]);
  return { ...counts, logs };
}

/**
 * Số việc đang chờ cho menu quản trị, một câu SQL. Khoá trùng key mục menu bên admin-web.
 * tickets: yêu cầu còn mở mà tin nhắn cuối là của người dùng (chờ admin trả lời).
 */
export async function countBadges() {
  const [counts] = await prisma.$queryRaw<[{
    listings: number; reports: number; tickets: number; partnerApplications: number; stores: number;
  }]>`
    SELECT
      ((SELECT count(*) FROM "Listing" WHERE status = 'PENDING')
        + (SELECT count(*) FROM "ListingRevision" WHERE status = 'PENDING'))::int AS "listings",
      (SELECT count(*) FROM "ViolationReport" WHERE status = 'OPEN')::int AS "reports",
      (SELECT count(*) FROM "SupportTicket" t WHERE t.status = 'OPEN' AND NOT COALESCE(
        (SELECT m."isAdmin" FROM "SupportMessage" m WHERE m."ticketId" = t.id ORDER BY m."createdAt" DESC, m.id DESC LIMIT 1),
        true))::int AS "tickets",
      (SELECT count(*) FROM "PartnerApplication" WHERE status = 'PENDING')::int AS "partnerApplications",
      (SELECT count(*) FROM "StoreOrder" WHERE status = 'PENDING')::int AS "stores"`;
  return counts;
}

/** Doanh thu đẩy tin: một dòng cho mỗi ngày mua và mỗi gói, theo lịch Việt Nam; xu quy ra VND (1 xu = 1 đ). */
export async function getInsights() {
  const [daily, packages, categories, openTickets] = await Promise.all([
    prisma.$queryRaw<{ day: string; packageId: string; amount: string; orders: number }[]>`
      SELECT to_char("createdAt" + interval '7 hours', 'YYYY-MM-DD') AS day, "packageId",
             sum(credits)::text AS amount, count(*)::int AS orders
      FROM "Promotion"
      WHERE credits > 0 AND "createdAt" >=
        date_trunc('month', (now() AT TIME ZONE 'Asia/Ho_Chi_Minh')) - interval '11 months 7 hours'
      GROUP BY day, "packageId" ORDER BY day`,
    prisma.promotionPackage.findMany({ select: { id: true, name: true, price: true, active: true }, orderBy: { price: 'asc' } }),
    prisma.category.count({ where: { active: true } }),
    prisma.supportTicket.count({ where: { status: 'OPEN' } }),
  ]);
  return { daily, packages, categories, openTickets, asOf: new Date().toISOString() };
}
