import { audit } from '../../../common/audit/admin-audit.js';
import { AppError } from '../../../common/errors/app-error.js';
import { emit } from '../../../common/events/domain-events.js';
import { prisma } from '../../../lib/prisma.js';
import { professionalConfig, utcMonthStart } from '../../commerce/index.js';
import { captureHold, releaseHold, spendCredits } from '../../credits/index.js';
import { isMediaUrl } from '../../media/services/media.service.js';
import * as posterRepository from '../repositories/poster.repository.js';
import type { AdminPosterRecord, PosterRecord, RunningPosterRecord } from '../repositories/poster.repository.js';
import {
  cooldownUntil, DAY, nextFreeStart, peakOverlap, POSTER_RULES, posterPrice, posterState, type PosterPackageDays,
} from '../poster.rules.js';
import type {
  AdminPosterQuery, PosterApproveBody, PosterAvailabilityQuery, PosterCreateBody, PosterRejectBody, PosterUpdateBody,
} from '../poster.validator.js';
import { businessPaidUntil, sellerBadges, sellerBadgeSelect } from '../seller-badges.js';

type Db = Parameters<Parameters<typeof prisma.$transaction>[0]>[0];

/**
 * Poster cho app: { id, title, imageUrl, status, state, startsAt, endsAt, days, priceCredits,
 *   listing { id, title, image, available } | null, rejectReason, rejectNote, reviewedAt, createdAt, updatedAt }
 */
function toPosterDto(poster: PosterRecord, now: Date) {
  const { listing, userId: _userId, holdId: _holdId, ...rest } = poster;
  return {
    ...rest, state: posterState(poster, now),
    listing: listing ? { id: listing.id, title: listing.title, image: listing.images[0] ?? null, available: listing.status === 'AVAILABLE' } : null,
  };
}

/** Poster đang chạy cho banner trang chủ / mục Đối Tác RoundStore / trang cá nhân: { id, title, imageUrl, listingId, endsAt, partner } */
const toRunningPosterDto = ({ user, ...poster }: RunningPosterRecord) => ({ ...poster, partner: user });

/** Tư cách Đối tác, hạn Professional và cấu hình poster. Đối tác hết hạn vẫn xem và dừng poster cũ. */
async function quota(db: Db, userId: string, now: Date) {
  const [user, config] = await Promise.all([
    db.user.findUnique({ where: { id: userId }, select: sellerBadgeSelect }),
    professionalConfig(db),
  ]);
  const { isPartner } = sellerBadges(user, now);
  // Poster phải kết thúc trước khi Đối tác hết Professional hoặc gói Business
  const ends = [user?.professionalSubscription?.paidUntil ?? null, businessPaidUntil(user?.storeSubscription)]
    .filter((date): date is Date => !!date);
  const paidUntil = ends.length ? new Date(Math.min(...ends.map((date) => date.getTime()))) : null;
  const [usedThisMonth, slotsInUse, rejections] = await Promise.all([
    posterRepository.countCreatedSince(db, userId, utcMonthStart(now)),
    posterRepository.countHoldingSlots(db, userId, now),
    posterRepository.findRejectionTimes(db, userId, new Date(now.getTime() - POSTER_RULES.rejectWindowDays * DAY)),
  ]);
  return { isPartner, paidUntil, config, usedThisMonth, slotsInUse, cooldownUntil: cooldownUntil(rejections, now) };
}

const prices = (config: Awaited<ReturnType<typeof professionalConfig>>) =>
  POSTER_RULES.packages.map((days) => ({ days, price: posterPrice(config, days) }));

/**
 * Trang quản lý poster: { isPartner, paidUntil (hạn sớm nhất của Professional và gói Business: poster phải kết thúc trước), packages [{ days, price }],
 *   limits { activeLimit, monthlyLimit, usedThisMonth, slotsInUse, homeSlots, maxLeadDays, cooldownUntil },
 *   posters [50 poster mới nhất] }
 */
export async function getMyPosters(userId: string, now = new Date()) {
  const q = await quota(prisma, userId, now);
  const posters = await posterRepository.findPosters(prisma, userId);
  return {
    isPartner: q.isPartner,
    paidUntil: q.paidUntil,
    packages: prices(q.config),
    limits: {
      activeLimit: q.config.posterActiveLimit, monthlyLimit: q.config.posterMonthlyLimit,
      usedThisMonth: q.usedThisMonth, slotsInUse: q.slotsInUse, homeSlots: q.config.posterHomeSlots,
      maxLeadDays: POSTER_RULES.maxLeadDays, cooldownUntil: q.cooldownUntil,
    },
    posters: posters.map((poster) => toPosterDto(poster, now)),
  };
}

