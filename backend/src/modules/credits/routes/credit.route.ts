import { Router } from 'express';
import { PERMISSION } from '../../../common/auth/permissions.js';
import { requirePermission } from '../../../middlewares/auth.middleware.js';
import { validate } from '../../../middlewares/validate.middleware.js';
import * as creditController from '../controllers/credit.controller.js';
import { historyQuery, idParams, sandboxBody, topupBody } from '../credit.validator.js';

/** Xu ReStore (credit): ví, gói nạp, đơn nạp. Gắn tại /api/v1/credits */
const creditRouter = Router();
const buyer = requirePermission(PERMISSION.CREDIT_PURCHASE);

/**
 * Gói nạp đang bán, rẻ trước
 *
 * Trả về: [{ id, priceVnd, credits, bonusCredits, popular }]
 */
creditRouter.get('/packages', creditController.listPackages);

/**
 * Số dư ví
 *
 * Trả về: { available, paid, bonus, held, nextBonusExpiry }
 */
creditRouter.get('/wallet', buyer, creditController.getWallet);

/**
 * Xu tặng còn trong ví theo từng lần tặng, gần hết hạn trước (bấm "Xu tặng" ở ví)
 *
 * Trả về: [{ id, type: BONUS | REFUND, note, amount, grantedAt, expiresAt }]
 */
creditRouter.get('/bonus', buyer, creditController.getBonusBatches);

/**
 * Lịch sử xu, mới trước. Query: page, limit (≤50), type? topup | spend | refund
 */
creditRouter.get('/transactions', buyer, validate({ query: historyQuery }), creditController.listTransactions);

/**
 * Tạo đơn nạp PENDING (hết hạn sau 15 phút) kèm link thanh toán VNPAY
 *
 * Body:
 *  - packageId: string
 *  - method: VNPAY
 *
 * Trả về: 201 { id, code, status, amountVnd, credits, bonusCredits, expiresAt, payment: { sandbox, vnpay: { paymentUrl } | null } }
 * Lỗi: 409 TOPUP_TOO_MANY_PENDING, 503 PAYMENT_UNAVAILABLE (chưa cấu hình VNPAY)
 */
creditRouter.post('/topups', buyer, validate({ body: topupBody }), creditController.createTopup);

/**
 * Trạng thái đơn nạp của mình (app hỏi lại trong khi chờ VNPAY xác nhận). FAILED kèm providerResponseCode = lý do
 */
creditRouter.get('/topups/:id', buyer, validate({ params: idParams }), creditController.getTopup);

/**
 * Huỷ đơn chưa trả. Trả về { id, status: FAILED } khi đã huỷ.
 * Lỗi: 409 TOPUP_NOT_PENDING nếu đơn không còn chờ thanh toán.
 */
creditRouter.post('/topups/:id/cancel', buyer, validate({ params: idParams }), creditController.cancelTopup);

/**
 * Giả lập kết quả trả tiền. Chỉ có khi không phải production và PAYMENT_MODE="sandbox" được đặt rõ.
 *
 * Body:
 *  - result: success | fail
 */
creditRouter.post('/topups/:id/sandbox', buyer, validate({ params: idParams, body: sandboxBody }), creditController.simulateSandbox);

export default creditRouter;
