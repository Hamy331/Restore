import { Router } from 'express';
import * as creditController from '../controllers/credit.controller.js';

/** Cổng thanh toán gọi vào (không cần đăng nhập). Gắn tại /api/v1/payments */
const paymentRouter = Router();

/**
 * Callback ZaloPay: body { data, mac, type }. Chỉ cộng xu khi mac = HMAC-SHA256(key2, data) đúng.
 * Trả về { return_code, return_message } (1 = đã ghi nhận).
 */
paymentRouter.post('/zalopay/callback', creditController.zaloPayCallback);

/**
 * Trang khách được chuyển về sau khi trả trên ZaloPay. Kiểm checksum (key2) rồi hỏi ZaloPay
 * trạng thái đơn trước khi báo thành công.
 */
paymentRouter.get('/zalopay/return', creditController.zaloPayReturn);

/**
 * Webhook SePay: tiền vào tài khoản nhận VietQR. Header "Authorization: Apikey <SEPAY_WEBHOOK_API_KEY>".
 * Trả 200 + { success: true } khi đã ghi nhận (kể cả chuyển khoản không phải nạp xu).
 */
paymentRouter.post('/sepay/webhook', creditController.sepayWebhook);

export default paymentRouter;