/** Khung chạy [startsAt, endsAt): bắt đầu sớm nhất là bây giờ, muộn nhất sau 14 ngày */
function window(startsAt: Date | null | undefined, days: number, now: Date) {
  const start = !startsAt || startsAt < now ? now : startsAt;
  if (start.getTime() > now.getTime() + POSTER_RULES.maxLeadDays * DAY) {
    throw new AppError(400, 'POSTER_START_TOO_LATE', `Chỉ hẹn ngày bắt đầu trước tối đa ${POSTER_RULES.maxLeadDays} ngày.`, 'startsAt');
  }
  return { startsAt: start, endsAt: new Date(start.getTime() + days * DAY) };
}

/** Chỗ trống trang chủ cho khung [range]: { available, nextStartsAt (ngày trống gần nhất nếu hết chỗ) } */
async function homeAvailability(db: Db, range: { startsAt: Date; endsAt: Date }, days: number, slots: number, now: Date) {
  const latest = new Date(now.getTime() + POSTER_RULES.maxLeadDays * DAY);
  const taken = await posterRepository.findTakenRanges(db, range.startsAt < now ? range.startsAt : now,
    new Date(latest.getTime() + days * DAY));
  const available = slots > 0 && peakOverlap(taken, range.startsAt, range.endsAt) < slots;
  return { available, nextStartsAt: available ? range.startsAt : nextFreeStart(taken, range.startsAt, days, slots, latest) };
}

/**
 * Còn chỗ trang chủ cho gói [days] từ [startsAt]? { startsAt, endsAt, price, available, nextStartsAt }.
 * Lỗi 400 POSTER_START_TOO_LATE
 */
export async function checkAvailability(_userId: string, query: PosterAvailabilityQuery, now = new Date()) {
  const config = await professionalConfig(prisma);
  const range = window(query.startsAt, query.days, now);
  const { available, nextStartsAt } = await homeAvailability(prisma, range, query.days, config.posterHomeSlots, now);
  return { ...range, price: posterPrice(config, query.days), available, nextStartsAt };
}

/** Kiểm tra quyền gửi: là Đối tác, tính năng được bật và không bị khóa. */
function assertCanSubmit(q: Awaited<ReturnType<typeof quota>>) {
  if (!q.isPartner) throw new AppError(403, 'PARTNER_REQUIRED', 'Poster quảng cáo chỉ dành cho Đối tác RoundStore.');
  if (q.config.posterActiveLimit <= 0 || q.config.posterMonthlyLimit <= 0 || q.config.posterHomeSlots <= 0) {
    throw new AppError(403, 'POSTER_DISABLED', 'Tính năng đặt poster hiện đang tạm dừng.');
  }
  if (q.cooldownUntil) {
    throw new AppError(409, 'POSTER_COOLDOWN', 'Poster bị từ chối nhiều lần, tạm khóa đặt poster.', undefined,
      { until: q.cooldownUntil.toISOString() });
  }
}

function assertOwnImage(userId: string, imageUrl: string) {
  if (!isMediaUrl(imageUrl, 'poster') || !imageUrl.includes(`/posters/${userId}_`)) {
    throw new AppError(400, 'INVALID_IMAGE_URL', 'Ảnh poster phải được tải lên qua /media/images?purpose=poster.', 'imageUrl');
  }
}

async function assertListing(db: Db, userId: string, listingId: string | null | undefined) {
  if (!listingId) return;
  if (!(await posterRepository.findOwnAvailableListing(db, userId, listingId))) {
    throw new AppError(400, 'POSTER_LISTING_INVALID', 'Chỉ gắn được tin đang bán của bạn.', 'listingId');
  }
}

/**
 * Thuê poster: giữ chỗ trang chủ và giữ xu, vào trạng thái chờ duyệt. Ai gửi trước giữ chỗ trước: lịch poster bị khóa
 * trong transaction nên hai Đối tác đặt chỗ cuối cùng lúc thì một người nhận POSTER_SLOT_FULL và không bị trừ xu.
 * Lỗi: 403 PARTNER_REQUIRED | POSTER_DISABLED, 409 POSTER_COOLDOWN | POSTER_MONTHLY_LIMIT | POSTER_ACTIVE_LIMIT |
 *   POSTER_SLOT_FULL { nextStartsAt } | POSTER_AFTER_PROFESSIONAL { paidUntil } | NOT_ENOUGH_CREDITS,
 *   400 POSTER_START_TOO_LATE | INVALID_IMAGE_URL | POSTER_LISTING_INVALID
 */
