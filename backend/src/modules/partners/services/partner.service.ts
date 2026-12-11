import type { PartnerStatus } from '@prisma/client';
import { audit } from '../../../common/audit/admin-audit.js';
import { AppError } from '../../../common/errors/app-error.js';
import { emit } from '../../../common/events/domain-events.js';
import { prisma } from '../../../lib/prisma.js';
import { professionalOf } from '../../commerce/index.js';
import { isMediaUrl } from '../../media/services/media.service.js';
import {
  PARTNER_POLICY, PARTNER_TERMS_VERSION, type PartnerApplicationBody, type PartnerPolicyBody,
} from '../partner.validator.js';
import * as applicationRepository from '../repositories/application.repository.js';
import type { AdminApplicationRecord, ApplicationRecord } from '../repositories/application.repository.js';
import { businessPaidUntil, partnerStatus, sellerBadges } from '../seller-badges.js';
import { feedPostLimit } from '../feed-limits.js';
import { stopPostersOf } from './poster.service.js';

/** Hạn gói Business trả phí của người dùng (null = đang ở gói Miễn phí) */
const findBusinessUntil = async (userId: string) => businessPaidUntil(await applicationRepository.findStoreSubscription(userId));

/**
 * Trang Đối tác RoundStore của tôi: { state (NONE | PENDING | APPROVED | SUSPENDED | REJECTED | EXPIRED),
 *   graceEndsAt (khi SUSPENDED: hạn bổ sung Professional / gói Business), professional { status, active, endsAt },
 *   business { active, endsAt } (gói Business trả phí, Đối tác bắt buộc có), termsVersion,
 *   policyOptions { warrantyMinMonths, warrantyMaxMonths, returnDays [7, 15, 30] },
 *   application { id, status, businessName, taxCode, documentUrls, warrantyMonths, returnDays, submittedAt, reviewedAt,
 *     rejectNote, approvedAt } | null, canApply (Professional còn hạn và không có hồ sơ chờ duyệt / đang hiệu lực) }
 */
export async function getMyPartner(userId: string, now = new Date()) {
  const [application, professional, businessUntil] = await Promise.all([
    applicationRepository.findApplication(userId),
    professionalOf(prisma, userId, now),
    findBusinessUntil(userId),
  ]);
  const { state, graceEndsAt } = partnerStatus(application, professional.paidUntil, businessUntil, now);
  return {
    state,
    graceEndsAt,
    professional: { status: professional.status, active: professional.active, endsAt: professional.endsAt },
    business: { active: !!businessUntil && businessUntil > now, endsAt: businessUntil && businessUntil > now ? businessUntil : null },
    termsVersion: PARTNER_TERMS_VERSION,
    policyOptions: PARTNER_POLICY,
    application: application as ApplicationRecord | null,
    canApply: professional.active && !['PENDING', 'APPROVED'].includes(state),
  };
}

/**
 * Gửi hồ sơ Đối tác (giấy phép kinh doanh, mã số thuế, chính sách cam kết), vào hàng chờ admin.
 * Gửi lại sau khi bị từ chối / hết hạn thì ghi đè hồ sơ cũ.
 * Lỗi 403 PROFESSIONAL_REQUIRED, 409 PARTNER_PENDING | PARTNER_ALREADY, 400 INVALID_IMAGE_URL
 */
export async function submitApplication(userId: string, body: PartnerApplicationBody, now = new Date()) {
  if (body.documentUrls.some((url) => !isMediaUrl(url, 'verification') || !url.includes(`/verifications/${userId}_`))) {
    throw new AppError(400, 'INVALID_IMAGE_URL', 'Ảnh giấy tờ phải được tải lên qua /media/images?purpose=verification.', 'documentUrls');
  }
  await prisma.$transaction(async (tx) => {
    const [application, professional] = await Promise.all([
      applicationRepository.findApplicationState(tx, userId),
      professionalOf(tx, userId, now),
    ]);
    const businessUntil = businessPaidUntil(await applicationRepository.findStoreSubscription(userId, tx));
    if (!professional.active) {
      throw new AppError(403, 'PROFESSIONAL_REQUIRED', 'Chuyển sang người bán Professional trước khi đăng ký Đối tác.');
    }
    const { state } = partnerStatus(application, professional.paidUntil, businessUntil, now);
    if (state === 'PENDING') throw new AppError(409, 'PARTNER_PENDING', 'Hồ sơ Đối tác đang chờ duyệt.');
    if (state === 'APPROVED') throw new AppError(409, 'PARTNER_ALREADY', 'Bạn đã là Đối tác RoundStore.');
    const data = {
      status: 'PENDING' as const, businessName: body.businessName, taxCode: body.taxCode, documentUrls: body.documentUrls,
      warrantyMonths: body.warrantyMonths, returnDays: body.returnDays, termsVersion: body.termsVersion,
      submittedAt: now, reviewedAt: null, reviewedById: null, rejectNote: null,
    };
    await applicationRepository.upsertApplication(tx, userId, data);
  });
  return getMyPartner(userId, now);
}

