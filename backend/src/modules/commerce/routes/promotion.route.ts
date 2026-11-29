import { Router } from 'express';
import { PERMISSION } from '../../../common/auth/permissions.js';
import { requirePermission } from '../../../middlewares/auth.middleware.js';
import { validate } from '../../../middlewares/validate.middleware.js';
import { idParams, promotionPackageBody } from '../commerce.validator.js';
import * as promotionController from '../controllers/promotion.controller.js';

/** Gói đẩy tin và lịch sử quảng bá, gắn tại /api/v1/promotions */
const promotionRouter = Router();
const purchase = requirePermission(PERMISSION.PROMOTION_PURCHASE);
const manage = requirePermission(PERMISSION.PROMOTION_MANAGE);

/**
 * Toàn bộ gói đẩy tin (kể cả đã ngừng bán)
 */
promotionRouter.get('/packages', promotionController.listPackages);

/**
 * Tạo gói đẩy tin, ghi AdminAudit
 *
 * Body:
 *  - name: string (3-80)
 *  - kind: 'BUMP' | 'FEATURED'
 *  - durationDays: number (1-30)
 *  - priority: number - BUMP là 0, FEATURED 1-10
 *  - price: string - giá VND
 *  - active: boolean
 */
promotionRouter.post('/packages', manage, validate({ body: promotionPackageBody }), promotionController.createPackage);

/**
 * Sửa gói đẩy tin; gói đã có giao dịch chỉ đổi được tên, giá và trạng thái bán. Ghi AdminAudit
 *
 * Path params:
 *  - id: string - mã gói
 *
 * Body: như khi tạo
 */
promotionRouter.put('/packages/:id', manage, validate({ params: idParams, body: promotionPackageBody }), promotionController.updatePackage);

/**
 * 50 lượt đẩy tin gần nhất của tôi
 */
promotionRouter.get('/my', purchase, promotionController.listMine);

export default promotionRouter;
