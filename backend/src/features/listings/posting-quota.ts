/**
 * Hạn mức đăng tin theo nhóm mặt hàng (chính sách người bán, mục 3.1). Phần tính toán thuần, không đụng database.
 *
 * - Mỗi nhóm mặt hàng (QuotaGroup) có hạn mức riêng = hạn mức gốc × hệ số gói Business, làm tròn xuống.
 * - Lượt được cấp mỗi kỳ (tháng, hoặc quý với nhóm chu kỳ 3 tháng), theo giờ Việt Nam; tin đã gửi đăng trong kỳ
 *   chiếm một lượt (kể cả đã ẩn / đã bán), tin bị từ chối được trả lượt, tin trả xu không chiếm lượt.
 * - Hết lượt thì đăng thêm bằng xu theo giá EXTRA_LISTING của nhóm ngành, giảm theo gói.
 * - Tin hết hạn kích hoạt lại tính như đăng mới.
 *
 * Phần tính lượt theo nhóm ở commerce/seller-pricing.ts; file này gom lại theo chuyên mục cho màn đăng tin.
 */
import type { GroupQuota, QuotaGroupRule } from '../commerce/seller-pricing.js';

/** Lý do không đăng miễn phí được; CATEGORY = nhóm mặt hàng của tin đã hết lượt trong kỳ */
export type QuotaBlock = 'CATEGORY';

export type CategoryQuotaSummary = {
  categoryId: string;
  /** Tổng lượt đã dùng / hạn mức của các nhóm thuộc chuyên mục */
  used: number;
  limit: number;
  /** Nhóm hạn mức thuộc chuyên mục */
  groupIds: string[];
  /** Còn ít nhất một nhóm còn lượt; lượt thật kiểm tra theo danh mục con khi đăng */
  freeAvailable: boolean;
  blockedBy: QuotaBlock | null;
};

/** Gom lượt theo chuyên mục: nhóm thuộc chuyên mục khi có danh mục con của chuyên mục đó */
export function categorySummaries(categories: { id: string; subcategoryIds: string[] }[], groups: QuotaGroupRule[],
  quotas: GroupQuota[]): CategoryQuotaSummary[] {
  const byId = new Map(quotas.map((item) => [item.groupId, item]));
  return categories.map((category) => {
    const subs = new Set(category.subcategoryIds);
    const owned = groups.filter((group) => group.members.some((member) => subs.has(member.subcategoryId)))
      .map((group) => byId.get(group.id)!).filter(Boolean);
    const free = owned.length === 0 || owned.some((item) => item.freeAvailable);
    return {
      categoryId: category.id,
      used: owned.reduce((sum, item) => sum + item.used, 0),
      limit: owned.reduce((sum, item) => sum + item.limit, 0),
      groupIds: owned.map((item) => item.groupId),
      freeAvailable: free,
      blockedBy: free ? null : 'CATEGORY',
    };
  });
}
