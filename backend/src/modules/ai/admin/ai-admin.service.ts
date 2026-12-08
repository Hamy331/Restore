import { Prisma } from '@prisma/client';
import { audit } from '../../../common/audit/admin-audit.js';
import { ADMIN_PAGE_SIZE } from '../../../common/validation/admin-input.js';
import { prisma } from '../../../lib/prisma.js';
import { AUTO_APPROVER } from '../../listings/services/moderation.service.js';
import { AI_DEFAULTS, aiProviderConfigured, clearAiSettingsCache, pricesSchema, type AiSettings } from '../usage/ai-config.service.js';
import { AI_RANGES, type AiConfigInput, type AiOverridesQuery, type AiRange } from './ai-admin.validator.js';

/*
 * Trang AI của admin: chi phí và hiệu quả AI (lượt gọi trong AiCall, quyết định kiểm duyệt trong AdminAudit),
 * danh sách tin admin đảo kết quả AI, cấu hình công tắc / tỉ giá / bảng giá.
 */

const DAY_MS = 86_400_000;

/** Mốc bắt đầu của khoảng [range] tính lùi từ [now] */
export const rangeStart = (range: AiRange, now = new Date()) => new Date(now.getTime() - AI_RANGES[range] * DAY_MS);

/** USD ra VND làm tròn đồng */
export const toVnd = (usd: number, usdToVnd: number) => Math.round(usd * usdToVnd);

/** Tỉ lệ phần trăm một chữ số thập phân; chưa có mẫu thì null */
export const percent = (part: number, whole: number) => (whole > 0 ? Math.round((part / whole) * 1000) / 10 : null);

/** Admin quyết định ngược AI: AI nói OK mà admin từ chối / gỡ, hoặc AI nghi hàng cấm mà admin vẫn duyệt */
export const OVERRIDE_ACTIONS = { OK: ['REJECT', 'REJECT_EDIT', 'REMOVE'], SUSPECT: ['APPROVE', 'APPROVE_EDIT'] } as const;
const CHECKED_ACTIONS = [...OVERRIDE_ACTIONS.OK, ...OVERRIDE_ACTIONS.SUSPECT];

export function isOverride(action: string, aiVerdict: unknown) {
  if (aiVerdict !== 'OK' && aiVerdict !== 'SUSPECT') return false;
  return (OVERRIDE_ACTIONS[aiVerdict] as readonly string[]).includes(action);
}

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
type DecisionRow = { autoApproved: number; checked: number; overrides: number };
type AssistedRow = { assisted: boolean; approved: number; decided: number };

/**
 * Tổng quan AI trong [range] (1d theo giờ, 7d / 30d theo ngày, giờ Việt Nam). Chi phí đổi ra VND theo tỉ giá hiện tại;
 * chi phí USD của mỗi lượt gọi tính theo bảng giá lúc gọi (model chưa có giá tính 0, liệt kê ở unpricedModels).
 * review.verdicts: kết luận mới nhất của AI trên tin / bản sửa được AI xem trong khoảng (tin xem lại tính kết quả cuối).
 */
