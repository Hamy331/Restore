import { disconnectUser } from '../../chat/services/chat.events.js';
import { ADMIN_PAGE_SIZE } from '../../../common/validation/admin-input.js';
import { ROLE_PERMISSIONS } from '../../../common/auth/permissions.js';
import { withQuotaTransaction } from '../../commerce/index.js';
import { sanctionUser } from '../../users/index.js';
import type { UserActionInput, UserListQuery } from '../admin.dto.js';
import type { AuthUser } from '../../auth/repositories/auth.repository.js';
import * as userRepository from '../repositories/user.repository.js';
import { sellerBadges, type SellerBadgeRecord } from '../../partners/index.js';

/** Hồ sơ của admin đang đăng nhập, từ bản ghi middleware xác thực đã đọc (không truy vấn lại) */
export function getSelf({ id, email, fullName, username, role, status, suspendedUntil, updatedAt, createdAt }: AuthUser) {
  return { id, email, fullName, username, role, status, suspendedUntil, updatedAt, createdAt, permissions: ROLE_PERMISSIONS[role] };
}

/** Thành viên, 25 mỗi trang */
export async function listMembers({ q, status, page, details, type }: UserListQuery, now = new Date()) {
  // details (bảng quản trị web): gói đang dùng planTier (hết hạn = PERSONAL), isProfessional / isPartner, số tài khoản mỗi phân loại; đếm song song với trang
  const [[items, total], counts] = await Promise.all([
    userRepository.findMemberPage(q, status, (page - 1) * ADMIN_PAGE_SIZE, ADMIN_PAGE_SIZE, details, type, now),
    details ? userRepository.countMemberTypes(q, status, now) : undefined,
  ]);
  if (!details) return { items, total, page };
  return {
    items: (items as Array<(typeof items)[number] & Partial<SellerBadgeRecord> & { storeSubscription?: unknown }>)
      .map(({ storeSubscription: subscription, professionalSubscription, partnerApplication, ...member }) => {
        const storeSubscription = subscription as { endsAt: Date; package: { tier: string } } | null | undefined;
        const { isProfessional, isPartner } = sellerBadges({ professionalSubscription, partnerApplication, storeSubscription: subscription as SellerBadgeRecord['storeSubscription'] }, now);
        const active = !!storeSubscription && storeSubscription.endsAt > now;
        return {
          ...member,
          planTier: active ? storeSubscription!.package.tier : 'PERSONAL',
          planEndsAt: active ? storeSubscription!.endsAt : null,
          isProfessional, isPartner,
        };
      }),
    total, page, counts,
  };
}

/** Cảnh cáo / tạm khóa / cấm / mở lại thành viên (logic ở module users) */
export function act(actorId: string, id: string, { action, reason, days, expected }: UserActionInput) {
  return withQuotaTransaction(async (tx) => {
    await sanctionUser(tx, actorId, id, action, reason, days, expected);
    return { updated: true };
  }).then(result => {
    if (action !== 'WARN') disconnectUser(id);
    return result;
  });
}
