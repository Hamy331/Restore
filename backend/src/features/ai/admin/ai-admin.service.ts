import { audit } from '../../../common/audit/admin-audit.js';
import { ADMIN_PAGE_SIZE } from '../../../common/validation/admin-input.js';
import { prisma } from '../../../lib/prisma.js';
import { AI_DEFAULTS, aiProviderConfigured, clearAiSettingsCache, pricesSchema, type AiSettings } from '../usage/ai-config.service.js';
import * as aiUsageRepository from '../usage/repositories/ai-usage.repository.js';
import { AI_RANGES, type AiConfigInput, type AiOverridesQuery, type AiRange } from './ai-admin.validator.js';
import * as repository from './repositories/ai-admin.repository.js';
import { OVERRIDE_ACTIONS } from './repositories/ai-admin.repository.js';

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

/** Admin quyết định ngược AI (xem OVERRIDE_ACTIONS trong repository) */
export { OVERRIDE_ACTIONS };

export function isOverride(action: string, aiVerdict: unknown) {
  if (aiVerdict !== 'OK' && aiVerdict !== 'SUSPECT') return false;
  return (OVERRIDE_ACTIONS[aiVerdict] as readonly string[]).includes(action);
}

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
    repository.featureUsage(since),
    repository.errorsByStatus(since),
    repository.usageSeries(since, format),
    repository.composeStats(since),
    repository.topUsers(since),
    repository.reviewVerdicts(since),
    repository.reviewDecisions(since),
    repository.approvalByAssist(since),
    repository.assistedListings(since),
    repository.modelsSince(since),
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
      autoApproved: decisions.autoApproved, autoRefused: decisions.autoRefused, checked: decisions.checked, overrides: decisions.overrides,
      overrideRate: percent(decisions.overrides, decisions.checked),
    },
    assisted: { listings: listings.assisted, totalListings: listings.total, withAi: group(true), withoutAi: group(false) },
    topUsers: users.map(({ costUsd, ...row }) => ({ ...row, costVnd: vnd(costUsd) })),
    unpricedModels: models.map((row) => row.model).filter((model) => !settings.prices[model]),
  };
}


/**
 * Lần admin quyết định ngược AI trong [range], mới nhất trước, 25 dòng mỗi trang: { items, total, page }.
 * Mỗi dòng: { id, action, reason (lý do của admin), createdAt, aiVerdict, aiReason, listingId,
 *   title, image, status (null khi tin đã bị xoá), actor }
 */
export async function listOverrides({ range, page }: AiOverridesQuery, now = new Date()) {
  const since = rangeStart(range, now);
  const [items, [{ total }]] = await Promise.all([
    repository.findOverrides(since, ADMIN_PAGE_SIZE, (page - 1) * ADMIN_PAGE_SIZE),
    repository.countOverrides(since),
  ]);
  return { items, total, page };
}

/** Cấu hình đang lưu (đọc thẳng DB, không qua bộ nhớ đệm 30 giây) */
async function readConfig(): Promise<AiSettings & { updatedAt: Date | null }> {
  const row = await aiUsageRepository.findConfig();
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
    repository.modelsSince(rangeStart('30d', now)),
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
    const old = await aiUsageRepository.findConfig(tx);
    const item = await aiUsageRepository.upsertConfig(tx, data);
    const before = old ? { ...old, prices: pricesSchema.safeParse(old.prices).data ?? {} } : AI_DEFAULTS;
    await audit(tx, actorId, 'UPDATE', 'AI_CONFIG', 'default', describeConfigChange(before, data), old, item);
  });
  clearAiSettingsCache();
  return getConfig();
}