export async function getSummary(range: AiRange, now = new Date()) {
  const since = rangeStart(range, now);
  const bucket = range === '1d' ? 'hour' : 'day';
  const format = bucket === 'hour' ? 'YYYY-MM-DD"T"HH24' : 'YYYY-MM-DD';
  const [settings, features, errors, series, [compose], users, verdicts, [decisions], assisted, [listings], models] = await Promise.all([
    readConfig(),
    prisma.$queryRaw<FeatureRow[]>`
      SELECT feature, count(*)::int AS calls,
        coalesce(sum("inputTokens" + "outputTokens" + "thoughtTokens"), 0)::float8 AS tokens,
        coalesce(sum("costUsd"), 0)::float8 AS "costUsd",
        (count(*) FILTER (WHERE status <> 'OK'))::int AS errors,
        coalesce(round(avg("latencyMs") FILTER (WHERE operation <> 'none')), 0)::int AS "latencyMs"
      FROM "AiCall" WHERE "createdAt" >= ${since} GROUP BY feature ORDER BY calls DESC`,
    prisma.$queryRaw<{ status: string; count: number }[]>`
      SELECT status, count(*)::int AS count FROM "AiCall"
      WHERE "createdAt" >= ${since} AND status <> 'OK' GROUP BY status ORDER BY count DESC`,
    prisma.$queryRaw<SeriesRow[]>`
      SELECT to_char("createdAt" + interval '7 hours', ${format}) AS at, feature,
        count(*)::int AS calls, coalesce(sum("costUsd"), 0)::float8 AS "costUsd"
      FROM "AiCall" WHERE "createdAt" >= ${since} GROUP BY at, feature ORDER BY at`,
    prisma.$queryRaw<[ComposeRow]>`
      SELECT (count(*) FILTER (WHERE status = 'OK'))::int AS suggestions,
        (count(*) FILTER (WHERE outcome = 'MATCH'))::int AS match,
        (count(*) FILTER (WHERE applied))::int AS applied,
        (count(*) FILTER (WHERE outcome = 'MISMATCH'))::int AS mismatch,
        (count(*) FILTER (WHERE outcome = 'PROHIBITED'))::int AS prohibited,
        coalesce(avg("filledFields") FILTER (WHERE outcome = 'MATCH'), 0)::float8 AS "avgFilled"
      FROM "AiCall" WHERE feature = 'compose' AND "createdAt" >= ${since}`,
    prisma.$queryRaw<UserRow[]>`
      SELECT c."userId" AS id, u."fullName", u.email, count(*)::int AS calls,
        coalesce(sum(c."inputTokens" + c."outputTokens" + c."thoughtTokens"), 0)::float8 AS tokens,
        coalesce(sum(c."costUsd"), 0)::float8 AS "costUsd",
        (count(*) FILTER (WHERE c.status = 'USER_RATE_LIMIT'))::int AS limited
      FROM "AiCall" c JOIN "User" u ON u.id = c."userId"
      WHERE c."createdAt" >= ${since}
      GROUP BY c."userId", u."fullName", u.email
      ORDER BY "costUsd" DESC, calls DESC LIMIT 10`,
    prisma.$queryRaw<{ verdict: string; count: number }[]>`
      SELECT verdict, count(*)::int AS count FROM (
        SELECT "aiReview"->>'verdict' AS verdict FROM "Listing"
        WHERE "aiReview" IS NOT NULL AND ("aiReview"->>'checkedAt')::timestamptz >= ${since}
        UNION ALL
        SELECT "aiReview"->>'verdict' FROM "ListingRevision"
        WHERE "aiReview" IS NOT NULL AND ("aiReview"->>'checkedAt')::timestamptz >= ${since}
      ) r GROUP BY verdict`,
    prisma.$queryRaw<[DecisionRow]>`
      SELECT (count(*) FILTER (WHERE a."actorId" = ${AUTO_APPROVER} AND a.action IN ('APPROVE', 'APPROVE_EDIT')))::int AS "autoApproved",
        (count(*) FILTER (WHERE a."actorId" <> ${AUTO_APPROVER} AND a.action IN (${Prisma.join(CHECKED_ACTIONS)})
          AND a.before->>'aiVerdict' IN ('OK', 'SUSPECT')))::int AS checked,
        (count(*) FILTER (WHERE ${overrideSql()}))::int AS overrides
      FROM "AdminAudit" a WHERE a."targetType" = 'LISTING' AND a."createdAt" >= ${since}`,
    prisma.$queryRaw<AssistedRow[]>`
      SELECT l."aiAssisted" AS assisted, (count(*) FILTER (WHERE a.action = 'APPROVE'))::int AS approved, count(*)::int AS decided
      FROM "AdminAudit" a JOIN "Listing" l ON l.id = a."targetId"
      WHERE a."targetType" = 'LISTING' AND a."createdAt" >= ${since} AND a.action IN ('APPROVE', 'REJECT', 'REQUEST_CHANGES')
      GROUP BY l."aiAssisted"`,
    prisma.$queryRaw<[{ assisted: number; total: number }]>`
      SELECT (count(*) FILTER (WHERE "aiAssisted"))::int AS assisted, count(*)::int AS total
      FROM "Listing" WHERE "createdAt" >= ${since} AND status <> 'DRAFT'`,
    prisma.$queryRaw<{ model: string }[]>`
      SELECT DISTINCT model FROM "AiCall" WHERE "createdAt" >= ${since} AND model <> '' ORDER BY model`,
  ]);
  const vnd = (usd: number) => toVnd(usd, settings.usdToVnd);
  const calls = features.reduce((sum, row) => sum + row.calls, 0);
  const failed = features.reduce((sum, row) => sum + row.errors, 0);
  const verdict = (name: string) => verdicts.find((row) => row.verdict === name)?.count ?? 0;
  const group = (flag: boolean) => {
    const row = assisted.find((item) => item.assisted === flag) ?? { approved: 0, decided: 0 };
    return { approved: row.approved, decided: row.decided, approvalRate: percent(row.approved, row.decided) };
  };
  return {
    range, since: since.toISOString(), bucket, usdToVnd: settings.usdToVnd,
    totals: {
      calls, tokens: features.reduce((sum, row) => sum + row.tokens, 0),
      costVnd: vnd(features.reduce((sum, row) => sum + row.costUsd, 0)),
      errors: failed, errorRate: percent(failed, calls), errorsByStatus: errors,
    },
    series: series.map(({ costUsd, ...row }) => ({ ...row, costVnd: vnd(costUsd) })),
    features: features.map(({ costUsd, ...row }) => ({ ...row, costVnd: vnd(costUsd) })),
    compose: {
      suggestions: compose.suggestions, matched: compose.match, applied: compose.applied, appliedRate: percent(compose.applied, compose.match),
      mismatch: compose.mismatch, mismatchRate: percent(compose.mismatch, compose.suggestions),
      prohibited: compose.prohibited, prohibitedRate: percent(compose.prohibited, compose.suggestions),
      avgFilledFields: Math.round(compose.avgFilled * 10) / 10,
    },
    review: {
      verdicts: { OK: verdict('OK'), SUSPECT: verdict('SUSPECT'), MISMATCH: verdict('MISMATCH'), UNKNOWN: verdict('UNKNOWN') },
      autoApproved: decisions.autoApproved, checked: decisions.checked, overrides: decisions.overrides,
      overrideRate: percent(decisions.overrides, decisions.checked),
    },
    assisted: { listings: listings.assisted, totalListings: listings.total, withAi: group(true), withoutAi: group(false) },
    topUsers: users.map(({ costUsd, ...row }) => ({ ...row, costVnd: vnd(costUsd) })),
    unpricedModels: models.map((row) => row.model).filter((model) => !settings.prices[model]),
  };
}

