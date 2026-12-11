import { Router } from 'express';
import { PERMISSION } from '../../../common/auth/permissions.js';
import { authorizePermission, optionalAuth, requirePermission, verifyToken } from '../../../middlewares/auth.middleware.js';
import { requireJson } from '../../../middlewares/require-json.middleware.js';
import { validate } from '../../../middlewares/validate.middleware.js';
import * as controller from '../controllers/partner.controller.js';
import {
  adminApplicationQuery, applicationRejectBody, partnerApplicationBody, partnerIdParams, partnerPolicyBody,
} from '../partner.validator.js';

/**
 * /api/v1/partners: Đối Tác RoundStore. Không có trang shop riêng: Đối tác là người bán Professional có hồ sơ giấy phép
 * kinh doanh đã duyệt; trang của Đối tác là trang cá nhân (/users/:id). Xem công khai; có token thì tính isFollowing, isFavorite.
 */
export const partnerRouter = Router();
const manageOwn = requirePermission(PERMISSION.LISTING_MANAGE_OWN);

/**
 * Trang Đối Tác RoundStore. Trả về: { stats { partnerCount, listingCount }, categories,
 *   famousPartners, newPartners: [thẻ Đối tác], newReleases: [tin + partner], showcases: [{ partner, listings }] }
 * Thẻ Đối tác: { id, fullName, username, avatarUrl, coverUrl, ratingAverage, ratingCount, followerCount, listingCount,
 *   isFollowing, isProfessional, isPartner, partnerPolicy { warrantyMonths, returnDays }, partnerSince }
 */
partnerRouter.get('/overview', optionalAuth, controller.overview);

/** Đối tác mình đang theo dõi: [thẻ Đối tác + followedAt + newListingCount (tin đăng 7 ngày qua)]. Query page, limit (≤ 50) */
partnerRouter.get('/following', verifyToken, controller.followed);

/** Tin mới nhất của các Đối tác mình đang theo dõi (thẻ tin như trang chủ). Query page, limit */
partnerRouter.get('/following/listings', verifyToken, controller.followedListings);

/**
 * Gợi ý Đối tác để theo dõi: chưa theo dõi, không phải mình. Bán danh mục mình quan tâm xếp trước, rồi nhiều người theo dõi.
 * [thẻ Đối tác + reason (MATCHES_INTEREST | POPULAR) + previews (≤ 3 thẻ tin)]. Query limit (≤ 20, mặc định 10)
 */
partnerRouter.get('/following/suggestions', verifyToken, controller.suggestions);

/**
 * Đối tác RoundStore của tôi: { state (NONE | PENDING | APPROVED | SUSPENDED | REJECTED | EXPIRED), graceEndsAt,
 *   professional { status, active, endsAt }, termsVersion, policyOptions { warrantyMinMonths, warrantyMaxMonths, returnDays },
 *   application | null, canApply }
 * SUSPENDED: Professional hết hạn, gia hạn trước graceEndsAt thì nhãn Đối tác hiện lại; EXPIRED: phải gửi lại hồ sơ.
 */
partnerRouter.get('/me', manageOwn, controller.mine);

/**
 * Gửi hồ sơ Đối tác (người bán Professional còn hạn). Body: businessName, taxCode (10 số, chi nhánh thêm -001),
 * documentUrls (1-3 ảnh qua /media/images?purpose=verification), warrantyMonths (≥ 3), returnDays (7 | 15 | 30),
 * termsVersion (cam kết Đối tác hiện hành). Trả về như GET /partners/me.
 * Lỗi 403 PROFESSIONAL_REQUIRED, 409 PARTNER_PENDING | PARTNER_ALREADY, 400 INVALID_IMAGE_URL
 */
partnerRouter.post('/me/application', manageOwn, requireJson, validate({ body: partnerApplicationBody }), controller.apply);

/** Sửa chính sách bảo hành / đổi trả. Body: warrantyMonths (≥ 3), returnDays (7 | 15 | 30). Lỗi 409 PARTNER_REQUIRED */
partnerRouter.patch('/me/policy', manageOwn, requireJson, validate({ body: partnerPolicyBody }), controller.updatePolicy);

/** Duyệt hồ sơ Đối tác, gắn tại /api/v1/admin (adminRouter đã xác thực token) */
export const partnerAdminRouter = Router();
const moderate = authorizePermission(PERMISSION.LISTING_MODERATE);

/**
 * Hồ sơ Đối tác. Query: status? = PENDING (mặc định, gửi lâu nhất trước) | APPROVED | REJECTED | EXPIRED | ALL.
 * Trả về: { pendingCount, items: [{ id, status, state, businessName, taxCode, documentUrls (ảnh khu riêng, cần token),
 *   warrantyMonths, returnDays, termsVersion, submittedAt, reviewedAt, rejectNote, approvedAt,
 *   user { id, email, fullName, username, avatarUrl, phone, phoneVerified, status, professionalUntil } }] }
 */
partnerAdminRouter.get('/partner-applications', moderate, validate({ query: adminApplicationQuery }), controller.adminApplications);

/** Duyệt hồ sơ: người bán thành Đối tác (nhãn, chính sách, Đối Tác RoundStore). Lỗi 404 PARTNER_NOT_FOUND, 409 PARTNER_NOT_PENDING */
partnerAdminRouter.post('/partner-applications/:id/approve', moderate, validate({ params: partnerIdParams }), controller.approveApplication);

/** Từ chối hồ sơ. Body: note (1-300). Người bán sửa rồi gửi lại */
partnerAdminRouter.post('/partner-applications/:id/reject', moderate, requireJson,
  validate({ params: partnerIdParams, body: applicationRejectBody }), controller.rejectApplication);

/** Thu hồi tư cách Đối tác đã duyệt (vi phạm cam kết). Body: note (1-300). Lỗi 409 PARTNER_NOT_APPROVED */
partnerAdminRouter.post('/partner-applications/:id/revoke', moderate, requireJson,
  validate({ params: partnerIdParams, body: applicationRejectBody }), controller.revokePartner);
