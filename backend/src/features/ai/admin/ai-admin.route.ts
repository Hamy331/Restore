import { Router } from 'express';
import { PERMISSION } from '../../../common/auth/permissions.js';
import { authorizePermission } from '../../../middlewares/auth.middleware.js';
import { validate } from '../../../middlewares/validate.middleware.js';
import * as aiAdminController from './ai-admin.controller.js';
import { aiConfigBody, aiOverridesQuery, aiSummaryQuery } from './ai-admin.validator.js';

/** Trang AI của admin, gắn tại /api/v1/admin (adminRouter đã xác thực token). Cần quyền ai:manage. */
export const aiAdminRouter = Router();
const manageAi = authorizePermission(PERMISSION.AI_MANAGE);

/**
 * Chi phí và hiệu quả AI. Query range=1d|7d|30d (mặc định 7d).
 *
 * Trả về: { range, since, bucket: hour | day, usdToVnd,
 *   totals { calls, tokens, costVnd, errors, errorRate, errorsByStatus [{ status, count }] },
 *   series [{ at, feature, calls, costVnd }], features [{ feature, calls, tokens, costVnd, errors, latencyMs }],
 *   compose { suggestions, matched, applied, appliedRate, mismatch, mismatchRate, prohibited, prohibitedRate, avgFilledFields },
 *   review { verdicts { OK, SUSPECT, MISMATCH, UNKNOWN }, autoApproved, autoRefused, checked, overrides, overrideRate },
 *   assisted { listings, totalListings, withAi { approved, decided, approvalRate }, withoutAi { ... } },
 *   topUsers [{ id, fullName, email, calls, tokens, costVnd, limited }], unpricedModels [] }
 * Tỉ lệ (%) là null khi chưa có mẫu.
 */
aiAdminRouter.get('/ai/summary', manageAi, validate({ query: aiSummaryQuery }), aiAdminController.summary);

/**
 * Lần admin quyết định ngược AI (AI nói OK mà admin từ chối / gỡ tin, AI nghi hàng cấm mà admin vẫn duyệt).
 * Query range, page. Trả về: { items, total, page }
 */
aiAdminRouter.get('/ai/review-overrides', manageAi, validate({ query: aiOverridesQuery }), aiAdminController.overrides);

/** Cấu hình AI: công tắc, tỉ giá, bảng giá, model đã gọi trong 30 ngày */
aiAdminRouter.get('/ai/config', manageAi, aiAdminController.getConfig);

/** Lưu cấu hình AI (ghi nhật ký quản trị, AI_CONFIG); trả về cấu hình mới như GET */
aiAdminRouter.put('/ai/config', manageAi, validate({ body: aiConfigBody }), aiAdminController.updateConfig);