type OverrideRow = {
  id: string; action: string; reason: string; createdAt: Date; aiVerdict: 'OK' | 'SUSPECT'; aiReason: string | null;
  listingId: string; title: string | null; image: string | null; status: string | null;
  actor: { id: string; fullName: string; email: string } | null;
};

/**
 * Lần admin quyết định ngược AI trong [range], mới nhất trước, 25 dòng mỗi trang: { items, total, page }.
 * Mỗi dòng: { id, action, reason (lý do của admin), createdAt, aiVerdict, aiReason, listingId,
 *   title, image, status (null khi tin đã bị xoá), actor }
 */
export async function listOverrides({ range, page }: AiOverridesQuery, now = new Date()) {
  const since = rangeStart(range, now);
  const where = Prisma.sql`WHERE a."createdAt" >= ${since} AND ${overrideSql()}`;
  const [items, [{ total }]] = await Promise.all([
    prisma.$queryRaw<OverrideRow[]>`
      SELECT a.id, a.action, a.reason, a."createdAt", a.before->>'aiVerdict' AS "aiVerdict", a.before->>'aiReason' AS "aiReason",
        a."targetId" AS "listingId", coalesce(l.title, a.before->>'title') AS title, l.images[1] AS image, l.status::text AS status,
        CASE WHEN u.id IS NULL THEN NULL ELSE json_build_object('id', u.id, 'fullName', u."fullName", 'email', u.email) END AS actor
      FROM "AdminAudit" a LEFT JOIN "Listing" l ON l.id = a."targetId" LEFT JOIN "User" u ON u.id = a."actorId"
      ${where} ORDER BY a."createdAt" DESC, a.id DESC LIMIT ${ADMIN_PAGE_SIZE} OFFSET ${(page - 1) * ADMIN_PAGE_SIZE}`,
    prisma.$queryRaw<[{ total: number }]>`SELECT count(*)::int AS total FROM "AdminAudit" a ${where}`,
  ]);
  return { items, total, page };
}

