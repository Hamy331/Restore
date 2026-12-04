import type { ListingCondition, PromotionKind, ServiceCode, StoreTier } from '@prisma/client';

/* Dữ liệu tham chiếu mặc định, giống phần INSERT trong các migration cũ. Admin sửa được sau khi seed. */

export const CONDITION_POLICIES: { condition: ListingCondition; name: string }[] = [
  { condition: 'NEW', name: 'Mới' },
  { condition: 'LIKE_NEW', name: 'Như mới' },
  { condition: 'USED_GOOD', name: 'Đã dùng – Tốt' },
  { condition: 'USED_FAIR', name: 'Đã dùng – Khá' },
  { condition: 'FOR_PARTS', name: 'Cần sửa chữa' },
];

/**
 * Gói Business (giống migration 20261205000100_business_professional_plans). freeDaysPercent = % thời hạn hiển thị
 * cơ bản; boostDiscountPercent / extendDiscountPercent / extraListingDiscountPercent / spotlightDiscountPercent = % giảm
 * Bump lẻ / gia hạn hiển thị / đăng thêm / Spotlight lẻ.
 */
export const STORE_PACKAGES: { id: string; tier: StoreTier; name: string; monthlyPrice: number; yearlyPrice: number;
  quotaMultiplierPercent: number; dailyListingLimit: number; draftLimit: number;
  monthlyPromotionQuota: number; extraListingDiscountPercent: number; boostDiscountPercent: number; spotlightDiscountPercent: number;
  priorityLevel: number; freeDaysPercent: number; extendDiscountPercent: number;
}[] = [
  { id: 'personal', tier: 'PERSONAL', name: 'Miễn phí', monthlyPrice: 0, yearlyPrice: 0, quotaMultiplierPercent: 100, dailyListingLimit: 3, draftLimit: 3, monthlyPromotionQuota: 0, extraListingDiscountPercent: 0, boostDiscountPercent: 0, spotlightDiscountPercent: 0, priorityLevel: 0, freeDaysPercent: 100, extendDiscountPercent: 0 },
  { id: 'basic', tier: 'BASIC', name: 'Basic', monthlyPrice: 49000, yearlyPrice: 490000, quotaMultiplierPercent: 150, dailyListingLimit: 10, draftLimit: 10, monthlyPromotionQuota: 0, extraListingDiscountPercent: 5, boostDiscountPercent: 5, spotlightDiscountPercent: 5, priorityLevel: 1, freeDaysPercent: 100, extendDiscountPercent: 5 },
  { id: 'growing', tier: 'GROWING', name: 'Growing', monthlyPrice: 99000, yearlyPrice: 990000, quotaMultiplierPercent: 200, dailyListingLimit: 20, draftLimit: 20, monthlyPromotionQuota: 0, extraListingDiscountPercent: 7, boostDiscountPercent: 7, spotlightDiscountPercent: 7, priorityLevel: 2, freeDaysPercent: 110, extendDiscountPercent: 7 },
  { id: 'pro', tier: 'PRO', name: 'Pro', monthlyPrice: 179000, yearlyPrice: 1790000, quotaMultiplierPercent: 300, dailyListingLimit: 30, draftLimit: 30, monthlyPromotionQuota: 0, extraListingDiscountPercent: 8, boostDiscountPercent: 8, spotlightDiscountPercent: 10, priorityLevel: 3, freeDaysPercent: 120, extendDiscountPercent: 8 },
];

/**
 * Người bán Professional: 99.000đ/tháng, trả trước tối thiểu 3 tháng, giảm 3% khi mua gói Business.
 * Poster Đối tác: tối đa 2 poster cùng lúc, 4 lần thuê mỗi tháng, 5 chỗ trang chủ; giá 3 / 7 / 14 ngày = 150 / 315 / 560 xu
 */
export const PROFESSIONAL_CONFIG = {
  id: 'default', monthlyPrice: 99000, minMonths: 3, businessDiscountPercent: 3, posterActiveLimit: 2, posterMonthlyLimit: 4,
  posterHomeSlots: 5, posterPrice3d: 150, posterPrice7d: 315, posterPrice14d: 560,
};