export async function createPoster(userId: string, body: PosterCreateBody, now = new Date()) {
  assertOwnImage(userId, body.imageUrl);
  return prisma.$transaction(async (tx) => {
    await posterRepository.lockHomeSlots(tx);
    await posterRepository.lockUser(tx, userId);
    const q = await quota(tx, userId, now);
    assertCanSubmit(q);
    if (q.usedThisMonth >= q.config.posterMonthlyLimit) {
      throw new AppError(409, 'POSTER_MONTHLY_LIMIT', `Mỗi tháng đặt tối đa ${q.config.posterMonthlyLimit} poster.`, undefined,
        { monthlyLimit: q.config.posterMonthlyLimit });
    }
    const range = window(body.startsAt, body.days, now);
    if (q.paidUntil && range.endsAt > q.paidUntil) {
      throw new AppError(409, 'POSTER_AFTER_PROFESSIONAL', 'Poster phải kết thúc trước hạn Professional và gói Business, hãy gia hạn trước.', undefined,
        { paidUntil: q.paidUntil.toISOString() });
    }
    const own = await posterRepository.findOwnOverlapping(tx, userId, range.startsAt, range.endsAt);
    if (peakOverlap(own, range.startsAt, range.endsAt) >= q.config.posterActiveLimit) {
      throw new AppError(409, 'POSTER_ACTIVE_LIMIT', `Mỗi Đối tác chạy tối đa ${q.config.posterActiveLimit} poster cùng lúc.`, undefined,
        { activeLimit: q.config.posterActiveLimit });
    }
    const slot = await homeAvailability(tx, range, body.days, q.config.posterHomeSlots, now);
    if (!slot.available) {
      throw new AppError(409, 'POSTER_SLOT_FULL', 'Trang chủ đã hết chỗ poster trong khoảng ngày này.', undefined,
        { nextStartsAt: slot.nextStartsAt?.toISOString() ?? null });
    }
    await assertListing(tx, userId, body.listingId);
    const price = posterPrice(q.config, body.days as PosterPackageDays);
    const hold = await spendCredits(tx, { userId, amount: price, note: `Poster Đối tác ${body.days} ngày`, held: true });
    const poster = await posterRepository.createPoster(tx, {
      userId, title: body.title, imageUrl: body.imageUrl, listingId: body.listingId ?? null, ...range,
      days: body.days, priceCredits: price, holdId: hold?.id ?? null, status: 'PENDING',
    });
    return toPosterDto(poster, now);
  });
}

/**
 * Sửa nội dung poster đang chờ duyệt (tiêu đề, ảnh, tin gắn kèm). Ngày chạy và gói không đổi được vì đã giữ chỗ và trả xu:
 * muốn đổi thì hủy (được hoàn xu) rồi đặt lại. Lỗi 404 POSTER_NOT_FOUND, 409 POSTER_NOT_EDITABLE
 */
export async function updatePoster(userId: string, id: string, body: PosterUpdateBody, now = new Date()) {
  if (body.imageUrl !== undefined) assertOwnImage(userId, body.imageUrl);
  return prisma.$transaction(async (tx) => {
    await posterRepository.lockUser(tx, userId);
    const poster = await posterRepository.findPoster(tx, userId, id);
    if (!poster) throw new AppError(404, 'POSTER_NOT_FOUND', 'Không tìm thấy poster.');
    if (posterState(poster, now) !== 'PENDING') {
      throw new AppError(409, 'POSTER_NOT_EDITABLE', 'Chỉ sửa được poster đang chờ duyệt.');
    }
    await assertListing(tx, userId, body.listingId);
    const updated = await posterRepository.updatePoster(tx, id, {
      ...(body.title !== undefined ? { title: body.title } : {}),
      ...(body.imageUrl !== undefined ? { imageUrl: body.imageUrl } : {}),
      ...(body.listingId !== undefined ? { listingId: body.listingId } : {}),
    });
    return toPosterDto(updated, now);
  });
}

/**
 * Hủy poster chưa chạy (chờ duyệt / đã lên lịch): nhả chỗ và hoàn toàn bộ xu.
 * Dừng poster đang chạy: kết thúc ngay, không hoàn xu. Trả { poster, refunded }. Lỗi 409 POSTER_NOT_STOPPABLE
 */
