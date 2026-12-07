import { Router } from 'express';
import { PERMISSION } from '../../../common/auth/permissions.js';
import { authorizePermission } from '../../../middlewares/auth.middleware.js';
import { validate } from '../../../middlewares/validate.middleware.js';
import { adminOrderQuery, idParams, storePackageBody } from '../commerce.validator.js';
import {
  pricingCategoryBody, professionalConfigBody, quotaGroupCreateBody, quotaGroupUpdateBody, servicePricesBody,
} from '../pricing-admin.validator.js';
import * as pricingController from '../controllers/pricing-admin.controller.js';
import * as storeController from '../controllers/store.controller.js';

/** Quản trị gói cửa hàng và đơn, gắn tại /api/v1/admin (adminRouter đã xác thực token) */
const commerceAdminRouter = Router();
const manageStores = authorizePermission(PERMISSION.STORE_ORDER_MANAGE);

/**
 * Mọi gói cửa hàng (kể cả PERSONAL), ưu tiên thấp trước
 */
commerceAdminRouter.get('/store-packages', manageStores, storeController.listAllPackages);

/**
 * Đơn mua gói cửa hàng, mới trước, 25 đơn mỗi trang
 *
 * Query params:
 *  - page?: number (mặc định 1)
 *  - status?: 'PENDING' | 'CONFIRMED' | 'REJECTED'
 *
 * Trả về: { items: [StoreOrder kèm user, package, category], total, page }
 */
commerceAdminRouter.get('/store-orders', manageStores, validate({ query: adminOrderQuery }), storeController.listOrders);

/**
 * Sửa gói Business, ghi AdminAudit. Gói Miễn phí (PERSONAL) phải giá 0, priorityLevel 0, luôn bật.
 * Gói trả phí: giá tháng > 0, giá năm không vượt 12 lần giá tháng.
 *
 * Path params:
 *  - id: string - mã gói
 *
 * Body (trường có dấu ? không gửi thì giữ nguyên):
 *  - name: string (3-80)
 *  - monthlyPrice: string - số nguyên VND, tối đa 12 chữ số
 *  - yearlyPrice?: string - giá gói năm (12 tháng), VND
 *  - quotaMultiplierPercent?: number (0-1000) - hệ số lượt đăng, 150 = ×1,5
 *  - draftLimit?: number (1-1000) - số tin nháp giữ cùng lúc
 *  - priorityLevel: number (0-10)
 *  - serviceDiscountPercent?: number (0-100) - % giảm mua thêm lượt đăng, đẩy tin, thêm 15 / 30 ngày hiển thị, Spotlight
 *  - displayDays?: number (1-365) - thời hạn hiển thị ban đầu của tin (ngày), mọi chuyên mục
 *  - active?: boolean - đang bán
 *
 * Trả về: StorePackage sau khi sửa. Lỗi 400 INVALID_PERSONAL_PACKAGE | INVALID_PACKAGE_PRICE
 */
commerceAdminRouter.put('/store-packages/:id', manageStores, validate({ params: idParams, body: storePackageBody }), storeController.updatePackage);

/**
 * Cấu hình Professional: { id, monthlyPrice, minMonths, businessDiscountPercent, partnerBusinessDiscountPercent, posterActiveLimit, posterMonthlyLimit, posterHomeSlots, posterPrice3d, posterPrice7d, posterPrice14d, updatedAt }
 */
commerceAdminRouter.get('/professional-config', manageStores, pricingController.getProfessionalConfig);

/**
 * Sửa cấu hình Professional, ghi AdminAudit. Giá và thời hạn áp dụng cho lần mua mới; hạn mức và giá poster áp dụng cho lần gửi tiếp theo.
 *
 * Body:
 *  - monthlyPrice: string - VND mỗi tháng
 *  - minMonths: number (1-12) - số tháng trả trước tối thiểu (tối đa luôn 12)
 *  - businessDiscountPercent: number (0-100) - % giảm khi người bán Professional mua gói Business
 *  - partnerBusinessDiscountPercent?: number (0-100) - % giảm khi Đối tác (hồ sơ đã duyệt) mua gói Business
 *  - posterActiveLimit?: number (0-2) - poster cùng lúc mỗi Đối tác, 0 = tắt gửi
 *  - posterMonthlyLimit?: number (0-4) - poster gửi mỗi tháng mỗi Đối tác, 0 = tắt gửi
 *  - posterHomeSlots?: number (0-5) - poster Đối tác chạy cùng lúc ở banner trang chủ, 0 = tắt nhận poster mới
 *  - posterPrice3d?, posterPrice7d?, posterPrice14d?: number (xu, 1 xu = 1 đ) - giá gói poster 3 / 7 / 14 ngày
 */
