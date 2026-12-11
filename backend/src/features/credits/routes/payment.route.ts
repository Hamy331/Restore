import { Router } from 'express';
import * as creditController from '../controllers/credit.controller.js';

/** Cổng thanh toán VNPAY gọi về (không cần đăng nhập, xác thực bằng chữ ký vnp_SecureHash). Gắn tại /api/v1/payments */
const paymentRouter = Router();

/**
 * IPN: VNPAY báo kết quả thanh toán (GET, tham số vnp_*). Điền URL này ở trang quản lý merchant của VNPAY.
 * Trả về: 200 { RspCode, Message } theo bảng mã VNPAY (00, 01, 02, 04, 97, 99)
 */
paymentRouter.get('/vnpay/ipn', creditController.vnpayIpn);

/**
 * Return URL (VNPAY_RETURN_URL): trình duyệt người mua quay về sau khi trả; trang HTML mở lại app
 * qua deep link VNPAY_APP_RETURN_URL?orderId=&result=success|failed|unknown&code=. Không cộng xu ở đây.
 */
paymentRouter.get('/vnpay/return', creditController.vnpayReturn);

/** Return URL của đơn mở từ trình duyệt (client: web): chuyển 302 về VNPAY_WEB_RETURN_URL?order=<id>. Không cộng xu ở đây. */
paymentRouter.get('/vnpay/return/web', creditController.vnpayReturnWeb);

export default paymentRouter;
