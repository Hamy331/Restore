import { ListingStatus } from '@prisma/client';
import type { Db } from './listing.repository.js';

/** Trạng thái đang hiển thị / chờ duyệt / giữ chỗ */
export const COUNTED_STATUSES: ListingStatus[] = [ListingStatus.PENDING, ListingStatus.AVAILABLE, ListingStatus.RESERVED];

/** Tin không chiếm lượt đăng: nháp và tin bị từ chối (được trả lượt) */
const NOT_POSTED: ListingStatus[] = [ListingStatus.DRAFT, ListingStatus.REJECTED];

export const findCategoryRules = (tx: Db) =>
  tx.category.findMany({
    where: { active: true }, orderBy: { id: 'asc' },
    select: { id: true, displayDays: true, maxDisplayDays: true, metadata: true },
  });

/** Nhóm hạn mức kèm danh mục con, theo thứ tự hiển thị */
export const findQuotaGroups = (tx: Db) =>
  tx.quotaGroup.findMany({
    orderBy: [{ sortOrder: 'asc' }, { id: 'asc' }],
    select: {
      id: true, name: true, baseLimit: true, cycleMonths: true,
      members: { select: { subcategoryId: true, attributeKey: true, attributeValue: true } },
    },
  });

/**
 * Tin miễn phí đã gửi đăng từ [since] (chiếm lượt của nhóm): không tính nháp, tin bị từ chối, tin trả xu
 * và tin [excludeId] (tin đang sửa / đăng lại).
 */
export const findCountedListings = (tx: Db, ownerId: string, since: Date, excludeId?: string) =>
  tx.listing.findMany({
    where: {
      ownerId, paidCredits: 0, status: { notIn: NOT_POSTED }, publishedAt: { gte: since },
      ...(excludeId && { id: { not: excludeId } }),
    },
    select: { subcategoryId: true, attributes: true, publishedAt: true },
  });