/** Nhóm ngành tính giá dịch vụ và chuyên mục thuộc từng nhóm */
export const PRICING_GROUPS: { id: string; name: string; sortOrder: number; categoryIds: string[] }[] = [
  { id: 'vehicles', name: 'Xe cộ', sortOrder: 1, categoryIds: ['vehicles'] },
  { id: 'electronics', name: 'Điện tử – Điện lạnh', sortOrder: 2, categoryIds: ['electronics', 'appliances'] },
  { id: 'other', name: 'Các ngành còn lại', sortOrder: 3, categoryIds: ['pets', 'furniture', 'office', 'hobbies', 'fashion', 'mom-baby'] },
];

/** Giá dịch vụ cho 1 tin (VND) theo nhóm ngành [Xe cộ, Điện tử – Điện lạnh, Các ngành còn lại], trước ưu đãi Business */
export const SERVICE_PRICES: Record<ServiceCode, [number, number, number]> = {
  EXTRA_LISTING: [20000, 13000, 9000],
  BUMP_1D: [20000, 13000, 9000],
  BUMP_3D: [55000, 35000, 24000],
  BUMP_7D: [119000, 78000, 54000],
  SPOTLIGHT_1D: [50000, 25000, 20000],
  SPOTLIGHT_EXTEND_1D: [45000, 20000, 15000],
  SPOTLIGHT_EXTEND_3D: [125000, 55000, 40000],
  SPOTLIGHT_EXTEND_7D: [259000, 119000, 90000],
  DISPLAY_30D: [15000, 12000, 6000],
  DISPLAY_60D: [27000, 21000, 10000],
};

/** Nhóm hạn mức: hạn mức gốc (gói Miễn phí), chu kỳ cấp lượt (tháng), danh mục con. "sub:key=value" khớp theo thuộc tính */
export const QUOTA_GROUPS: { id: string; name: string; baseLimit: number; cycleMonths: number; members: string[] }[] = [
  { id: 'vehicles-main', name: 'Ô tô · Xe máy · Xe tải và phương tiện khác', baseLimit: 1, cycleMonths: 1, members: ['o-to', 'xe-may', 'xe-tai', 'phuong-tien-khac'] },
  { id: 'bicycles', name: 'Xe đạp', baseLimit: 5, cycleMonths: 1, members: ['xe-dap'] },
  { id: 'car-parts', name: 'Phụ tùng ô tô', baseLimit: 25, cycleMonths: 1, members: ['phu-tung-xe:part_type=car'] },
  { id: 'other-vehicle-parts', name: 'Phụ tùng xe máy · Phụ tùng xe còn lại', baseLimit: 12, cycleMonths: 3, members: ['phu-tung-xe'] },
  { id: 'phones', name: 'Điện thoại · Máy tính bảng · Thiết bị đeo', baseLimit: 2, cycleMonths: 1, members: ['dien-thoai', 'may-tinh-bang', 'thiet-bi-deo'] },
  { id: 'computers', name: 'Laptop · Máy tính để bàn · Phụ kiện và linh kiện', baseLimit: 15, cycleMonths: 1, members: ['laptop', 'may-tinh-de-ban', 'phu-kien', 'linh-kien'] },
  { id: 'media-appliances', name: 'Máy ảnh và máy quay · Tivi và âm thanh · Điện lạnh', baseLimit: 10, cycleMonths: 1, members: ['may-anh', 'tivi-am-thanh', 'tu-lanh', 'may-lanh', 'may-giat'] },
  { id: 'live-pets', name: 'Thú cưng sống', baseLimit: 2, cycleMonths: 1, members: ['ga', 'cho', 'chim', 'meo', 'thu-cung-khac'] },
  { id: 'instruments-equipment', name: 'Nhạc cụ · Đồ chuyên dụng và giống nuôi trồng', baseLimit: 5, cycleMonths: 1, members: ['nhac-cu', 'do-chuyen-dung'] },
  { id: 'home-accessories', name: 'Nội thất và cây cảnh · Đồng hồ, nước hoa và phụ kiện thời trang', baseLimit: 10, cycleMonths: 1,
    members: ['ban-ghe', 'tu-ke', 'giuong-nem', 'bep-do-dien', 'dung-cu-bep', 'quat', 'den', 'cay-canh-trang-tri', 'thiet-bi-ve-sinh', 'gia-dung-khac', 'dong-ho', 'nuoc-hoa', 'phu-kien-thoi-trang'] },
  { id: 'office-gaming-pet-supplies', name: 'Đồ dùng văn phòng · Thiết bị chơi game · Phụ kiện, thức ăn và dịch vụ thú cưng', baseLimit: 15, cycleMonths: 1, members: ['do-dung-van-phong', 'thiet-bi-game', 'phu-kien-thuc-an'] },
  { id: 'hobbies-fashion', name: 'Sách · Thể thao · Sưu tầm · Sở thích khác · Quần áo · Giày dép · Túi xách · Mẹ và bé', baseLimit: 20, cycleMonths: 1,
    members: ['sach', 'the-thao-da-ngoai', 'do-suu-tam', 'so-thich-khac', 'quan-ao', 'giay-dep', 'tui-xach', 'me-va-be'] },
];

