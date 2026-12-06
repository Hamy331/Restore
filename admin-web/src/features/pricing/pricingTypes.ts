/** Kiểu dữ liệu và nhãn của mục Gói và giá bán (API /admin/store-packages, /admin/pricing, /admin/quota-groups) */

export type BusinessPlan = {
  id: string;
  tier: 'PERSONAL' | 'BASIC' | 'GROWING' | 'PRO';
  name: string;
  monthlyPrice: string;
  yearlyPrice: string;
  quotaMultiplierPercent: number;
  draftLimit: number;
  priorityLevel: number;
  /** % giảm mua thêm lượt đăng, đẩy tin, thêm 15 / 30 ngày hiển thị, Spotlight */
  serviceDiscountPercent: number;
  /** Thời hạn hiển thị ban đầu của tin (ngày), mọi chuyên mục */
  displayDays: number;
  active: boolean;
};

export type ProfessionalConfig = {
  monthlyPrice: string;
  minMonths: number;
  businessDiscountPercent: number;
  /** % giảm khi Đối tác (hồ sơ đã duyệt) mua gói Business */
  partnerBusinessDiscountPercent: number;
  posterActiveLimit: number;
  posterMonthlyLimit: number;
  /** Số chỗ poster Đối tác trên banner trang chủ */
  posterHomeSlots: number;
  /** Giá xu gói poster 3 / 7 / 14 ngày */
  posterPrice3d: number;
  posterPrice7d: number;
  posterPrice14d: number;
  updatedAt: string;
};

export type ServiceCode =
  | 'EXTRA_LISTING'
  | 'BUMP_1D'
  | 'BUMP_3D'
  | 'BUMP_7D'
  | 'SPOTLIGHT_1D'
  | 'SPOTLIGHT_EXTEND_1D'
  | 'SPOTLIGHT_EXTEND_3D'
  | 'SPOTLIGHT_EXTEND_7D'
  | 'DISPLAY_15D'
  | 'DISPLAY_30D';

type PricingGroup = { id: string; name: string; sortOrder: number };
export type ServicePrice = { service: ServiceCode; pricingGroupId: string; price: string; active: boolean };
export type PricingCategory = { id: string; name: string; active: boolean; pricingGroupId: string | null };
export type Pricing = { groups: PricingGroup[]; prices: ServicePrice[]; categories: PricingCategory[] };

type QuotaMember = { subcategoryId: string; attributeKey: string; attributeValue: string };
export type QuotaGroup = {
  id: string;
  name: string;
  baseLimit: number;
  cycleMonths: number;
  sortOrder: number;
  members: QuotaMember[];
};
export type Subcategory = { id: string; name: string; categoryId: string; categoryName: string; active: boolean };
export type QuotaGroups = { groups: QuotaGroup[]; subcategories: Subcategory[]; unassigned: string[] };

/** Thứ tự và nhãn dịch vụ trong bảng giá, chia theo mục như chính sách người bán */
export const SERVICE_SECTIONS: { title: string; services: { code: ServiceCode; label: string }[] }[] = [
  {
    title: 'Đăng thêm và Bump',
    services: [
      { code: 'EXTRA_LISTING', label: 'Đăng thêm khi hết lượt' },
      { code: 'BUMP_1D', label: 'Đẩy 24 giờ' },
      { code: 'BUMP_3D', label: 'Đẩy 72 giờ' },
      { code: 'BUMP_7D', label: 'Đẩy 7 ngày' },
    ],
  },
  {
    title: 'Spotlight',
    services: [
      { code: 'SPOTLIGHT_1D', label: 'Đăng vào Spotlight 24 giờ' },
      { code: 'SPOTLIGHT_EXTEND_1D', label: 'Gia hạn thêm 24 giờ' },
      { code: 'SPOTLIGHT_EXTEND_3D', label: 'Gia hạn thêm 72 giờ' },
      { code: 'SPOTLIGHT_EXTEND_7D', label: 'Gia hạn thêm 7 ngày' },
    ],
  },
  {
    title: 'Gia hạn hiển thị 1 tin',
    services: [
      { code: 'DISPLAY_15D', label: 'Thêm 15 ngày' },
      { code: 'DISPLAY_30D', label: 'Thêm 30 ngày' },
    ],
  },
];

/** Hệ số lượt đăng từ phần trăm: 150 → "×1,5" */
export const multiplier = (percent: number) =>
  '×' + new Intl.NumberFormat('vi-VN', { maximumFractionDigits: 2 }).format(percent / 100);

/** Hạn mức của gói: hạn mức gốc × hệ số, làm tròn xuống (giống backend) */
export const planLimit = (baseLimit: number, percent: number) => Math.floor((baseLimit * percent) / 100);
