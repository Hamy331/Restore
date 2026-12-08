import { Router } from 'express';
import { PERMISSION } from '../../../common/auth/permissions.js';
import { optionalAuth, requirePermission } from '../../../middlewares/auth.middleware.js';
import { validate } from '../../../middlewares/validate.middleware.js';
import * as listingController from '../controllers/listing.controller.js';
import { notifyViewers, watchListing } from '../services/listing.events.js';
import { autoExtendBody, boostBody, createListingBody, extendBody, featureBody, insightsQuery, listingIdParams, listingShortIdParams, listingViewQuery, mineQuery, statusBody } from '../listing.validator.js';

/** Tin đăng của chủ tin và chi tiết tin công khai, gắn tại /api/v1/listings (mount sau cùng vì có GET /:id) */
const listingRouter = Router();
const manageOwn = requirePermission(PERMISSION.LISTING_MANAGE_OWN);

/**
 * Đăng tin mới, tin vào hàng chờ duyệt (PENDING). Trừ lượt đăng trong ngày theo gói cửa hàng
 *
 * Body: title (5-70), description (10-1500), price (chuỗi số VND), condition, categoryId,
 *       isNegotiable? (bỏ qua: tin có bán luôn cho trả giá), allowSale?, allowExchange?, exchangeWish?, sellerType?, location, attributes?,
 *       payWithCredits? (true = đồng ý trả xu khi hết suất miễn phí),
 *       allowDuplicate? (true = vẫn đăng mới dù có tin giống vậy đã ẩn / hết hạn),
 *       acceptFlags? (true = vẫn gửi duyệt dù nội dung bị gắn cờ),
 *
 * Trả về: 201 Listing (đủ địa chỉ)
 * Lỗi: 409 POSTING_LIMIT_REACHED { details: { categoryId, blockedBy, extraCredits, available, ... } },
 *      409 NOT_ENOUGH_CREDITS { details: { required, available, missing } },
 *      409 DUPLICATE_LISTING { details: { listingId } } (trùng tin đang hiển thị / chờ duyệt),
 *      409 DUPLICATE_INACTIVE { details: { listingId, expired } } (trùng tin đã ẩn / hết hạn),
 *      409 CONTENT_FLAGGED { details: { flags: [{ code: CONTACT | LINK | BANNED, match }] } } (có SĐT, link, từ ngữ hàng cấm;
 *        gửi lại với acceptFlags: true để vẫn gửi duyệt, cũng áp cho PUT /:id và đăng nháp),
 */
listingRouter.post('/', manageOwn, validate({ body: createListingBody }), listingController.create);

/**
 * Hạn mức đăng tin của tôi theo nhóm mặt hàng: hạn mức gốc × hệ số gói Business, cấp lại mỗi kỳ (tháng hoặc quý,
 * giờ Việt Nam); hết lượt thì đăng thêm bằng xu theo giá nhóm ngành
 *
 * Trả về: { accountType: personal | business, tier, quotaMultiplierPercent, displayDays, recentWindowDays, defaultLimit,
 *   businessLimit, total: { used, limit }, daily: { used, limit: null (không giới hạn tin mỗi ngày) }, wallet: { available },
 *   boost: { freePerMonth: 0, freeLeft: 0, discountPercent },
 *   display: { displayDays (thời hạn ban đầu theo gói), packs [{ days: 15 | 30, vnd, credits, discountPercent }], extendDiscountPercent, ... },
 *   categories: [{ categoryId, used, limit, groupIds, extraCredits, extendCredits (30 ngày), displayDays, maxDisplayDays (= displayDays),
 *     dayPackCredits, dayPacks [{ days: 15 | 30, vnd, credits, discountPercent }], boostCredits, freeAvailable, blockedBy }]
 *     (tổng các nhóm của chuyên mục, dạng cũ),
 *   groups: [{ groupId, name, cycleMonths, used, limit, cycleStartsAt, cycleEndsAt, freeAvailable, categoryId,
 *     extraCredits, members: [{ subcategoryId, attributeKey, attributeValue }] }] }
 */
listingRouter.get('/posting-quota', manageOwn, listingController.postingQuota);

/**
 * Trang Boost của tôi: tin đang hiển thị (sắp hết hạn trước, tối đa 100) kèm quảng bá đang chạy
 *
 * Trả về: { available, discountPercent, boost: { freeLeft, freePerMonth }, thisMonth: { boosts, features },
 *   items: [{ id, title, price, image, categoryId, viewCount, expiresAt, boostCredits,
 *     bumpUntil, featuredUntil }] }
 */
listingRouter.get('/promotions', manageOwn, listingController.promotionHub);

/**
 * Thống kê của người bán trong 7 hoặc 30 ngày gần nhất (giờ Việt Nam, gồm hôm nay)
 *
 * Query: days = 7 | 30 (mặc định 7)
 * Trả về: { days, from, to,
 *   totals: { views, viewsPrev, saves, savesPrev, chats, chatsPrev },
 *   listings: { active, pending, hidden, sold, expiringSoon },
 *   promotions: { boosts, features },
 *   daily: [{ date, views, saves }],
 *   top: [{ id, title, price, image, views, saves, totalViews, expiresAt, bumpUntil, featuredUntil }] }
 * Lỗi 400: INVALID_QUERY
 */
