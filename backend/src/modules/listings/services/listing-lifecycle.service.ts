import { ListingStatus } from '@prisma/client';
import { emit } from '../../../common/events/domain-events.js';
import { AppError } from '../../../common/errors/app-error.js';
import { prisma } from '../../../lib/prisma.js';
import { captureListingHold, holdForListing } from '../../credits/index.js';
import { addDays, isExpired, normalizeTitle } from '../listing-lifecycle.js';
import type { Db } from '../repositories/listing.repository.js';

/** Ẩn các tin đang hiển thị đã quá hạn; trả về số tin vừa ẩn */
export async function expireDueListings(now = new Date()) {
  const where = { status: ListingStatus.AVAILABLE, expiresAt: { lte: now } };
  const due = await prisma.listing.findMany({ where, select: { id: true, ownerId: true, title: true, images: true, expiresAt: true } });
  let expired = 0;
  for (const listing of due) {
    // Từng tin một: tin đổi giữa chừng (vừa gia hạn, chủ tin ẩn) thì bỏ qua, không báo nhầm
    const changed = await prisma.listing.updateMany({ where: { ...where, id: listing.id }, data: { status: ListingStatus.HIDDEN } });
    if (!changed.count) continue;
    expired++;
    await emit('listing.expired', { ...listingRef(listing), expiresAt: listing.expiresAt! });
  }
  return expired;
}

const listingRef = (listing: { id: string; ownerId: string; title: string; images: string[] }) =>
  ({ listingId: listing.id, ownerId: listing.ownerId, title: listing.title, image: listing.images[0] ?? null });

/** Nhắc trước khi hết hạn chừng này ngày */
export const EXPIRY_REMINDER_DAYS = 2;

/**
 * Nhắc người bán các tin đang hiển thị còn dưới EXPIRY_REMINDER_DAYS ngày (1.8). Cờ tự gia hạn cũ được dọn trước khi nhắc. Job chạy mỗi 10 phút; mỗi lần hết hạn chỉ nhắc một lần
 * (thông báo chống trùng theo tin + ngày hết hạn, gia hạn xong thì lần hết hạn sau lại được nhắc).
 * Trả về số tin trong khoảng cần nhắc.
 */
export async function remindExpiringListings(now = new Date()) {
  const due = await prisma.listing.findMany({
    where: { status: ListingStatus.AVAILABLE, autoExtend: false, expiresAt: { gt: now, lte: addDays(now, EXPIRY_REMINDER_DAYS) } },
    select: { id: true, ownerId: true, title: true, images: true, expiresAt: true },
  });
  for (const listing of due) {
    const expiresAt = listing.expiresAt!;
    await emit('listing.expiring', {
      listingId: listing.id, ownerId: listing.ownerId, title: listing.title, image: listing.images[0] ?? null,
      expiresAt, daysLeft: Math.max(1, Math.ceil((expiresAt.getTime() - now.getTime()) / 86_400_000)),
    });
  }
  return due.length;
}

/** Hiện các tin đã duyệt tới ngày hẹn bắt đầu (HIDDEN + startsAt đã qua, còn hạn); trả về số tin vừa hiện */
export async function publishScheduledListings(now = new Date()) {
  const where = { status: ListingStatus.HIDDEN, startsAt: { lte: now }, expiresAt: { gt: now } };
  const due = await prisma.listing.findMany({ where, select: { id: true, ownerId: true, title: true, images: true } });
  let published = 0;
  for (const listing of due) {
    // Từng tin một: tin đổi trạng thái giữa chừng (chủ tin ẩn, admin gỡ) thì bỏ qua, không báo nhầm
    const changed = await prisma.listing.updateMany({
      where: { ...where, id: listing.id },
      data: { status: ListingStatus.AVAILABLE, startsAt: null, publishedAt: now },
    });
    if (!changed.count) continue;
    published++;
    await emit('listing.published', { listingId: listing.id, ownerId: listing.ownerId, title: listing.title, image: listing.images[0] ?? null });
  }
  return published;
}

/** Tắt cờ tự gia hạn còn sót từ app cũ; không tự động trừ xu theo chính sách mới. */
export async function autoExtendDueListings() {
  await prisma.listing.updateMany({ where: { autoExtend: true }, data: { autoExtend: false } });
  return 0;
}

/**
 * Trừ hẳn [price] xu cho tin không cần duyệt lại (kích hoạt lại, gia hạn, đẩy tin, Spotlight).
 * [purpose] là việc đang làm, hiện trong lỗi thiếu xu: "Cần N xu để [purpose]".
 */
export async function spendForListing(tx: Db, userId: string, listingId: string, price: number, note: string, purpose: string) {
  if (price <= 0) return;
  await holdForListing(tx, { userId, listingId, amount: price, note: note.slice(0, 200), purpose });
  await captureListingHold(tx, listingId);
}

/** Trạng thái tin đang chiếm chỗ hiển thị: đăng trùng với các tin này bị chặn */
const ACTIVE = new Set<ListingStatus>([ListingStatus.PENDING, ListingStatus.AVAILABLE, ListingStatus.RESERVED]);

/**
 * Chặn đăng tin trùng tiêu đề (đã chuẩn hoá) trong cùng chuyên mục với tin của chính mình.
 * - Trùng tin đang chờ duyệt / hiển thị: 409 DUPLICATE_LISTING.
 * - Trùng tin đã ẩn / hết hạn: 409 DUPLICATE_INACTIVE để app gợi ý kích hoạt lại tin cũ, trừ khi [allowDuplicate].
 */
export async function assertNotDuplicate(tx: Db, ownerId: string, data: { title: string; categoryId: string },
  options: { excludeId?: string; allowDuplicate?: boolean; now: Date }) {
  const title = normalizeTitle(data.title);
  if (!title) return;
  const candidates = await tx.listing.findMany({
    where: {
      ownerId, categoryId: data.categoryId, ...(options.excludeId && { id: { not: options.excludeId } }),
      status: { in: [...ACTIVE, ListingStatus.HIDDEN] },
    },
    select: { id: true, title: true, status: true, expiresAt: true },
  });
  const same = candidates.filter((item) => normalizeTitle(item.title) === title);
  const active = same.find((item) => ACTIVE.has(item.status));
  if (active) {
    throw new AppError(409, 'DUPLICATE_LISTING', 'Bạn đã có tin giống vậy đang hiển thị hoặc chờ duyệt.', 'title',
      { listingId: active.id });
  }
  const inactive = same[0];
  if (inactive && !options.allowDuplicate) {
    throw new AppError(409, 'DUPLICATE_INACTIVE', 'Bạn có tin giống vậy đã ẩn hoặc hết hạn. Kích hoạt lại tin cũ để giữ lượt xem?', 'title',
      { listingId: inactive.id, expired: isExpired(inactive.expiresAt, options.now) });
  }
}
