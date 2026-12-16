import { Router } from 'express';
import { PERMISSION } from '../../../common/auth/permissions.js';
import { authorizePermission } from '../../../middlewares/auth.middleware.js';
import * as dashboardController from '../controllers/dashboard.controller.js';

/** Tổng quan quản trị, gắn tại /api/v1/admin */
const dashboardRouter = Router();

/**
 * Tổng quan
 *
 * Trả về: { pendingListings, pendingEdits (bản sửa tin chờ duyệt), openReports, activeUsers, activeListings, pendingStores, pendingPartners (hồ sơ Đối tác chờ duyệt),
 *           autoRefused (tin / bản sửa hệ thống tự từ chối hoặc yêu cầu sửa trong 30 ngày),
 *           logs: AdminAudit[10] }
 */
dashboardRouter.get('/dashboard', authorizePermission(PERMISSION.ADMIN_ACCESS), dashboardController.getOverview);

dashboardRouter.get('/dashboard/insights', authorizePermission(PERMISSION.ADMIN_ACCESS), dashboardController.insights);

/**
 * Số việc đang chờ cho menu quản trị (số đỏ cạnh từng mục)
 *
 * Trả về: { listings (tin + bản sửa chờ duyệt), reports, tickets (chờ admin trả lời), partnerApplications, stores }
 */
dashboardRouter.get('/badges', authorizePermission(PERMISSION.ADMIN_ACCESS), dashboardController.badges);

export default dashboardRouter;
