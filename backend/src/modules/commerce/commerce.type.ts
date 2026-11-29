import { StoreTier } from '@prisma/client';

export const DAY_MS = 86_400_000;

/** Một kỳ gói cửa hàng: 30 ngày */
export const MONTH_MS = 30 * DAY_MS;

/** Gói Business bán cho người dùng (PERSONAL là gói Miễn phí mặc định, không bán) */
export const PURCHASABLE_STORE_TIERS = [StoreTier.BASIC, StoreTier.GROWING, StoreTier.PRO] as const;

/** Kỳ mua gói Business: 1 tháng hoặc 12 tháng (gói năm) */
export const PLAN_PERIODS = [1, 12] as const;
