import { StoreTier } from '@prisma/client';
import { AppError } from '../../../common/errors/app-error.js';
import { loadPriceBook, storePackageForUser, storeUsage, type PriceBook } from '../../commerce/index.js';
import { earliestCycleStart, groupFor, groupQuotas, serviceCredits, type QuotaGroupRule } from '../../commerce/seller-pricing.js';
import { subcategoriesOf } from '../../catalog/category-tree.js';
import { availableCredits, holdForListing } from '../../credits/index.js';
import { DISPLAY_PACKS, displayPacks, extendCredits, MAX_START_DELAY_DAYS, type DayPrice } from '../display-pricing.js';
import { categorySummaries } from '../posting-quota.js';
import type { Db } from '../repositories/listing.repository.js';
import * as quotaRepository from '../repositories/posting-quota.repository.js';
import { quotaGroupNames } from '../quota-group-names.js';

/** Giữ cho app cũ (trước đây là cửa sổ chống đăng lại); hạn mức giờ tính theo kỳ của nhóm */
const LEGACY_RECENT_WINDOW_DAYS = 30;
/** Giới hạn của gói cao nhất, để app cũ giới thiệu khi nâng cấp */
const BUSINESS_LIMIT = 30;

/** Giá gia hạn 15 / 30 ngày hiển thị của chuyên mục theo nhóm ngành (ServicePrice DISPLAY_15D / DISPLAY_30D) */
export const displayPricesOf = (categoryId: string, book: PriceBook): DayPrice[] =>
  DISPLAY_PACKS.map(({ days, service }) => ({ days, vnd: book.vnd(categoryId, service) ?? 0 })).filter((item) => item.vnd > 0);

/** Gói Business đang dùng và bảng giá dịch vụ, cho các thao tác tính giá theo tin */
export async function listingPricing(tx: Db, ownerId: string, now: Date) {
  const [plan, book] = await Promise.all([storePackageForUser(tx, ownerId, now), loadPriceBook(tx)]);
  return { plan: plan.package, book };
}

/**
 * Hạn mức đăng tin của người dùng cho GET /me/posting-quota.
 * Mọi gói tính theo nhóm mặt hàng: hạn mức gốc × hệ số gói Business, cấp lại mỗi kỳ; hết lượt thì trả xu.
 * Không giới hạn số tin mỗi ngày: dùng hết lượt của nhóm trong một ngày cũng được (daily.limit = null).
 * Thời hạn hiển thị ban đầu theo gói (display.displayDays), gia hạn 15 / 30 ngày theo giá nhóm ngành (display.packs mỗi chuyên mục).
 * Trả thêm groups[] (lượt từng nhóm) để app hiện đúng nhóm của danh mục con; categories[] giữ dạng cũ.
 */
export async function postingQuota(tx: Db, ownerId: string, now: Date, excludeId?: string) {
  const [plan, usage, rules, groupRows, wallet, book] = await Promise.all([
    storePackageForUser(tx, ownerId, now),
    storeUsage(tx, ownerId, now),
    quotaRepository.findCategoryRules(tx),
    quotaRepository.findQuotaGroups(tx),
    availableCredits(tx, ownerId),
    loadPriceBook(tx),
  ]);
  const pkg = plan.package;
  const groups: QuotaGroupRule[] = groupRows;
  const counted = await quotaRepository.findCountedListings(tx, ownerId, earliestCycleStart(groups, now), excludeId);
  const quotas = groupQuotas(groups, counted, pkg.quotaMultiplierPercent, now);
  const categories = rules.map((rule) => ({ id: rule.id, subcategoryIds: subcategoriesOf(rule.metadata).map((sub) => sub.id) }));
  const categoryOfSub = new Map(categories.flatMap((category) => category.subcategoryIds.map((id) => [id, category.id] as const)));
  const summaries = new Map(categorySummaries(categories, groups, quotas).map((item) => [item.categoryId, item]));

  const discount = pkg.serviceDiscountPercent;
  const daily = { used: usage.today, limit: null };
  const boost = { freePerMonth: 0, freeLeft: 0, discountPercent: discount };
  const extra = (categoryId: string) => {
    const vnd = book.vnd(categoryId, 'EXTRA_LISTING');
    return vnd === null ? null : serviceCredits(vnd, discount);
  };
  const prices = new Map(rules.map((rule) => [rule.id, displayPricesOf(rule.id, book)]));
  const first = prices.values().next().value ?? [];
  const display = {
    displayDays: pkg.displayDays, packs: displayPacks(first, discount), freeDaysPercent: 100,
    extendDiscountPercent: discount, autoExtend: false, maxStartDelayDays: MAX_START_DELAY_DAYS,
  };

  const categoryItems = rules.map((rule) => {
    const summary = summaries.get(rule.id)!;
    const dayPrices = prices.get(rule.id)!;
    const bump = book.vnd(rule.id, 'BUMP_1D');
    return {
      categoryId: rule.id, used: summary.used, limit: summary.limit, recentUsed: 0, recentLimit: 0,
      groupIds: summary.groupIds, extraCredits: extra(rule.id),
      boostCredits: bump === null ? null : serviceCredits(bump, discount),
      // Lúc đăng không mua thêm ngày: số ngày hiển thị = tối đa = thời hạn ban đầu của gói
      displayDays: pkg.displayDays, maxDisplayDays: pkg.displayDays,
      dayPackCredits: extendCredits(30, dayPrices, discount) ?? 0, dayPacks: displayPacks(dayPrices, discount),
      extendCredits: extendCredits(30, dayPrices, discount) ?? 0,
      freeAvailable: summary.freeAvailable, blockedBy: summary.blockedBy,
    };
  });
  const names = quotaGroupNames(groups, rules);
  const groupItems = quotas.map((quota) => {
    const group = groups.find((item) => item.id === quota.groupId)!;
    const categoryId = group.members.map((member) => categoryOfSub.get(member.subcategoryId)).find(Boolean) ?? null;
    return {
      ...quota, names: names.get(group.id) ?? { vi: group.name }, categoryId, extraCredits: categoryId ? extra(categoryId) : null,
      members: group.members.map(({ subcategoryId, attributeKey, attributeValue }) => ({ subcategoryId, attributeKey, attributeValue })),
    };
  });
  const total = { used: quotas.reduce((sum, item) => sum + item.used, 0), limit: quotas.reduce((sum, item) => sum + item.limit, 0) };

  return {
    tier: pkg.tier, accountType: pkg.tier === StoreTier.PERSONAL ? 'personal' as const : 'business' as const,
    quotaMultiplierPercent: pkg.quotaMultiplierPercent,
    displayDays: pkg.displayDays, recentWindowDays: LEGACY_RECENT_WINDOW_DAYS, businessLimit: BUSINESS_LIMIT,
    daily, wallet: { available: wallet }, boost, display,
    defaultLimit: groupItems[0]?.limit ?? 0, total, categories: categoryItems, groups: groupItems,
  };
}

