import { Prisma } from '@prisma/client';
import { prisma } from '../../../../lib/prisma.js';
import { AUTO_APPROVER } from '../../../listings/services/moderation.service.js';

/*
 * Số liệu trang AI của admin: lượt gọi trong AiCall, kết quả AI trên Listing / ListingRevision,
 * quyết định kiểm duyệt trong AdminAudit.
 */

/** Admin quyết định ngược AI: AI nói OK mà admin từ chối / gỡ, hoặc AI nghi hàng cấm mà admin vẫn duyệt */
export const OVERRIDE_ACTIONS = { OK: ['REJECT', 'REJECT_EDIT', 'REMOVE'], SUSPECT: ['APPROVE', 'APPROVE_EDIT'] } as const;
const CHECKED_ACTIONS = [...OVERRIDE_ACTIONS.OK, ...OVERRIDE_ACTIONS.SUSPECT];

/** Điều kiện SQL của isOverride trên AdminAudit a (người duyệt là admin, không phải hệ thống tự duyệt) */
function overrideSql() {
  return Prisma.sql`a."targetType" = 'LISTING' AND a."actorId" <> ${AUTO_APPROVER} AND (
    (a.action IN (${Prisma.join(OVERRIDE_ACTIONS.OK)}) AND a.before->>'aiVerdict' = 'OK')
    OR (a.action IN (${Prisma.join(OVERRIDE_ACTIONS.SUSPECT)}) AND a.before->>'aiVerdict' = 'SUSPECT'))`;
}

type FeatureRow = { feature: string; calls: number; tokens: number; costUsd: number; errors: number; latencyMs: number };
type SeriesRow = { at: string; feature: string; calls: number; costUsd: number };
type UserRow = { id: string; fullName: string; email: string; calls: number; tokens: number; costUsd: number; limited: number };
type ComposeRow = { suggestions: number; match: number; applied: number; mismatch: number; prohibited: number; avgFilled: number };
type DecisionRow = { autoApproved: number; autoRefused: number; checked: number; overrides: number };
type AssistedRow = { assisted: boolean; approved: number; decided: number };

type OverrideRow = {
  id: string; action: string; reason: string; createdAt: Date; aiVerdict: 'OK' | 'SUSPECT'; aiReason: string | null;
  listingId: string; title: string | null; image: string | null; status: string | null;
  actor: { id: string; fullName: string; email: string } | null;
};

/** Lượt gọi, token, chi phí, lỗi và độ trễ theo tính năng từ [since] */
export const featureUsage = (since: Date) =>
  prisma.$queryRaw<FeatureRow[]>`
      SELECT feature, count(*)::int AS calls,
        coalesce(sum("inputTokens" + "outputTokens" + "thoughtTokens"), 0)::float8 AS tokens,
        coalesce(sum("costUsd"), 0)::float8 AS "costUsd",
        (count(*) FILTER (WHERE status <> 'OK'))::int AS errors,
        coalesce(round(avg("latencyMs") FILTER (WHERE operation <> 'none')), 0)::int AS "latencyMs"
      FROM "AiCall" WHERE "createdAt" >= ${since} GROUP BY feature ORDER BY calls DESC`;

/** Số lượt gọi lỗi theo trạng thái từ [since] */
export const errorsByStatus = (since: Date) =>
  prisma.$queryRaw<{ status: string; count: number }[]>`
      SELECT status, count(*)::int AS count FROM "AiCall"
      WHERE "createdAt" >= ${since} AND status <> 'OK' GROUP BY status ORDER BY count DESC`;

/** Lượt gọi và chi phí theo mốc thời gian ([format] của to_char, giờ Việt Nam) và tính năng */
export const usageSeries = (since: Date, format: string) =>
  prisma.$queryRaw<SeriesRow[]>`
      SELECT to_char("createdAt" + interval '7 hours', ${format}) AS at, feature,
        count(*)::int AS calls, coalesce(sum("costUsd"), 0)::float8 AS "costUsd"
      FROM "AiCall" WHERE "createdAt" >= ${since} GROUP BY at, feature ORDER BY at`;

/** Số liệu AI soạn tin từ [since] */
export const composeStats = (since: Date) =>
  prisma.$queryRaw<[ComposeRow]>`
      SELECT (count(*) FILTER (WHERE status = 'OK'))::int AS suggestions,
        (count(*) FILTER (WHERE outcome = 'MATCH'))::int AS match,
        (count(*) FILTER (WHERE applied))::int AS applied,
        (count(*) FILTER (WHERE outcome = 'MISMATCH'))::int AS mismatch,
        (count(*) FILTER (WHERE outcome = 'PROHIBITED'))::int AS prohibited,
        coalesce(avg("filledFields") FILTER (WHERE outcome = 'MATCH'), 0)::float8 AS "avgFilled"
      FROM "AiCall" WHERE feature = 'compose' AND "createdAt" >= ${since}`;

