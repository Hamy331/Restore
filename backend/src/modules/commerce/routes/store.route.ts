import { Router } from 'express';
import { PERMISSION } from '../../../common/auth/permissions.js';
import { requirePermission } from '../../../middlewares/auth.middleware.js';
import { validate } from '../../../middlewares/validate.middleware.js';
import {
  idParams, professionalBody, professionalQuery, quoteQuery, renewalBody, storeOrderBody, subscribeBody,
} from '../commerce.validator.js';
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
 * Gói đang dùng, kỳ gói, % giảm người bán Professional, lượt đã dùng và còn lại, đơn đang chờ
 *
 * Trả về: { package, endsAt, periodMonths, businessDiscountPercent, pendingOrder, usage, remaining }
 */
storeRouter.get('/me', purchase, storeController.getMine);

/**
 * Báo giá mua / gia hạn / nâng cấp gói Business, trả bằng xu (1 xu = 1 đ). Giảm theo hạng người bán: Professional 7%, Đối tác 10%.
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
 * Trả gói Business bằng VietQR thay vì xu trong ví: tạo đơn nạp đúng số xu cần trả (1 xu = 1 đ, hết hạn sau 15 phút).
 * App hiện mã QR và hỏi GET /credits/topups/:id như nạp xu; SePay xác nhận thì xu được cộng rồi gói kích hoạt ngay.
 *
 * Body: như /subscribe (packageId, periodMonths?, autoRenew?)
 * Trả về: đơn nạp { id, code, amountVnd, credits, status, expiresAt, planPackageId, planPeriodMonths, payment: { vietQr } }
 * Lỗi: 409 PLAN_NOTHING_TO_PAY, 409 TOPUP_TOO_MANY_PENDING, 409 STORE_DOWNGRADE_NOT_ALLOWED
 */
storeRouter.post('/subscribe/qr', purchase, validate({ body: subscribeBody }), storeController.subscribeQr);

/**
 * Kỳ sau của gói đang dùng, có hiệu lực ngày hết hạn (job tự gia hạn trừ xu lúc đó)
 *
 * Body:
 *  - autoRenew: boolean - false: hết hạn về gói Miễn phí
 *  - packageId?: string - hẹn hạ / đổi sang gói này (bằng hoặc thấp hơn gói đang dùng); không gửi = gói đang dùng
 *  - periodMonths?: 1 | 12 - kỳ sau; không gửi = kỳ đang dùng
 *
 * Trả về: { autoRenew, renewsAt, packageId, planName, tier, periodMonths, priceCredits, changed }
 * Lỗi: 409 STORE_PLAN_NOT_ACTIVE, 409 STORE_UPGRADE_NOW (nâng gói thì mua ngay), 404 STORE_PACKAGE_NOT_FOUND,
 * 409 PLAN_PERIOD_UNAVAILABLE
 */
storeRouter.put('/me/renewal', purchase, validate({ body: renewalBody }), storeController.setRenewal);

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
 * Professional của tôi: status (NONE | ACTIVE | EXPIRED), active, endsAt, paidUntil, termsVersion (hợp đồng hiện hành),
 * config { monthlyPrice, minMonths, maxMonths, businessDiscountPercent }, quote { months, amount, startsAt, endsAt }, available
 */
storeRouter.get('/professional', purchase, storeController.getProfessional);

/**
 * Báo giá trả trước Professional
 *
 * Query:
 *  - months: number - tối thiểu ProfessionalConfig.minMonths
 *
 * Trả về: { months, amount (xu), startsAt (nối tiếp hạn đã trả), endsAt, available }
 * Lỗi: 400 INVALID_PROFESSIONAL_MONTHS { details: { minMonths, maxMonths } }
 */
storeRouter.get('/professional/quote', purchase, validate({ query: professionalQuery }), storeController.professionalQuote);

/**
 * Chuyển sang / gia hạn Professional bằng xu, có hiệu lực ngay (không dùng thử, không cần duyệt).
 *
 * Body:
 *  - months: number - tối thiểu ProfessionalConfig.minMonths
 *  - termsVersion: string - hợp đồng Professional hiện hành (GET /stores/professional trả termsVersion)
 *
 * Trả về: { orderId, months, amount, startsAt, endsAt }
 * Lỗi: 409 NOT_ENOUGH_CREDITS, 400 INVALID_PROFESSIONAL_MONTHS | TERMS_NOT_ACCEPTED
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