export const PROMOTION_PACKAGES: { id: string; name: string; kind: PromotionKind; durationDays: number; price: number; priority: number }[] = [
  { id: 'bump-1', name: 'Đẩy tin 1 ngày', kind: 'BUMP', durationDays: 1, price: 10000, priority: 0 },
  { id: 'bump-3', name: 'Đẩy tin 3 ngày', kind: 'BUMP', durationDays: 3, price: 28000, priority: 0 },
  { id: 'bump-7', name: 'Đẩy tin 7 ngày', kind: 'BUMP', durationDays: 7, price: 63000, priority: 0 },
  { id: 'featured-1', name: 'Tin ưu tiên 1 ngày', kind: 'FEATURED', durationDays: 1, price: 20000, priority: 3 },
  { id: 'featured-3', name: 'Tin ưu tiên 3 ngày', kind: 'FEATURED', durationDays: 3, price: 57000, priority: 3 },
  { id: 'featured-7', name: 'Tin ưu tiên 7 ngày', kind: 'FEATURED', durationDays: 7, price: 126000, priority: 3 },
];

/** Gói nạp Xu ReStore (1 xu = 1.000 đ); credits là xu nạp, bonusCredits là xu tặng */
export const CREDIT_PACKAGES: { id: string; priceVnd: number; credits: number; bonusCredits: number; popular: boolean; sortOrder: number }[] = [
  { id: 'p20', priceVnd: 20000, credits: 20, bonusCredits: 0, popular: false, sortOrder: 1 },
  { id: 'p50', priceVnd: 50000, credits: 50, bonusCredits: 2, popular: false, sortOrder: 2 },
  { id: 'p100', priceVnd: 100000, credits: 100, bonusCredits: 10, popular: true, sortOrder: 3 },
  { id: 'p200', priceVnd: 200000, credits: 200, bonusCredits: 30, popular: false, sortOrder: 4 },
  { id: 'p500', priceVnd: 500000, credits: 500, bonusCredits: 100, popular: false, sortOrder: 5 },
];

/** Ngày hiển thị miễn phí và tối đa theo chuyên mục; giá lấy từ PriceBook. */
export const POSTING_LIMITS: Record<string, { displayDays: number;
  maxDisplayDays: number; }> = {
  vehicles: { displayDays: 30, maxDisplayDays: 180 },
  electronics: { displayDays: 45, maxDisplayDays: 180 },
  appliances: { displayDays: 45, maxDisplayDays: 180 },
  pets: { displayDays: 45, maxDisplayDays: 120 },
  furniture: { displayDays: 45, maxDisplayDays: 120 },
  fashion: { displayDays: 45, maxDisplayDays: 120 },
  office: { displayDays: 45, maxDisplayDays: 120 },
  hobbies: { displayDays: 45, maxDisplayDays: 120 },
  'mom-baby': { displayDays: 45, maxDisplayDays: 120 },
};