/** Cấu hình đang lưu (đọc thẳng DB, không qua bộ nhớ đệm 30 giây) */
async function readConfig(): Promise<AiSettings & { updatedAt: Date | null }> {
  const row = await prisma.aiConfig.findUnique({ where: { id: 'default' } });
  if (!row) return { ...AI_DEFAULTS, updatedAt: null };
  const prices = pricesSchema.safeParse(row.prices);
  return { composeEnabled: row.composeEnabled, assistantEnabled: row.assistantEnabled, reviewEnabled: row.reviewEnabled,
    usdToVnd: row.usdToVnd, prices: prices.success ? prices.data : {}, updatedAt: row.updatedAt };
}

/**
 * Cấu hình AI: { composeEnabled, assistantEnabled, reviewEnabled, usdToVnd, prices, updatedAt (null: chưa lưu lần nào),
 *   aiConfigured (máy chủ đã bật AI_ENABLED và có GEMINI_API_KEY), models (model đã gọi trong 30 ngày, để điền giá) }
 */
export async function getConfig(now = new Date()) {
  const [config, models] = await Promise.all([
    readConfig(),
    prisma.$queryRaw<{ model: string }[]>`
      SELECT DISTINCT model FROM "AiCall" WHERE "createdAt" >= ${rangeStart('30d', now)} AND model <> '' ORDER BY model`,
  ]);
  return { ...config, aiConfigured: aiProviderConfigured(), models: [...new Set([...models.map((row) => row.model), ...Object.keys(config.prices)])].sort() };
}

const SWITCH_LABELS = { composeEnabled: 'AI soạn tin', assistantEnabled: 'trợ lý AI', reviewEnabled: 'AI duyệt tin' } as const;

/** Mô tả thay đổi cho nhật ký quản trị, VD "Tắt AI soạn tin, đổi tỉ giá" */
export function describeConfigChange(old: AiSettings, next: AiSettings) {
  const parts: string[] = [];
  for (const [key, label] of Object.entries(SWITCH_LABELS) as [keyof typeof SWITCH_LABELS, string][]) {
    if (old[key] !== next[key]) parts.push(`${next[key] ? 'Bật' : 'Tắt'} ${label}`);
  }
  if (old.usdToVnd !== next.usdToVnd) parts.push('đổi tỉ giá');
  if (JSON.stringify(old.prices) !== JSON.stringify(next.prices)) parts.push('đổi bảng giá');
  const text = parts.join(', ') || 'Lưu cấu hình AI';
  return text.charAt(0).toUpperCase() + text.slice(1);
}

/** Lưu cấu hình, ghi nhật ký quản trị và áp dụng ngay trên máy chủ này (máy chủ khác tối đa 30 giây) */
export async function updateConfig(actorId: string, data: AiConfigInput) {
  await prisma.$transaction(async (tx) => {
    const old = await tx.aiConfig.findUnique({ where: { id: 'default' } });
    const item = await tx.aiConfig.upsert({ where: { id: 'default' }, create: { id: 'default', ...data }, update: data });
    const before = old ? { ...old, prices: pricesSchema.safeParse(old.prices).data ?? {} } : AI_DEFAULTS;
    await audit(tx, actorId, 'UPDATE', 'AI_CONFIG', 'default', describeConfigChange(before, data), old, item);
  });
  clearAiSettingsCache();
  return getConfig();
}
