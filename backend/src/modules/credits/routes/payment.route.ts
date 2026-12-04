import { Router } from 'express';
import * as creditController from '../controllers/credit.controller.js';

/** Webhook thanh toán (không cần đăng nhập). Gắn tại /api/v1/payments */
const paymentRouter = Router();

/**
 * Webhook SePay: tiền vào tài khoản nhận VietQR. Header "Authorization: Apikey <SEPAY_WEBHOOK_API_KEY>".
 * Trả 200 + { success: true } khi đã ghi nhận (kể cả chuyển khoản không phải nạp xu).
 */
paymentRouter.post('/sepay/webhook', creditController.sepayWebhook);

export default paymentRouter;
