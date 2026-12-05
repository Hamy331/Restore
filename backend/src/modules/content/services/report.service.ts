import { disconnectUser } from '../../chat/services/chat.events.js';
import { AppError } from '../../../common/errors/app-error.js';
import { audit } from '../../../common/audit/admin-audit.js';
import { changed, integer, version } from '../../../common/validation/admin-input.js';
import { withQuotaTransaction } from '../../commerce/index.js';
import { getAdminListing, moderate, removeStoredImages } from '../../listings/index.js';
import { getAdminUser, sanctionUser } from '../../users/index.js';
import {
  findReportableFeedPost,
  getAdminReportTarget,
  removeFeedPostForAdmin,
} from '../../feeds/index.js';
import type { AdminReportQuery, PageQuery, ReportInput, ResolveReportInput } from '../content.dto.js';
import { findReportableReview, getAdminReview, removeReviewForAdmin } from '../../chat/index.js';
import {
  FEED_POST_REPORT_ACTIONS,
  LISTING_REPORT_ACTIONS,
  PAGE_SIZE,
  REVIEW_REPORT_ACTIONS,
  USER_REPORT_ACTIONS,
} from '../content.type.js';
import * as reportRepository from '../repositories/report.repository.js';
import { applyReportReason } from './report-policy.service.js';

/** Báo cáo tin đang hiển thị hoặc thành viên; không tự báo cáo mình, mỗi đối tượng một báo cáo đang mở */
export function create(reporterId: string, input: ReportInput) {
  const { targetType, targetId } = input;
  return withQuotaTransaction(async (tx) => {
    const target = targetType === 'USER'
      ? await reportRepository.findUserMember(tx, targetId)
      : targetType === 'LISTING'
        ? await reportRepository.findAvailableListing(tx, targetId)
        : targetType === 'REVIEW'
          ? await findReportableReview(tx, targetId)
          : await findReportableFeedPost(tx, targetId);
    if (!target) throw new AppError(404, 'TARGET_NOT_FOUND', 'Đối tượng không tồn tại.');
    if (
      (targetType === 'USER' && targetId === reporterId) ||
      (targetType === 'LISTING' && (target as { ownerId?: string }).ownerId === reporterId) ||
      ((targetType === 'FEED_POST' || targetType === 'REVIEW') && (target as { authorId?: string }).authorId === reporterId)
    ) {
      throw new AppError(400, 'INVALID_REPORT', 'Không tự báo cáo mình.');
    }
    if (await reportRepository.findOpenReport(tx, reporterId, targetType, targetId)) {
      throw new AppError(409, 'REPORT_EXISTS', 'Bạn đã có báo cáo đang chờ xử lý.');
    }
    const reason = input.reasonCode ? await reportRepository.findReason(tx, input.reasonCode) : null;
    return reportRepository.createReport(tx, { reporterId, ...applyReportReason(input, reason) });
  });
}

export const listMine = (reporterId: string, { page }: PageQuery) =>
  reportRepository.findMine(reporterId, (page - 1) * PAGE_SIZE, PAGE_SIZE);

/* ---------- Quản trị (/admin/reports) ---------- */

/** Báo cáo, mới trước, 25 mỗi trang */
export async function listForAdmin(query: AdminReportQuery) {
  const [reports, total] = await reportRepository.findPage(query, query.asOf ?? new Date());
  const reporters = new Map((await reportRepository.findReporters([...new Set(reports.map((r) => r.reporterId))])).map((u) => [u.id, u]));
  const items = reports.map((report) => ({ ...report, reporter: reporters.get(report.reporterId) ?? null }));
  return { items, total, page: query.page };
}

export async function groups(query: AdminReportQuery) {
  const now = query.asOf ?? new Date();
  return { ...await reportRepository.findGroups(query, now), page: query.page, limit: query.limit, asOf: now.toISOString() };
}

/**
 * Xử lý báo cáo đang mở (updatedAt phải khớp), ghi AdminAudit.
 * REMOVE gỡ tin hoặc bài viết bảng tin; WARN / SUSPEND (days, mặc định 7) / BAN xử lý thành viên.
 * Mọi quyết định thay đổi đối tượng đều cần targetUpdatedAt.
 */
export function resolve(actorId: string, id: string, { action, reason, expected, days, targetUpdatedAt }: ResolveReportInput) {
  return withQuotaTransaction(async (tx) => {
    const report = await reportRepository.findByIdOrThrow(id, tx);
    if (report.status !== 'OPEN') throw new AppError(409, 'REPORT_CLOSED', 'Báo cáo đã được xử lý.');
    const allowed = report.targetType === 'LISTING'
      ? LISTING_REPORT_ACTIONS
      : report.targetType === 'USER'
        ? USER_REPORT_ACTIONS
        : report.targetType === 'FEED_POST'
          ? FEED_POST_REPORT_ACTIONS
          : report.targetType === 'REVIEW'
            ? REVIEW_REPORT_ACTIONS
            : null;
    if (!allowed || !allowed.includes(action)) {
      throw new AppError(400, 'INVALID_DECISION', 'Hành động không phù hợp đối tượng.');
    }
    // Gỡ tin bỏ luôn bản sửa chờ duyệt: ảnh chỉ bản sửa dùng được xóa file sau khi commit
    const removedImages = action === 'REMOVE' && report.targetType === 'LISTING'
      ? await moderate(tx, actorId, report.targetId, 'REMOVE', reason, version(targetUpdatedAt))
      : [];
    if (action === 'REMOVE' && report.targetType === 'FEED_POST') {
      await removeFeedPostForAdmin(tx, actorId, report.targetId, reason, version(targetUpdatedAt));
    }
    if (action === 'REMOVE' && report.targetType === 'REVIEW') {
      await removeReviewForAdmin(tx, report.targetId, reason, version(targetUpdatedAt));
      await audit(tx, actorId, 'REMOVE', 'REVIEW', report.targetId, reason);
    }
    if (action === 'WARN' || action === 'SUSPEND' || action === 'BAN') {
      await sanctionUser(tx, actorId, report.targetId, action, reason, integer(days ?? 7, 1, 365), version(targetUpdatedAt));
    }
    changed(await reportRepository.closeWhereVersion(tx, report.id, expected,
      { status: action === 'DISMISS' ? 'DISMISSED' : 'RESOLVED', decision: action, resolution: reason }));
    await audit(tx, actorId, action, 'REPORT', report.id, reason);
    return { target: report.targetId, removedImages };
  }).then(async ({ target, removedImages }) => {
    await removeStoredImages(removedImages);
    if (action === 'SUSPEND' || action === 'BAN') disconnectUser(target);
    return { updated: true };
  });
}

/** Đối tượng bị báo cáo: hồ sơ thành viên hoặc tin (null nếu đã mất) */
export async function getTarget(id: string) {
  const report = await reportRepository.findByIdOrThrow(id);
  if (report.targetType === 'USER') return getAdminUser(report.targetId);
  if (report.targetType === 'LISTING') return getAdminListing(report.targetId);
  if (report.targetType === 'FEED_POST') return getAdminReportTarget(report.targetId);
  if (report.targetType === 'REVIEW') return getAdminReview(report.targetId);
  return null;
}