/**
 * Đối tác sửa chính sách bảo hành / đổi trả (vẫn ≥ mức cam kết tối thiểu), áp dụng ngay cho mọi tin.
 * Yêu cầu Professional còn hạn và hồ sơ đã duyệt (gói Business có thể đang chờ gia hạn). Lỗi 409 PARTNER_REQUIRED
 */
export async function updatePolicy(userId: string, body: PartnerPolicyBody, now = new Date()) {
  const { count } = await applicationRepository.updateApprovedPolicy(userId, now,
    { warrantyMonths: body.warrantyMonths, returnDays: body.returnDays });
  if (!count) throw new AppError(409, 'PARTNER_REQUIRED', 'Chỉ Đối tác còn hiệu lực mới cập nhật được chính sách.');
  return getMyPartner(userId, now);
}

/* ---------- quyền người bán ---------- */

/**
 * Nhãn và quyền của người bán cho tab Tài khoản và Bảng tin: isProfessional, isPartner,
 * partnerState (như GET /partners/me), professional { status, active, endsAt },
 * canPost (mọi tài khoản đăng được bài Bảng tin), feedDailyLimit (số bài mỗi ngày: Cá nhân 1, Professional / Đối tác 3, admin null)
 */
export async function sellerAccess(userId: string, now = new Date()) {
  const user = await applicationRepository.findSellerAccess(userId);
  const { isProfessional, isPartner } = sellerBadges(user, now);
  const paidUntil = user?.professionalSubscription?.paidUntil ?? null;
  const professional = { status: paidUntil ? (isProfessional ? 'ACTIVE' : 'EXPIRED') : 'NONE', active: isProfessional, endsAt: isProfessional ? paidUntil : null };
  return {
    isProfessional, isPartner,
    partnerState: partnerStatus(user?.partnerApplication, paidUntil, businessPaidUntil(user?.storeSubscription), now).state,
    professional,
    canPost: !!user,
    feedDailyLimit: user?.role === 'ADMIN' ? null : feedPostLimit(isProfessional),
  };
}

/** Số bài Bảng tin được đăng mỗi ngày của người dùng (null = không giới hạn, admin) */
export async function feedDailyLimitOf(userId: string, now = new Date()) {
  return (await sellerAccess(userId, now)).feedDailyLimit;
}

/* ---------- admin ---------- */

/**
 * Hồ sơ cho admin: hồ sơ + state, graceEndsAt + user { id, email, fullName, username, avatarUrl, phone, phoneVerified, status,
 *   professionalUntil, businessTier, businessUntil (gói Business trả phí, null = gói Miễn phí) }
 */
function toAdminDto({ user, ...application }: AdminApplicationRecord, now: Date) {
  const paidUntil = user.professionalSubscription?.paidUntil ?? null;
  const businessUntil = businessPaidUntil(user.storeSubscription);
  return {
    ...application,
    ...partnerStatus(application, paidUntil, businessUntil, now),
    user: {
      id: user.id, email: user.email, fullName: user.fullName, username: user.username, avatarUrl: user.avatarUrl,
      phone: user.phone, phoneVerified: !!user.phoneVerifiedAt, status: user.status, professionalUntil: paidUntil,
      businessTier: businessUntil ? user.storeSubscription!.package.tier : null, businessUntil,
    },
  };
}

/** Hồ sơ cho trang admin (100 hồ sơ), chờ duyệt thì gửi lâu nhất trước: { pendingCount, items } */
/**
 * Lọc theo trạng thái thực tế như partnerStatus: hồ sơ APPROVED thiếu Professional hoặc gói Business quá PARTNER_GRACE_DAYS ngày
 * nằm ở tab EXPIRED; trong hạn bổ sung (SUSPENDED) vẫn ở tab APPROVED. Hai tab này lọc sau khi tính trạng thái.
 */
