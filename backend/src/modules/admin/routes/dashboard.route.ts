import { Router } from 'express';
import { PERMISSION } from '../../../common/auth/permissions.js';
import { authorizePermission } from '../../../middlewares/auth.middleware.js';
import * as dashboardController from '../controllers/dashboard.controller.js';

/** Tổng quan quản trị, gắn tại /api/v1/admin */
const dashboardRouter = Router();

/**
 * Tổng quan
 *
 * Trả về: { pendingListings, pendingEdits (bản sửa tin chờ duyệt), openReports, activeUsers, activeListings, pendingStores, pendingPartners (hồ sơ Đối tác chờ duyệt), pendingPosters (poster Đối tác chờ duyệt),
 *           logs: AdminAudit[10] }
 */
dashboardRouter.get('/dashboard', authorizePermission(PERMISSION.ADMIN_ACCESS), dashboardController.getOverview);

dashboardRouter.get('/dashboard/insights', authorizePermission(PERMISSION.ADMIN_ACCESS), dashboardController.insights);

export default dashboardRouter;