export async function stopPoster(userId: string, id: string, now = new Date()) {
  return prisma.$transaction(async (tx) => {
    await posterRepository.lockUser(tx, userId);
    const poster = await posterRepository.findPoster(tx, userId, id);
    if (!poster) throw new AppError(404, 'POSTER_NOT_FOUND', 'Không tìm thấy poster.');
    const state = posterState(poster, now);
    if (!['PENDING', 'SCHEDULED', 'RUNNING'].includes(state)) {
      throw new AppError(409, 'POSTER_NOT_STOPPABLE', 'Poster này không còn chạy.');
    }
    const refunded = state !== 'RUNNING' && poster.holdId
      ? await releaseHold(tx, poster.holdId, `Hoàn xu hủy poster "${poster.title}"`, now, { captured: true })
      : 0;
    const updated = await posterRepository.updatePoster(tx, id, {
      status: 'STOPPED', ...(state === 'RUNNING' ? { endsAt: now } : {}),
    });
    return { poster: toPosterDto(updated, now), refunded };
  });
}

/**
 * Dừng mọi poster đang giữ chỗ của [userId] khi bị thu hồi tư cách Đối tác (gọi trong transaction của admin):
 * poster chưa chạy (chờ duyệt / đã lên lịch) được hoàn xu, poster đang chạy kết thúc ngay và không hoàn. Trả số xu đã hoàn.
 */
export async function stopPostersOf(tx: Db, userId: string, now: Date) {
  await posterRepository.lockUser(tx, userId);
  let refunded = 0;
  for (const poster of await posterRepository.findHoldingPosters(tx, userId, now)) {
    const running = posterState(poster, now) === 'RUNNING';
    if (!running && poster.holdId) {
      refunded += await releaseHold(tx, poster.holdId, `Hoàn xu poster "${poster.title}" do thu hồi Đối tác`, now, { captured: true });
    }
    await posterRepository.updatePoster(tx, poster.id, { status: 'STOPPED', ...(running ? { endsAt: now } : {}) });
  }
  return refunded;
}

/**
 * Poster chờ duyệt đã qua ngày kết thúc mà admin chưa xử lý: chuyển STOPPED và hoàn xu đang giữ (job định kỳ).
 * Kiểm tra lại trạng thái trong transaction nên admin duyệt cùng lúc hay chạy trùng job đều không hoàn hai lần.
 */
export async function refundExpiredPendingPosters(now = new Date()) {
  let count = 0;
  for (const poster of await posterRepository.findExpiredPending(now)) {
    const done = await prisma.$transaction(async (tx) => {
      await posterRepository.lockUser(tx, poster.userId);
      const changed = await tx.partnerPoster.updateMany({ where: { id: poster.id, status: 'PENDING' }, data: { status: 'STOPPED' } });
      if (!changed.count) return false;
      if (poster.holdId) await releaseHold(tx, poster.holdId, `Hoàn xu poster "${poster.title}" quá hạn chưa được duyệt`, now);
      return true;
    });
    if (done) count++;
  }
  return count;
}

/* ---------- hiển thị ---------- */

/** Poster đang chạy ở banner trang chủ và đầu mục Đối Tác RoundStore (tối đa posterHomeSlots) */
export async function listRunningPosters(now = new Date()) {
  const config = await professionalConfig(prisma);
  if (config.posterHomeSlots <= 0) return [];
  return (await posterRepository.findRunningPosters(now, { take: config.posterHomeSlots })).map(toRunningPosterDto);
}

/** Poster đang chạy của Đối tác [userId] (dải poster trên trang cá nhân) */
export async function listRunningPostersOf(userId: string, now = new Date()) {
  return (await posterRepository.findRunningPosters(now, { userId, take: 10 })).map(toRunningPosterDto);
}

/* ---------- admin ---------- */

/** Poster cho trang duyệt: poster + partner { id, email, fullName, avatarUrl, businessName, isPartner } */
function toAdminPosterDto(poster: AdminPosterRecord, now: Date) {
  const { user, reviewedById, ...rest } = poster;
  return {
    ...toPosterDto(rest, now), reviewedById,
    partner: {
      id: user.id, email: user.email, fullName: user.fullName, avatarUrl: user.avatarUrl,
      businessName: user.partnerApplication?.businessName ?? null, applicationStatus: user.partnerApplication?.status ?? null,
    },
  };
}

/** Danh sách cho admin, kèm số poster đang chờ duyệt: { pendingCount, items } */
export async function adminListPosters(query: AdminPosterQuery, now = new Date()) {
  const [items, pendingCount] = await Promise.all([
    posterRepository.findPostersForAdmin(query.status === 'ALL' ? undefined : query.status),
    posterRepository.countPending(),
  ]);
  return { pendingCount, items: items.map((poster) => toAdminPosterDto(poster, now)) };
}