const ADMIN_LIST_SIZE = 100;
const tabOf = (state: string) => (state === 'SUSPENDED' ? 'APPROVED' : state);

export async function adminListApplications(status: PartnerStatus | 'ALL', now = new Date()) {
  const computed = status === 'APPROVED' || status === 'EXPIRED';
  const [items, pendingCount] = await Promise.all([
    applicationRepository.findAdminApplications(
      computed ? { status: { in: ['APPROVED', 'EXPIRED'] } } : status === 'ALL' ? {} : { status },
      status === 'PENDING' ? [{ submittedAt: 'asc' }, { id: 'asc' }] : [{ submittedAt: 'desc' }, { id: 'asc' }],
      computed ? ADMIN_LIST_SIZE * 5 : ADMIN_LIST_SIZE,
    ),
    applicationRepository.countPending(),
  ]);
  const dtos = items.map((item) => toAdminDto(item, now));
  return { pendingCount, items: (computed ? dtos.filter((item) => tabOf(item.state) === status) : dtos).slice(0, ADMIN_LIST_SIZE) };
}

type Decision = { action: 'APPROVE' } | { action: 'REJECT'; note: string } | { action: 'REVOKE'; note: string };

/**
 * Duyệt / từ chối hồ sơ đang chờ, hoặc thu hồi tư cách Đối tác đã duyệt; ghi AdminAudit rồi báo người bán.
 * Lỗi 404 PARTNER_NOT_FOUND, 409 PARTNER_NOT_PENDING | PARTNER_NOT_APPROVED
 */
async function decide(adminId: string, id: string, decision: Decision, now: Date) {
  const { record, refunded } = await prisma.$transaction(async (tx) => {
    const current = await applicationRepository.findApplicationOwner(tx, id);
    if (!current) throw new AppError(404, 'PARTNER_NOT_FOUND', 'Không tìm thấy hồ sơ Đối tác.');
    const from: PartnerStatus = decision.action === 'REVOKE' ? 'APPROVED' : 'PENDING';
    const { count } = await applicationRepository.decideApplication(tx, id, from, decision.action === 'APPROVE'
      ? { status: 'APPROVED', reviewedAt: now, reviewedById: adminId, rejectNote: null, approvedAt: now }
      : { status: 'REJECTED', reviewedAt: now, reviewedById: adminId, rejectNote: decision.note });
    if (!count) {
      throw decision.action === 'REVOKE'
        ? new AppError(409, 'PARTNER_NOT_APPROVED', 'Hồ sơ không ở trạng thái đã duyệt.')
        : new AppError(409, 'PARTNER_NOT_PENDING', 'Hồ sơ không còn ở trạng thái chờ duyệt.');
    }
    // Thu hồi: dừng poster của Đối tác, hoàn xu poster chưa chạy
    const refunded = decision.action === 'REVOKE' ? await stopPostersOf(tx, current.userId, now) : 0;
    const note = decision.action === 'APPROVE' ? 'approve' : decision.note;
    await audit(tx, adminId, `PARTNER_${decision.action}`, 'PartnerApplication', id, note,
      { status: current.status }, { status: decision.action === 'APPROVE' ? 'APPROVED' : 'REJECTED', ...(refunded ? { posterRefund: refunded } : {}) });
    return { record: await applicationRepository.findAdminApplication(tx, id), refunded };
  });
  // Sau khi commit: báo người bán kết quả
  await emit('partner.reviewed', {
    userId: record.user.id, applicationId: id, approved: decision.action === 'APPROVE',
    revoked: decision.action === 'REVOKE', note: decision.action === 'APPROVE' ? null : decision.note, refunded,
  });
  return toAdminDto(record, now);
}

export const approveApplication = (adminId: string, id: string, now = new Date()) => decide(adminId, id, { action: 'APPROVE' }, now);

export const rejectApplication = (adminId: string, id: string, note: string, now = new Date()) =>
  decide(adminId, id, { action: 'REJECT', note }, now);

/** Thu hồi tư cách Đối tác (vi phạm cam kết): mất nhãn, chính sách và chỗ trong Đối Tác RoundStore, phải gửi lại hồ sơ */
export const revokePartner = (adminId: string, id: string, note: string, now = new Date()) =>
  decide(adminId, id, { action: 'REVOKE', note }, now);
