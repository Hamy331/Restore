import { on } from '../../common/events/domain-events.js';
import { activatePaidPlan } from './services/store.service.js';

// Đơn QR trả gói Business: xu vừa cộng được dùng để kích hoạt gói
on('credit.topupPaid', activatePaidPlan);

export { default as commerceAdminRouter } from './routes/commerce-admin.route.js';
export { default as promotionRouter } from './routes/promotion.route.js';
export { default as storeRouter } from './routes/store.route.js';
export { assertDraftQuota, draftQuota, storePackageForUser, storeUsage, utcMonthStart,
  withQuotaTransaction } from './services/quota.service.js';
export { createPromotion, findActivePackage, findActivePackagesOfKind, findListingPromotions, findPromotionKindsSince, findRunningPromotion,
  findRunningPromotionsOf } from './repositories/promotion.repository.js';
export { promotionEvent } from './services/promotion-events.js';
export { notifyEndedPromotions } from './services/promotion.service.js';
export { remindStorePlans, renewStorePlans } from './services/store.service.js';
export { loadPriceBook, type PriceBook } from './services/price-book.service.js';
export { assertProfessional, professionalConfig, professionalOf } from './services/professional.service.js';
