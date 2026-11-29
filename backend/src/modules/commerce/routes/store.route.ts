import { Router } from 'express';
import { PERMISSION } from '../../../common/auth/permissions.js';
import { requirePermission } from '../../../middlewares/auth.middleware.js';
import { validate } from '../../../middlewares/validate.middleware.js';
import { idParams, professionalBody, professionalQuery, quoteQuery, storeOrderBody, subscribeBody } from '../commerce.validator.js';
import * as storeController from '../controllers/store.controller.js';

/** Gói cửa hàng và đơn mua gói, gắn tại /api/v1/stores */
const storeRouter = Router();
const purchase = requirePermission(PERMISSION.STORE_PURCHASE);
const manageOrders = requirePermission(PERMISSION.STORE_ORDER_MANAGE);

/**
 * Toàn bộ danh mục (kể cả đã tắt), để chọn danh mục cửa hàng
 */
storeRouter.get('/categories', storeController.listCategories);

/**
 * Gói Business đang bán (Basic, Growing, Pro), ưu tiên thấp trước; kèm priceCredits (tháng) và yearlyPriceCredits (năm)
 * Query includeFree=true: kèm cấu hình gói Miễn phí để so sánh quyền lợi.
 */
storeRouter.get('/packages', storeController.listPackages);

/**
 * Gói đang dùng, kỳ gói, % giảm Shop Professional, lượt đã dùng và còn lại, đơn đang chờ
 *
 * Trả về: { package, category (gói cũ), endsAt, periodMonths, businessDiscountPercent, pendingOrder, usage, remaining }
 */
storeRouter.get('/me', purchase, storeController.getMine);

/**
 * Báo giá mua / gia hạn / nâng cấp gói Business, trả bằng xu (1 xu = 1.000 đ). Shop Professional được giảm theo cấu hình.
 *
 * Query:
 *  - packageId: string - gói Basic, Growing hoặc Pro
 *  - periodMonths?: 1 | 12 - kỳ tháng (mặc định) hoặc năm
 *
 * Trả về: { packageId, mode: NEW | RENEW | UPGRADE, price, credit (phần còn lại của gói cũ), amount, periodMonths,
 *   discountPercent, endsAt, available }
 * Lỗi: 409 STORE_DOWNGRADE_NOT_ALLOWED { details: { endsAt } } khi hạ gói lúc gói cao hơn còn hạn, 400 INVALID_PLAN_PERIOD
 */
storeRouter.get('/quote', purchase, validate({ query: quoteQuery }), storeController.quote);

/**
 * Mua / gia hạn / nâng cấp gói Business bằng xu, có hiệu lực ngay (không cần admin duyệt). Gói áp dụng cho mọi ngành.
 *
 * Body:
 *  - packageId: string - gói Basic, Growing hoặc Pro
 *  - periodMonths?: 1 | 12 - kỳ tháng (mặc định) hoặc năm
 *
 * Trả về: { packageId, mode, price, credit, amount, periodMonths, discountPercent, endsAt, subscription }
 * Lỗi: 409 NOT_ENOUGH_CREDITS { details: { required, available, missing } }, 409 STORE_DOWNGRADE_NOT_ALLOWED
 */
storeRouter.post('/subscribe', purchase, validate({ body: subscribeBody }), storeController.subscribe);

/**
 * Đặt mua gói Business chờ admin đối soát; mỗi người chỉ có một đơn chờ
 *
 * Body:
 *  - packageId: string
 *  - periodMonths?: 1 | 12
 *
 * Trả về: 201 StoreOrder (kèm package)
 */
storeRouter.post('/orders', purchase, validate({ body: storeOrderBody }), storeController.createOrder);

/**
 * Shop Professional của tôi: status (NONE | TRIAL | PAID | EXPIRED), active, endsAt, trialEndsAt, paidUntil, shopApproved,
 * config { monthlyPrice, minMonths, maxMonths, trialDays, businessDiscountPercent }, quote { months, amount, startsAt, endsAt }, available
 */
storeRouter.get('/professional', purchase, storeController.getProfessional);

/**
 * Báo giá trả trước Shop Professional
 *
 * Query:
 *  - months: number - tối thiểu ProfessionalConfig.minMonths
 *
 * Trả về: { months, amount (xu), startsAt (nối tiếp hạn dùng thử / hạn đã trả), endsAt, available }
 * Lỗi: 400 INVALID_PROFESSIONAL_MONTHS { details: { minMonths, maxMonths } }
 */
storeRouter.get('/professional/quote', purchase, validate({ query: professionalQuery }), storeController.professionalQuote);

/**
 * Trả trước Shop Professional bằng xu, có hiệu lực ngay. Cần hồ sơ cửa hàng đã duyệt.
 *
 * Body:
 *  - months: number - tối thiểu ProfessionalConfig.minMonths
 *
 * Trả về: { orderId, months, amount, startsAt, endsAt }
 * Lỗi: 409 SHOP_NOT_APPROVED | NOT_ENOUGH_CREDITS, 400 INVALID_PROFESSIONAL_MONTHS
 */
storeRouter.post('/professional/subscribe', purchase, validate({ body: professionalBody }), storeController.subscribeProfessional);

/**
 * Tối đa 100 đơn đang chờ, cũ trước
 */
storeRouter.get('/admin/orders', manageOrders, storeController.listPendingOrders);

/**
 * Xác nhận đơn: kích hoạt gói 30 ngày (mua lại đúng gói thì cộng dồn), ghi AdminAudit
 *
 * Path params:
 *  - id: string - mã đơn
 *
 * Body:
 *  - reason?: string (5-300) - mặc định "Đã đối soát thanh toán"
 *
 * Trả về: { orderId, subscription }
 */
storeRouter.post('/admin/orders/:id/confirm', manageOrders, validate({ params: idParams }), storeController.confirmOrder);

/**
 * Từ chối đơn, ghi AdminAudit. Trả { success: true }
 *
 * Path params:
 *  - id: string - mã đơn
 *
 * Body:
 *  - reason?: string (5-300)
 */
storeRouter.post('/admin/orders/:id/reject', manageOrders, validate({ params: idParams }), storeController.rejectOrder);

export default storeRouter;