/** 10 người dùng tốn chi phí AI nhất từ [since] */
export const topUsers = (since: Date) =>
  prisma.$queryRaw<UserRow[]>`
      SELECT c."userId" AS id, u."fullName", u.email, count(*)::int AS calls,
        coalesce(sum(c."inputTokens" + c."outputTokens" + c."thoughtTokens"), 0)::float8 AS tokens,
        coalesce(sum(c."costUsd"), 0)::float8 AS "costUsd",
        (count(*) FILTER (WHERE c.status = 'USER_RATE_LIMIT'))::int AS limited
      FROM "AiCall" c JOIN "User" u ON u.id = c."userId"
      WHERE c."createdAt" >= ${since}
      GROUP BY c."userId", u."fullName", u.email
      ORDER BY "costUsd" DESC, calls DESC LIMIT 10`;

/** Kết luận mới nhất của AI trên tin / bản sửa được xem từ [since] */
export const reviewVerdicts = (since: Date) =>
  prisma.$queryRaw<{ verdict: string; count: number }[]>`
      SELECT verdict, count(*)::int AS count FROM (
        SELECT "aiReview"->>'verdict' AS verdict FROM "Listing"
        WHERE "aiReview" IS NOT NULL AND ("aiReview"->>'checkedAt')::timestamptz >= ${since}
        UNION ALL
        SELECT "aiReview"->>'verdict' FROM "ListingRevision"
        WHERE "aiReview" IS NOT NULL AND ("aiReview"->>'checkedAt')::timestamptz >= ${since}
      ) r GROUP BY verdict`;

/** Tự duyệt, tự từ chối / yêu cầu sửa, số quyết định admin đối chiếu với AI và số lần đảo kết quả AI từ [since] */
export const reviewDecisions = (since: Date) =>
  prisma.$queryRaw<[DecisionRow]>`
      SELECT (count(*) FILTER (WHERE a."actorId" = ${AUTO_APPROVER} AND a.action IN ('APPROVE', 'APPROVE_EDIT')))::int AS "autoApproved",
        (count(*) FILTER (WHERE a."actorId" = ${AUTO_APPROVER}
          AND a.action IN ('REJECT', 'REJECT_EDIT', 'REQUEST_CHANGES', 'REQUEST_CHANGES_EDIT')))::int AS "autoRefused",
        (count(*) FILTER (WHERE a."actorId" <> ${AUTO_APPROVER} AND a.action IN (${Prisma.join(CHECKED_ACTIONS)})
          AND a.before->>'aiVerdict' IN ('OK', 'SUSPECT')))::int AS checked,
        (count(*) FILTER (WHERE ${overrideSql()}))::int AS overrides
      FROM "AdminAudit" a WHERE a."targetType" = 'LISTING' AND a."createdAt" >= ${since}`;

/** Tỉ lệ duyệt của tin có / không dùng AI soạn từ [since] */
export const approvalByAssist = (since: Date) =>
  prisma.$queryRaw<AssistedRow[]>`
      SELECT l."aiAssisted" AS assisted, (count(*) FILTER (WHERE a.action = 'APPROVE'))::int AS approved, count(*)::int AS decided
      FROM "AdminAudit" a JOIN "Listing" l ON l.id = a."targetId"
      WHERE a."targetType" = 'LISTING' AND a."createdAt" >= ${since} AND a.action IN ('APPROVE', 'REJECT', 'REQUEST_CHANGES')
      GROUP BY l."aiAssisted"`;

/** Số tin dùng AI soạn trên tổng số tin tạo từ [since] */
export const assistedListings = (since: Date) =>
  prisma.$queryRaw<[{ assisted: number; total: number }]>`
      SELECT (count(*) FILTER (WHERE "aiAssisted"))::int AS assisted, count(*)::int AS total
      FROM "Listing" WHERE "createdAt" >= ${since} AND status <> 'DRAFT'`;

/** Model đã gọi từ [since] */
export const modelsSince = (since: Date) =>
  prisma.$queryRaw<{ model: string }[]>`
      SELECT DISTINCT model FROM "AiCall" WHERE "createdAt" >= ${since} AND model <> '' ORDER BY model`;

const overridesSince = (since: Date) => Prisma.sql`WHERE a."createdAt" >= ${since} AND ${overrideSql()}`;

/** Lần admin quyết định ngược AI từ [since], mới nhất trước */
export const findOverrides = (since: Date, take: number, skip: number) => {
  const where = overridesSince(since);
  return prisma.$queryRaw<OverrideRow[]>`
      SELECT a.id, a.action, a.reason, a."createdAt", a.before->>'aiVerdict' AS "aiVerdict", a.before->>'aiReason' AS "aiReason",
        a."targetId" AS "listingId", coalesce(l.title, a.before->>'title') AS title, l.images[1] AS image, l.status::text AS status,
        CASE WHEN u.id IS NULL THEN NULL ELSE json_build_object('id', u.id, 'fullName', u."fullName", 'email', u.email) END AS actor
      FROM "AdminAudit" a LEFT JOIN "Listing" l ON l.id = a."targetId" LEFT JOIN "User" u ON u.id = a."actorId"
      ${where} ORDER BY a."createdAt" DESC, a.id DESC LIMIT ${take} OFFSET ${skip}`;
};

export const countOverrides = (since: Date) =>
  prisma.$queryRaw<[{ total: number }]>`SELECT count(*)::int AS total FROM "AdminAudit" a ${overridesSince(since)}`;