async function lockedAdminPoster(tx: Db, id: string) {
  const owner = await tx.partnerPoster.findUnique({ where: { id }, select: { userId: true } });
  if (!owner) throw new AppError(404, 'POSTER_NOT_FOUND', 'Không tìm thấy poster.');
  await posterRepository.lockUser(tx, owner.userId);
  return posterRepository.findPosterForAdmin(tx, id);
}

export async function removeApprovedPoster(adminId: string, id: string, now = new Date()) {
  return prisma.$transaction(async tx => {
    const poster = await lockedAdminPoster(tx, id);
    if (!poster || poster.status !== 'APPROVED' || poster.endsAt <= now) {
      throw new AppError(409, 'POSTER_NOT_STOPPABLE', 'Poster không còn trong lịch chạy.');
    }
    await posterRepository.updatePoster(tx, id, { status: 'STOPPED' });
    await audit(tx, adminId, 'POSTER_REMOVE', 'PartnerPoster', id, 'remove',
      { status: poster.status }, { status: 'STOPPED', refunded: 0 });
    return toAdminPosterDto((await posterRepository.findPosterForAdmin(tx, id))!, now);
  });
}

async function decide(
  adminId: string, id: string, expected: Date, now: Date,
  decision: { status: 'APPROVED' } | { status: 'REJECTED'; body: PosterRejectBody },
) {
  const { reviewed, refunded } = await prisma.$transaction(async (tx) => {
    const poster = await lockedAdminPoster(tx, id);
    if (!poster) throw new AppError(404, 'POSTER_NOT_FOUND', 'Không tìm thấy poster.');
    if (poster.status !== 'PENDING') throw new AppError(409, 'POSTER_NOT_PENDING', 'Poster không còn ở trạng thái chờ duyệt.');
    // Đối tác sửa tiêu đề, ảnh hay tin liên kết sau khi admin tải danh sách: tải lại để duyệt đúng bản đang có
    if (+poster.updatedAt !== +expected) throw new AppError(409, 'ADMIN_STALE', 'Đối tác vừa sửa poster. Tải lại để xem bản mới.');
    if (decision.status === 'APPROVED' && poster.endsAt <= now) {
      throw new AppError(409, 'POSTER_EXPIRED', 'Poster đã qua ngày kết thúc, không duyệt được nữa.');
    }
    const reject = decision.status === 'REJECTED' ? decision.body : null;
    let refunded = 0;
    if (poster.holdId) {
      if (reject) refunded = await releaseHold(tx, poster.holdId, `Hoàn xu poster bị từ chối "${poster.title}"`, now);
      else await captureHold(tx, poster.holdId);
    }
    await tx.partnerPoster.update({
      where: { id },
      data: {
        status: decision.status, reviewedAt: now, reviewedById: adminId,
        rejectReason: reject?.reason ?? null, rejectNote: reject?.note ?? null,
      },
    });
    await audit(tx, adminId, reject ? 'POSTER_REJECT' : 'POSTER_APPROVE', 'PartnerPoster', id,
      reject ? `${reject.reason}${reject.note ? `: ${reject.note}` : ''}` : 'approve',
      { status: poster.status }, { status: decision.status, rejectReason: reject?.reason ?? null, refunded });
    return { reviewed: toAdminPosterDto((await posterRepository.findPosterForAdmin(tx, id))!, now), refunded };
  });
  // Sau khi commit: báo Đối tác poster được duyệt / bị từ chối (2.10)
  await emit('poster.reviewed', {
    ownerId: reviewed.partner.id, posterId: id, title: reviewed.title, imageUrl: reviewed.imageUrl,
    approved: decision.status === 'APPROVED', reason: reviewed.rejectReason ?? null, note: reviewed.rejectNote ?? null, refunded,
  });
  return reviewed;
}

/** Duyệt poster: xu đang giữ tiêu hẳn. Lỗi 404 POSTER_NOT_FOUND, 409 POSTER_NOT_PENDING | ADMIN_STALE | POSTER_EXPIRED */
export const approvePoster = (adminId: string, id: string, body: PosterApproveBody, now = new Date()) =>
  decide(adminId, id, body.updatedAt, now, { status: 'APPROVED' });

/** Từ chối poster kèm lý do, hoàn xu; lý do OTHER cần ghi chú (400 REJECT_NOTE_REQUIRED) */
export function rejectPoster(adminId: string, id: string, body: PosterRejectBody, now = new Date()) {
  if (body.reason === 'OTHER' && !body.note) throw new AppError(400, 'REJECT_NOTE_REQUIRED', 'Hãy ghi lý do từ chối.', 'note');
  return decide(adminId, id, body.updatedAt, now, { status: 'REJECTED', body });
}
