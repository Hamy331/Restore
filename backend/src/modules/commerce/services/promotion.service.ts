import { emit } from '../../../common/events/domain-events.js';
import { audit } from '../../../common/audit/admin-audit.js';
import { prisma } from '../../../lib/prisma.js';
import { ADMIN_PAGE_SIZE } from '../../../common/validation/admin-input.js';
import { AppError } from '../../../common/errors/app-error.js';
import type { AdminOrderQuery, PromotionPackageInput } from '../commerce.dto.js';
import * as promotionRepository from '../repositories/promotion.repository.js';
import { promotionEvent } from './promotion-events.js';
import { withQuotaTransaction } from './quota.service.js';

/* ---------- Gói đẩy tin ---------- */

export const listPackages = () => promotionRepository.findAllPackages();

export async function createPackage(actorId: string, input: PromotionPackageInput) {
  return withQuotaTransaction(async (tx) => {
    const item = await promotionRepository.createPackage(tx, input);
    await audit(tx, actorId, 'CREATE', 'PROMOTION_PACKAGE', item.id, item.name);
    return item;
  });
}

/** Gói đã có giao dịch chỉ được sửa tên, giá và trạng thái bán */
export async function updatePackage(actorId: string, id: string, input: PromotionPackageInput) {
  return withQuotaTransaction(async (tx) => {
    const existing = await promotionRepository.findPackageWithUsage(tx, id);
    if (!existing) throw new AppError(404, 'PROMOTION_PACKAGE_NOT_FOUND', 'Không tìm thấy gói quảng cáo.');
    if ((existing._count.promotions || existing._count.orders) &&
        (existing.kind !== input.kind || existing.durationDays !== input.durationDays || existing.priority !== input.priority)) {
      throw new AppError(409, 'PROMOTION_PACKAGE_IN_USE', 'Gói đã có giao dịch. Chỉ được sửa tên, giá và trạng thái bán.');
    }
    if (!await promotionRepository.updatePackage(tx, id, input)) {
      throw new AppError(404, 'PROMOTION_PACKAGE_NOT_FOUND', 'Không tìm thấy gói quảng cáo.');
    }
    const updated = await promotionRepository.findPackage(tx, id);
    await audit(tx, actorId, 'UPDATE', 'PROMOTION_PACKAGE', id, input.name, existing, updated);
    return updated;
  });
}

/* ---------- Đẩy tin ---------- */

export const listMine = (userId: string) => promotionRepository.findMyPromotions(userId);

/** Job chỉ xét lượt quảng bá kết thúc trong khoảng này (backend tắt lâu hơn thì bỏ, không báo muộn) */
const ENDED_LOOKBACK_MS = 6 * 60 * 60 * 1000;

/**
 * Job báo hết thời gian đẩy tin / Hot sale (2.6): lượt kết thúc trong 6 giờ gần nhất, tin còn hiển thị,
 * và không có lượt cùng loại nối tiếp (đơn mua thêm chạy liền sau). Mỗi lượt báo một lần (dedupeKey).
 */
export async function notifyEndedPromotions(now = new Date()) {
  const ended = await promotionRepository.findEndedPromotions(new Date(now.getTime() - ENDED_LOOKBACK_MS), now);
  let count = 0;
  for (const promotion of ended) {
    if (await promotionRepository.findRunningPromotion(prisma, promotion.listingId, promotion.package.kind, now)) continue;
    await emit('promotion.ended', promotionEvent(promotion.listing, promotion));
    count++;
  }
  return count;
}

/* ---------- Quản trị (/admin/promotion-orders) ---------- */

/** Đơn đẩy tin, 25 đơn mỗi trang */
export async function listOrders({ page, status }: AdminOrderQuery) {
  const [items, total] = await promotionRepository.findOrderPage(status, (page - 1) * ADMIN_PAGE_SIZE, ADMIN_PAGE_SIZE);
  return { items, total, page };
}