listingRouter.get('/insights', manageOwn, validate({ query: insightsQuery }), listingController.insights);

/**
 * Tin của tôi, mới tạo trước (status=DRAFT: vừa sửa trước)
 *
 * Query params:
 *  - page?: number (mặc định 1)
 *  - pageSize?: number (1-100, mặc định 20)
 *  - status?: ListingStatus
 *
 * Trả về: Listing[] + pagination { page, pageSize, totalItems, totalPages }
 */
listingRouter.get('/mine', manageOwn, validate({ query: mineQuery }), listingController.listMine);

/**
 * Một tin của tôi, mọi trạng thái
 *
 * Path params:
 *  - id: string - mã tin
 */
listingRouter.get('/mine/:id', manageOwn, validate({ params: listingIdParams }), listingController.getMine);

/**
 * Sửa tin đang hiển thị, đã ẩn, chờ duyệt hoặc bị từ chối
 *
 * - Tin đã duyệt (AVAILABLE / HIDDEN): lưu thành bản sửa chờ duyệt, tin vẫn hiện bản cũ tới khi được duyệt
 *   (từ chối thì giữ bản cũ). Trả về tin kèm pendingEdit { status: PENDING, ... }. Không đổi được chuyên mục
 *   (409 CATEGORY_LOCKED); thời gian hiển thị, xu đã trả, đẩy tin, Hot sale, ưu đãi giữ nguyên.
 *   Đổi ảnh sau đó qua /:id/images cũng áp vào bản sửa. Sửa tiếp khi đang chờ thì thay bản sửa cũ.
 * - Tin chưa duyệt (PENDING / REJECTED): sửa thẳng, tin quay lại chờ duyệt.
 *
 * Path params:
 *  - id: string - mã tin
 *
 * Body: như khi đăng tin (displayDays / startsAt bỏ qua)
 * Lỗi 409: LISTING_NOT_EDITABLE, CATEGORY_LOCKED
 */
listingRouter.put('/:id', manageOwn, validate({ params: listingIdParams, body: createListingBody }), notifyViewers, listingController.update);

/**
 * Bỏ bản sửa đang chờ duyệt hoặc bị từ chối của tin đã duyệt; tin giữ nguyên bản đang hiển thị
 *
 * Trả về: Listing (không còn pendingEdit)
 * Lỗi 404: EDIT_NOT_FOUND
 */
listingRouter.delete('/:id/edit', manageOwn, validate({ params: listingIdParams }), notifyViewers, listingController.discardEdit);

/**
 * Xóa tin đã đăng (đang hiển thị, đã ẩn, đã bán / trao đổi, bị từ chối). Tin chuyển sang DELETED: không còn ở
 * Quản lý tin, trang chi tiết báo tin không còn hiển thị; chat và lịch sử xu giữ nguyên. Nháp: DELETE /drafts/:id.
 *
 * Path params:
 *  - id: string - mã tin
 *
 * Trả về: 204
 * Lỗi 404: LISTING_NOT_FOUND · 409: LISTING_NOT_DELETABLE (chờ duyệt / đang giữ chỗ), LISTING_CHANGED
 */
listingRouter.delete('/:id', manageOwn, validate({ params: listingIdParams }), notifyViewers, listingController.remove);

/**
 * Đổi trạng thái tin: AVAILABLE ↔ HIDDEN, hoặc SOLD / EXCHANGED (không mở lại được)
 * Hiện lại tin đã hết hạn (expiresAt đã qua) = kích hoạt lại: tính như đăng mới, hiển thị thêm một kỳ.
 *
 * Path params:
 *  - id: string - mã tin
 *
 * Body:
 *  - status: 'AVAILABLE' | 'HIDDEN' | 'SOLD' | 'EXCHANGED'
 *  - payWithCredits?: boolean - đồng ý trả xu khi hiện lại / kích hoạt lại mà hết suất miễn phí
 *
 * Lỗi 409: POSTING_LIMIT_REACHED (hết suất, kèm giá xu), NOT_ENOUGH_CREDITS
 */
listingRouter.patch('/:id/status', manageOwn, validate({ params: listingIdParams, body: statusBody }), notifyViewers, listingController.changeStatus);

/**
 * Gia hạn tin đang hiển thị (hoặc đang chờ ngày hẹn): cộng đúng 15 hoặc 30 ngày, trả xu theo giá DISPLAY_15D / DISPLAY_30D
 * của nhóm ngành, giảm theo gói Business (xem posting-quota.categories[].dayPacks). Không giới hạn số lần.
 *
 * Path params:
 *  - id: string - mã tin
 *
 * Body:
 *  - days: 15 | 30
 *
 * Lỗi 400 INVALID_EXTEND_DAYS (details.options); 409 LISTING_NOT_EXTENDABLE, NOT_ENOUGH_CREDITS
 */