export type PostingSlotOptions = {
  categoryId: string;
  /** Danh mục con và thuộc tính của tin, để biết tin thuộc nhóm hạn mức nào */
  subcategoryId: string | null | undefined;
  attributes: unknown;
  /** Người dùng đồng ý trả xu khi hết lượt miễn phí */
  payWithCredits: boolean;
  /** Tin đang sửa / đăng lại, không tính vào số đã dùng */
  excludeId?: string;
};

/**
 * Kiểm tra còn lượt đăng ở nhóm mặt hàng của tin. Trả về số xu phải trả (0 = miễn phí).
 * Hết lượt mà chưa đồng ý trả xu thì 409 POSTING_LIMIT_REACHED kèm giá và hạn kỳ cấp lượt mới.
 */
export async function assertPostingSlot(tx: Db, ownerId: string, now: Date, options: PostingSlotOptions) {
  const quota = await postingQuota(tx, ownerId, now, options.excludeId);
  const category = quota.categories.find((item) => item.categoryId === options.categoryId);
  if (!category) throw new AppError(400, 'INVALID_LISTING', 'Danh mục không tồn tại.', 'categoryId');
  const rule = groupFor(quota.groups.map((item) => ({ ...item, id: item.groupId, baseLimit: 0 })), options.subcategoryId, options.attributes);
  // Danh mục con chưa thuộc nhóm nào thì không giới hạn
  const group = rule ? quota.groups.find((item) => item.groupId === rule.id)! : null;
  if (!group || group.freeAvailable) return 0;
  const extraCredits = group.extraCredits ?? category.extraCredits;
  if (extraCredits === null) throw new AppError(503, 'SERVICE_PRICE_UNAVAILABLE', 'Dịch vụ tạm thời chưa có giá. Vui lòng thử lại sau.');
  if (!options.payWithCredits) {
    throw new AppError(409, 'POSTING_LIMIT_REACHED',
      `Bạn đã dùng hết ${group.limit} lượt đăng miễn phí của nhóm "${group.name}" trong kỳ này.`, undefined, {
        categoryId: category.categoryId, groupId: group.groupId, groupName: group.name, blockedBy: 'CATEGORY',
        used: group.used, limit: group.limit, cycleEndsAt: group.cycleEndsAt.toISOString(),
        totalUsed: quota.total.used, totalLimit: quota.total.limit,
        extraCredits, available: quota.wallet.available,
      });
  }
  return extraCredits;
}

/** Giữ [price] xu đăng vượt hạn mức cho tin [listingId]; duyệt thì trừ hẳn, từ chối thì hoàn. */
export async function chargeListing(tx: Db, ownerId: string, listingId: string, price: number, title: string) {
  if (price <= 0) return;
  await holdForListing(tx, { userId: ownerId, listingId, amount: price, note: `Đăng thêm tin khi hết lượt · ${title}`.slice(0, 200) });
}
