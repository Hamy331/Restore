export type PlanTier = 'PERSONAL' | 'BASIC' | 'GROWING' | 'PRO';

/** Nhãn gói Business ở mọi trang admin; thêm gói mới thì chỉ sửa ở đây */
export const planTiers: Record<PlanTier, { label: string; color: string }> = {
  PERSONAL: { label: 'Cá nhân', color: 'default' },
  BASIC: { label: 'Business Basic', color: 'blue' },
  GROWING: { label: 'Business Growing', color: 'geekblue' },
  PRO: { label: 'Business Pro', color: 'purple' },
};

/** Gói backend mới thêm mà admin chưa biết thì hiện mã gói, không làm trang lỗi */
export const planTier = (tier: string) => planTiers[tier as PlanTier] ?? { label: tier, color: 'default' };