listingRouter.post('/:id/extend', manageOwn, validate({ params: listingIdParams, body: extendBody }), notifyViewers, listingController.extend);

/**
 * Tự gia hạn đã bỏ (chỉ gia hạn thủ công); giữ cho app cũ: enabled false trả tin hiện tại, không đổi gì
 *
 * Body:
 *  - enabled: boolean
 *
 * Lỗi 403: AUTO_EXTEND_NOT_AVAILABLE (khi enabled true)
 */
listingRouter.patch('/:id/auto-extend', manageOwn, validate({ params: listingIdParams, body: autoExtendBody }), listingController.autoExtend);

/**
 * Đẩy tin (Bump) đang hiển thị lên đầu 1 / 3 / 7 ngày, trả xu theo giá BUMP_1D / BUMP_3D / BUMP_7D của nhóm ngành,
 * giảm theo StorePackage.serviceDiscountPercent. Mua tiếp khi lượt đẩy đang chạy kết thúc.
 *
 * Path params:
 *  - id: string - mã tin
 * Body: { days?: 1 | 3 | 7 } - mặc định 1
 *
 * Trả về: { listingId, days, free, credits, startsAt, endsAt, freeLeft }
 * Lỗi 409: BOOST_TOO_SOON { details: { availableAt } }, LISTING_NOT_BOOSTABLE, NOT_ENOUGH_CREDITS
 */
listingRouter.post('/:id/boost', manageOwn, validate({ params: listingIdParams, body: boostBody }), listingController.boost);

/**
 * Trang quảng bá một tin của tôi: giá Bump, Spotlight, số xu, hạn đang chạy, lịch sử
 *
 * Trả về: { listingId, title, price, image, status, promotable, placement, available, discountPercent,
 *   boost: { credits, options: [{ days, credits }], free, freeLeft, freePerMonth, runningUntil },
 *   feature: { professional, discountPercent, runningUntil, options: [{ packageId, durationDays, credits, kind: START | EXTEND }] },
 *   history: [{ id, kind: BUMP|FEATURED, packageId, durationDays, source, startsAt, endsAt }] }
 * Lỗi 404: LISTING_NOT_FOUND
 */
listingRouter.get('/:id/promotion', manageOwn, validate({ params: listingIdParams }), listingController.promotion);

/**
 * Tin của tôi đang ở trang mấy của danh mục (thứ tự mặc định của trang danh mục, 10 tin mỗi trang).
 *
 * Trả về: { categoryId, categoryName, rank, total, page, pages, pageSize } hoặc null khi tin không hiển thị
 * Lỗi 404: LISTING_NOT_FOUND
 */
listingRouter.get('/:id/placement', manageOwn, validate({ params: listingIdParams }), listingController.placement);

/**
 * Báo giá Spotlight (FEATURED) cho tin đang hiển thị. Chưa chạy thì chỉ có gói 24 giờ (START);
 * đang chạy thì các gói gia hạn 24 giờ / 72 giờ / 7 ngày (EXTEND), nối tiếp hạn hiện tại.
 *
 * Trả về: { listingId, professional, discountPercent, available, runningUntil,
 *   options: [{ packageId, durationDays, credits, kind }] }
 * Lỗi 409: LISTING_NOT_FEATURABLE
 */
listingRouter.get('/:id/feature', manageOwn, validate({ params: listingIdParams }), listingController.featureQuote);

/**
 * Mua Spotlight bằng xu (mọi hạng người bán): giá SPOTLIGHT_1D khi bắt đầu, SPOTLIGHT_EXTEND_* khi gia hạn,
 * theo nhóm ngành, giảm theo StorePackage.serviceDiscountPercent
 *
 * Body: { packageId: string } - gói FEATURED 1 / 3 / 7 ngày
 * Trả về: { listingId, packageId, kind, credits, startsAt, endsAt }
 * Lỗi 409: SPOTLIGHT_START_REQUIRED, LISTING_NOT_FEATURABLE, NOT_ENOUGH_CREDITS
 */
listingRouter.post('/:id/feature', manageOwn, validate({ params: listingIdParams, body: featureBody }),
  listingController.feature);

/**
 * Luồng SSE cho trang chi tiết: `event: changed` khi tin vừa được sửa, đổi trạng thái, gia hạn,
 * duyệt hoặc bán; app tải lại GET /:id. Không cần đăng nhập
 *
 * Path params:
 *  - id: string - mã tin
 */
listingRouter.get('/:id/events', validate({ params: listingIdParams }), watchListing);

/**
 * Chi tiết tin công khai, tăng lượt xem (không tính chủ tin và người kiểm duyệt)
 *
 * Path params:
 *  - id: string - mã tin
 */
/** Mã số ngắn trong URL -> mã tin. Phải khai báo trước GET /:id */
listingRouter.get('/short/:shortId', validate({ params: listingShortIdParams }), listingController.resolveShortId);

listingRouter.get('/:id', optionalAuth, validate({ params: listingIdParams, query: listingViewQuery }), listingController.getById);

export default listingRouter;