commerceAdminRouter.put('/professional-config', manageStores, validate({ body: professionalConfigBody }), pricingController.updateProfessionalConfig);

/**
 * Bảng giá dịch vụ và chuyên mục:
 * { groups [{ id, name, sortOrder }], prices [{ service, pricingGroupId, price, active, updatedAt }],
 *   categories [{ id, name, active, pricingGroupId }] }
 */
commerceAdminRouter.get('/pricing', manageStores, pricingController.getPricing);

/**
 * Sửa nhiều giá dịch vụ một lần, ghi AdminAudit. Chỉ áp dụng cho giao dịch mới.
 *
 * Body: { prices: [{ service: ServiceCode, pricingGroupId, price: string (VND), active: boolean }] } (1-200 dòng)
 * Trả về: các dòng giá sau khi sửa. Lỗi 400 PRICING_GROUP_NOT_FOUND
 */
commerceAdminRouter.put('/service-prices', manageStores, validate({ body: servicePricesBody }), pricingController.updateServicePrices);

/**
 * Đổi nhóm ngành tính giá của chuyên mục, ghi AdminAudit. Thời hạn hiển thị theo gói Business (StorePackage.displayDays).
 *
 * Body: { pricingGroupId } (displayDays / maxDisplayDays của bản admin cũ được bỏ qua)
 * Lỗi 404 CATEGORY_NOT_FOUND, 400 PRICING_GROUP_NOT_FOUND
 */
commerceAdminRouter.put('/pricing-categories/:id', manageStores, validate({ params: idParams, body: pricingCategoryBody }),
  pricingController.updatePricingCategory);

/**
 * Nhóm hạn mức đăng tin: { groups [{ id, name, baseLimit, cycleMonths, sortOrder, members }],
 *   subcategories [{ id, name, categoryId, categoryName, active }], unassigned [subcategoryId chưa thuộc nhóm nào] }
 */
commerceAdminRouter.get('/quota-groups', manageStores, pricingController.getQuotaGroups);

/**
 * Tạo nhóm hạn mức, ghi AdminAudit
 *
 * Body: { id (chữ thường, số, gạch ngang), name, baseLimit (0-10000, hạn mức gói Miễn phí), cycleMonths: 1 | 3,
 *   sortOrder?, members: [{ subcategoryId, attributeKey?, attributeValue? }] }
 * Lỗi 409 QUOTA_GROUP_EXISTS | QUOTA_MEMBER_TAKEN { details: { taken } }, 400 SUBCATEGORY_NOT_FOUND
 */
commerceAdminRouter.post('/quota-groups', manageStores, validate({ body: quotaGroupCreateBody }), pricingController.createQuotaGroup);

/**
 * Sửa nhóm hạn mức, thay toàn bộ danh mục con, ghi AdminAudit. Body như khi tạo, không có id.
 * Lỗi 404 QUOTA_GROUP_NOT_FOUND, 409 QUOTA_MEMBER_TAKEN, 400 SUBCATEGORY_NOT_FOUND
 */
commerceAdminRouter.put('/quota-groups/:id', manageStores, validate({ params: idParams, body: quotaGroupUpdateBody }),
  pricingController.updateQuotaGroup);

/**
 * Xoá nhóm hạn mức, ghi AdminAudit. Danh mục con của nhóm không còn giới hạn cho tới khi được gán nhóm khác.
 */
commerceAdminRouter.delete('/quota-groups/:id', manageStores, validate({ params: idParams }), pricingController.deleteQuotaGroup);

export default commerceAdminRouter;
