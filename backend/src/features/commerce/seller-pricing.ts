/**
 * Chính sách người bán: giá dịch vụ theo nhóm ngành và hạn mức đăng theo nhóm mặt hàng.
 * Phần tính toán thuần, không đụng database, để test được.
 *
 * - Giá lưu bằng VND (ServicePrice.price), trả bằng xu: 1 xu = 1 đ, làm tròn lên, ít nhất 1 xu.
 * - Giảm giá theo gói Business áp dụng trên giá niêm yết rồi mới đổi sang xu.
 * - Hạn mức nhóm = hạn mức gốc × hệ số gói (phần trăm) / 100, làm tròn xuống.
 * - Kỳ cấp lượt theo giờ Việt Nam: chu kỳ 1 tháng bắt đầu ngày 1 mỗi tháng; chu kỳ 3 tháng theo quý (1/1, 1/4, 1/7, 1/10).
 */

/** Số đồng của 1 xu */
export const VND_PER_CREDIT = 1;
/** Giờ Việt Nam (UTC+7) */
const VN_OFFSET_MS = 7 * 60 * 60 * 1000;

export const clampPercent = (value: number) => Math.min(100, Math.max(0, Math.round(value)));

/** Giá xu của [vnd] sau khi giảm [discountPercent]; 0 khi giá 0 */
export function serviceCredits(vnd: number, discountPercent = 0) {
  if (vnd <= 0) return 0;
  return Math.max(1, Math.ceil((vnd * (100 - clampPercent(discountPercent))) / (100 * VND_PER_CREDIT)));
}

/** Hạn mức nhóm theo gói */
export const quotaLimit = (baseLimit: number, multiplierPercent: number) =>
  Math.max(0, Math.floor((baseLimit * Math.max(0, multiplierPercent)) / 100));

/** Kỳ cấp lượt chứa [now]: [start, end) theo giờ Việt Nam */
export function cycleWindow(now: Date, cycleMonths: number) {
  const months = cycleMonths >= 3 ? 3 : 1;
  const local = new Date(now.getTime() + VN_OFFSET_MS);
  const year = local.getUTCFullYear();
  const month = Math.floor(local.getUTCMonth() / months) * months;
  const start = new Date(Date.UTC(year, month, 1) - VN_OFFSET_MS);
  const end = new Date(Date.UTC(year, month + months, 1) - VN_OFFSET_MS);
  return { start, end };
}

export type QuotaMember = { subcategoryId: string; attributeKey: string; attributeValue: string };
export type QuotaGroupRule = { id: string; name: string; baseLimit: number; cycleMonths: number; members: QuotaMember[] };

const attributeOf = (attributes: unknown, key: string) => {
  if (!attributes || typeof attributes !== 'object' || Array.isArray(attributes)) return undefined;
  const value = (attributes as Record<string, unknown>)[key];
  return typeof value === 'string' || typeof value === 'number' ? String(value) : undefined;
};

/**
 * Nhóm hạn mức của một tin: dòng khớp thuộc tính (VD phu-tung-xe + part_type = car) được ưu tiên,
 * sau đó tới dòng chung của danh mục con. Null khi danh mục con không thuộc nhóm nào.
 */
export function groupFor<T extends QuotaGroupRule>(groups: T[], subcategoryId: string | null | undefined, attributes: unknown): T | null {
  if (!subcategoryId) return null;
  let general: T | null = null;
  for (const group of groups) {
    for (const member of group.members) {
      if (member.subcategoryId !== subcategoryId) continue;
      if (!member.attributeKey) general ??= group;
      else if (attributeOf(attributes, member.attributeKey) === member.attributeValue) return group;
    }
  }
  return general;
}

export type CountedListing = { subcategoryId: string | null; attributes: unknown; publishedAt: Date | null };

export type GroupQuota = {
  groupId: string;
  name: string;
  cycleMonths: number;
  used: number;
  limit: number;
  cycleStartsAt: Date;
  cycleEndsAt: Date;
  freeAvailable: boolean;
};

/**
 * Lượt đã dùng và hạn mức từng nhóm trong kỳ hiện tại. [listings] là tin miễn phí đã gửi đăng
 * (không tính nháp, bị từ chối, tin trả xu); tin đăng trước đầu kỳ không tính.
 */
export function groupQuotas(groups: QuotaGroupRule[], listings: CountedListing[], multiplierPercent: number, now: Date): GroupQuota[] {
  const used = new Map<string, number>();
  const windows = new Map(groups.map((group) => [group.id, cycleWindow(now, group.cycleMonths)]));
  for (const listing of listings) {
    const group = groupFor(groups, listing.subcategoryId, listing.attributes);
    if (!group || !listing.publishedAt) continue;
    const window = windows.get(group.id)!;
    if (listing.publishedAt.getTime() < window.start.getTime()) continue;
    used.set(group.id, (used.get(group.id) ?? 0) + 1);
  }
  return groups.map((group) => {
    const window = windows.get(group.id)!;
    const limit = quotaLimit(group.baseLimit, multiplierPercent);
    const count = used.get(group.id) ?? 0;
    return {
      groupId: group.id, name: group.name, cycleMonths: group.cycleMonths >= 3 ? 3 : 1, used: count, limit,
      cycleStartsAt: window.start, cycleEndsAt: window.end, freeAvailable: count < limit,
    };
  });
}

/** Đầu kỳ sớm nhất trong các nhóm, để chỉ đọc tin từ mốc này */
export const earliestCycleStart = (groups: { cycleMonths: number }[], now: Date) =>
  new Date(Math.min(now.getTime(), ...groups.map((group) => cycleWindow(now, group.cycleMonths).start.getTime())));
