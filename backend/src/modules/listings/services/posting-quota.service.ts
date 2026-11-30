import { StoreTier } from '@prisma/client';
import { AppError } from '../../../common/errors/app-error.js';
import { loadPriceBook, storePackageForUser, storeUsage, type PriceBook } from '../../commerce/index.js';
import { earliestCycleStart, groupFor, groupQuotas, serviceCredits, type QuotaGroupRule } from '../../commerce/seller-pricing.js';
import { subcategoriesOf } from '../../catalog/category-tree.js';
import { availableCredits, holdForListing } from '../../credits/index.js';
import { extraDaysCredits, freeDaysFor, legacyPacks, MAX_START_DELAY_DAYS, type DisplayRule } from '../display-pricing.js';
import { categorySummaries } from '../posting-quota.js';
import type { Db } from '../repositories/listing.repository.js';
import * as quotaRepository from '../repositories/posting-quota.repository.js';
import { quotaGroupNames } from '../quota-group-names.js';

/** Thời hạn hiển thị mặc định để app cũ hiển thị khi chưa chọn chuyên mục */
const DEFAULT_DISPLAY_DAYS = 45;
/** Giữ cho app cũ (trước đây là cửa sổ chống đăng lại); hạn mức giờ tính theo kỳ của nhóm */
const LEGACY_RECENT_WINDOW_DAYS = 30;
/** Giới hạn của gói cao nhất, để app cũ giới thiệu khi nâng cấp */
const BUSINESS_LIMIT = 30;

/** Bảng giá ngày hiển thị của chuyên mục theo nhóm ngành (ServicePrice DISPLAY_30D / DISPLAY_60D) */
export function displayRuleOf(category: { id: string; displayDays: number; maxDisplayDays: number }, book: PriceBook): DisplayRule {
  const dayPrices = ([[30, 'DISPLAY_30D'], [60, 'DISPLAY_60D']] as const)
    .map(([days, service]) => ({ days, vnd: book.vnd(category.id, service) ?? 0 }))
    .filter((item) => item.vnd > 0);
  return { displayDays: category.displayDays, maxDisplayDays: category.maxDisplayDays, dayPrices };
}

/** Gói Business đang dùng và bảng giá dịch vụ, cho các thao tác tính giá theo tin */
export async function listingPricing(tx: Db, ownerId: string, now: Date) {
  const [plan, book] = await Promise.all([storePackageForUser(tx, ownerId, now), loadPriceBook(tx)]);
  return { plan: plan.package, book };
}

/** Giá xu đăng thêm 1 tin khi hết lượt, sau khi giảm theo gói */
export const extraListingCredits = (book: PriceBook, categoryId: string, discountPercent: number) =>
  serviceCredits(book.require(categoryId, 'EXTRA_LISTING'), discountPercent);

/**
 * Hạn mức đăng tin của người dùng cho GET /me/posting-quota.
 * Mọi gói tính theo nhóm mặt hàng: hạn mức gốc × hệ số gói Business, cấp lại mỗi kỳ; hết lượt thì trả xu.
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

  const daily = { used: usage.today, limit: pkg.dailyListingLimit };
  const boost = {
    freePerMonth: pkg.monthlyPromotionQuota,
    freeLeft: Math.max(0, pkg.monthlyPromotionQuota - usage.promotionsThisMonth),
    discountPercent: pkg.boostDiscountPercent,
  };
  const extra = (categoryId: string) => {
    const vnd = book.vnd(categoryId, 'EXTRA_LISTING');
    return vnd === null ? null : serviceCredits(vnd, pkg.extraListingDiscountPercent);
  };
  const displayRules = new Map(rules.map((rule) => [rule.id, displayRuleOf(rule, book)]));
  const first = displayRules.values().next().value;
  const display = {
    packs: first ? legacyPacks(first).packs : [], freeDaysPercent: pkg.freeDaysPercent,
    extendDiscountPercent: pkg.extendDiscountPercent, autoExtend: false, maxStartDelayDays: MAX_START_DELAY_DAYS,
  };

  const categoryItems = rules.map((rule) => {
    const summary = summaries.get(rule.id)!;
    const displayRule = displayRules.get(rule.id)!;
    const legacy = legacyPacks(displayRule);
    const bump = book.vnd(rule.id, 'BUMP_1D');
    return {
      categoryId: rule.id, used: summary.used, limit: summary.limit, recentUsed: 0, recentLimit: 0,
      groupIds: summary.groupIds, extraCredits: extra(rule.id),
      boostCredits: bump === null ? null : serviceCredits(bump, pkg.boostDiscountPercent),
      displayDays: freeDaysFor(displayRule, pkg), maxDisplayDays: rule.maxDisplayDays,
      dayPackCredits: legacy.dayPackCredits, dayPacks: legacy.packs,
      extendCredits: extraDaysCredits(30, displayRule, pkg),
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
    displayDays: DEFAULT_DISPLAY_DAYS, recentWindowDays: LEGACY_RECENT_WINDOW_DAYS, businessLimit: BUSINESS_LIMIT,
    daily, wallet: { available: wallet }, boost, display,
    defaultLimit: groupItems[0]?.limit ?? 0, total, categories: categoryItems, groups: groupItems,
  };
}

export type PostingSlotOptions = {
  categoryId: string;
  /** Danh mục con và thuộc tính của tin, để biết tin thuộc nhóm hạn mức nào */
  subcategoryId: string | null | undefined;
  attributes: unknown;
  /** Kiểm tra lượt đăng trong ngày (đăng mới), không kiểm khi sửa / hiện lại tin */
  daily: boolean;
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
  if (options.daily && quota.daily.used >= quota.daily.limit) {
    throw new AppError(409, 'DAILY_LISTING_LIMIT', 'Bạn đã dùng hết lượt đăng tin trong ngày.');
  }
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

/**
 * Giữ xu cho tin [listingId]: [price] xu đăng vượt hạn mức cộng [dayCredits] xu cho [paidDays] ngày hiển thị thêm.
 * Gộp một lần giữ để báo thiếu xu đúng tổng; duyệt thì trừ hẳn, từ chối thì hoàn.
 */
export async function chargeListing(tx: Db, ownerId: string, listingId: string, price: number, title: string,
  days: { paidDays: number; credits: number } = { paidDays: 0, credits: 0 }) {
  const amount = price + days.credits;
  if (amount <= 0) return;
  const parts = [...(price > 0 ? ['Đăng thêm tin khi hết lượt'] : []), ...(days.credits > 0 ? [`Thêm ${days.paidDays} ngày hiển thị`] : [])];
  await holdForListing(tx, { userId: ownerId, listingId, amount, note: `${parts.join(' + ')} · ${title}`.slice(0, 200) });
}
