import { ListingCondition, ListingStatus, Prisma, type StoreTier } from '@prisma/client';
import { prisma } from '../../../lib/prisma.js';
import { adminListingSelect, listingSelect, ownerListingSelect, revisionSelect } from '../listing.dto.js';
import type { MineStatus } from '../listing.validator.js';

/** Prisma client hoặc transaction đang chạy */
export type Db = Prisma.TransactionClient;

/** Điều kiện tin được hiển thị công khai: đang bán và chủ tin còn hoạt động */
export const visible = { status: 'AVAILABLE' as const, owner: { status: 'ACTIVE' as const } };

/** Chạy [work] trong một transaction thường (không cần khóa quota) */
export const transaction = <T>(work: (tx: Db) => Promise<T>) => prisma.$transaction(work);

/* ---------- Danh mục, tình trạng ---------- */

export const findActiveCategory = (db: Db, id: string) => db.category.findFirst({ where: { id, active: true } });

/** Mã tin (UUID) theo mã số ngắn trong URL */
export const findIdByShortId = (shortId: number) => prisma.listing.findUnique({ where: { shortId }, select: { id: true } });

export const findCategory = (id: string, db: Db = prisma) => db.category.findUnique({ where: { id } });

export const findConditionPolicy = (db: Db, condition: ListingCondition) =>
  db.conditionPolicy.findUnique({ where: { condition } });

/* ---------- Tin của chủ tin ---------- */

export const createListing = (data: Prisma.ListingUncheckedCreateInput, db: Db = prisma) =>
  db.listing.create({ data, select: ownerListingSelect });

export const findOwned = (id: string, ownerId: string, db: Db = prisma) =>
  db.listing.findFirst({ where: { id, ownerId, status: { not: ListingStatus.DELETED } }, include: { revision: true } });

export const findOwnedDetail = (id: string, ownerId: string) =>
  prisma.listing.findFirst({ where: { id, ownerId, status: { not: ListingStatus.DELETED } }, select: ownerListingSelect });

export const findSelected = (db: Db, id: string) => db.listing.findUniqueOrThrow({ where: { id }, select: ownerListingSelect });

/* ---------- Bản sửa của tin đã duyệt ---------- */

/** Tạo hoặc thay bản sửa của tin, đưa về chờ duyệt */
export const upsertRevision = (db: Db, listingId: string, data: Omit<Prisma.ListingRevisionUncheckedCreateInput, 'listingId'>) =>
  db.listingRevision.upsert({ where: { listingId }, create: { ...data, listingId }, update: data });

/** Đổi ảnh bản sửa khi ảnh vẫn như lúc đọc; trả về số dòng đổi (0 = đã bị đổi) */
export async function updateRevisionImagesIfUnchanged(listingId: string, current: string[], images: string[]) {
  const changed = await prisma.listingRevision.updateMany({
    where: { listingId, images: { equals: current } },
    data: { images, status: 'PENDING', reviewReason: null },
  });
  return changed.count;
}

/** Xóa bản sửa của tin, trả về bản đã xóa (null nếu không có) */
export async function deleteRevision(db: Db, listingId: string) {
  const revision = await db.listingRevision.findUnique({ where: { listingId }, select: { images: true } });
  if (revision) await db.listingRevision.delete({ where: { listingId } });
  return revision;
}

/** Cập nhật khi tin vẫn đúng chủ và đúng trạng thái đã đọc; trả về số dòng đổi (0 = đã bị đổi) */
export async function updateOwnedWhereStatus(db: Db, id: string, ownerId: string,
  status: ListingStatus, data: Prisma.ListingUncheckedUpdateManyInput) {
  const changed = await db.listing.updateMany({ where: { id, ownerId, status }, data });
  return changed.count;
}

export const findOwnedDraft = (id: string, ownerId: string) =>
  prisma.listing.findFirst({ where: { id, ownerId, status: ListingStatus.DRAFT } });

export async function deleteOwnedDraft(id: string, ownerId: string) {
  const deleted = await prisma.listing.deleteMany({ where: { id, ownerId, status: ListingStatus.DRAFT } });
  return deleted.count;
}

/**
 * Tin của tôi theo bộ lọc. EXPIRED = tin ẩn vì hết hạn hiển thị (expiresAt đã qua); HIDDEN = tin tự ẩn hoặc chờ ngày hẹn,
 * không gồm tin hết hạn.
 */
export const findMine = (ownerId: string, status: MineStatus | undefined, skip: number, take: number) => {
  const now = new Date();
  const where: Prisma.ListingWhereInput = status === 'EXPIRED'
    ? { ownerId, status: ListingStatus.HIDDEN, expiresAt: { lte: now } }
    : status === ListingStatus.HIDDEN
      ? { ownerId, status, OR: [{ expiresAt: null }, { expiresAt: { gt: now } }] }
      : { ownerId, status: status ?? { not: ListingStatus.DELETED } };
  // Tin nháp: cái vừa sửa lên đầu để soạn tiếp
  const orderBy = status === ListingStatus.DRAFT
    ? [{ updatedAt: 'desc' as const }, { id: 'desc' as const }]
    : [{ createdAt: 'desc' as const }, { id: 'desc' as const }];
  return prisma.$transaction([
    prisma.listing.findMany({ where, select: ownerListingSelect, orderBy, skip, take }),
    prisma.listing.count({ where }),
  ]);
};

/* ---------- Ảnh ---------- */

/** Đổi danh sách ảnh khi tin chưa bị ai sửa từ lúc đọc; trả về số dòng đổi */
export async function updateImagesIfUnchanged(id: string, ownerId: string, current: { status: ListingStatus; images: string[] },
  images: string[]) {
  const changed = await prisma.listing.updateMany({
    where: { id, ownerId, status: current.status, images: { equals: current.images } },
    data: { images },
  });
  return changed.count;
}

/** Tin chứa ảnh [url], để kiểm tra ai được xem ảnh */
export const isReviewedThumbnail = async (ownerId: string, image: string) =>
  !!await prisma.listingTrade.findFirst({ where: { sellerId: ownerId, image, reviews: { some: { publishedAt: { not: null }, removedAt: null } } },
    select: { conversationId: true } });

export const findByImage = (url: string) =>
  prisma.listing.findFirst({ where: { images: { has: url } }, select: { ownerId: true, status: true, owner: { select: { status: true } } } });

/** Tin có bản sửa chứa ảnh [url] (ảnh mới chưa duyệt: chỉ chủ tin và người duyệt xem được) */
export const findByRevisionImage = (url: string) =>
  prisma.listing.findFirst({ where: { revision: { images: { has: url } } }, select: { ownerId: true } });

/* ---------- Công khai ---------- */

/** Thông tin thêm cho trang chi tiết tin: người bán công khai, danh mục đầy đủ, số tin đang bán, đã lưu chưa */
export const findDetailExtras = (ownerId: string, categoryId: string | null, listingId: string, viewerId?: string) =>
  Promise.all([
    prisma.user.findUnique({
      where: { id: ownerId },
      select: {
        id: true, fullName: true, username: true, avatarUrl: true, status: true,
        ratingAverage: true, ratingCount: true, createdAt: true, lastActiveAt: true,
        _count: { select: { listings: { where: { status: 'SOLD' } } } },
      },
    }),
    categoryId ? prisma.category.findUnique({ where: { id: categoryId } }) : Promise.resolve(null),
    prisma.listing.count({ where: { ownerId, status: 'AVAILABLE' } }),
    viewerId
      ? prisma.listingFavorite.findUnique({ where: { userId_listingId: { userId: viewerId, listingId } }, select: { listingId: true } })
      : Promise.resolve(null),
  ]);

export const findVisible = (id: string) => prisma.listing.findFirst({ where: { ...visible, id }, select: listingSelect });

/** Trạng thái tin (null nếu không có), để báo tin đã bán / không còn hiển thị */
export const findStatus = (id: string) => prisma.listing.findUnique({ where: { id }, select: { status: true } });

/** [userId] đã xem [listingId] trong hôm nay (giờ Việt Nam): xem lại không cộng thêm lượt */
export const viewedToday = async (userId: string, listingId: string) => {
  const rows = await prisma.$queryRaw<{ seen: boolean }[]>`SELECT
      ("viewedAt" AT TIME ZONE 'UTC' AT TIME ZONE 'Asia/Ho_Chi_Minh')::date = (now() AT TIME ZONE 'Asia/Ho_Chi_Minh')::date AS seen
    FROM "ListingRecentView" WHERE "userId"=${userId} AND "listingId"=${listingId}`;
  return rows[0]?.seen ?? false;
};

/** Tăng lượt xem (trừ khi [skipCount]) và trả về lượt xem mới; rỗng nếu tin không còn hiển thị */
/** Cộng 1 lượt xem (trừ chủ tin, người kiểm duyệt) vào tổng và vào ngày hôm nay (giờ Việt Nam) */
export const incrementViewCount = (id: string, skipCount: boolean, viewerId: string) =>
  prisma.$queryRaw<{ viewCount: number }[]>`WITH up AS (
      UPDATE "Listing" SET "viewCount"="viewCount"+
        CASE WHEN ${skipCount} OR "ownerId"=${viewerId} THEN 0 ELSE 1 END
      WHERE id=${id} AND status='AVAILABLE' AND EXISTS(SELECT 1 FROM "User" WHERE id="Listing"."ownerId" AND status='ACTIVE')
      RETURNING id, "viewCount", NOT (${skipCount} OR "ownerId"=${viewerId}) AS counted
    ), daily AS (
      INSERT INTO "ListingViewDaily" ("listingId", "day", "views")
      SELECT id, (now() AT TIME ZONE 'Asia/Ho_Chi_Minh')::date, 1 FROM up WHERE counted
      ON CONFLICT ("listingId", "day") DO UPDATE SET "views" = "ListingViewDaily"."views" + 1
    )
    SELECT "viewCount" FROM up`;

/* ---------- Duyệt tin ---------- */

/** Tin cần đọc khi admin ra quyết định */
export const findForModeration = (tx: Db, id: string) =>
  tx.listing.findUnique({ where: { id }, select: { id: true, ownerId: true, status: true, images: true, updatedAt: true, categoryId: true, subcategoryId: true, condition: true, title: true,
    // description + aiReview: kết luận AI lúc admin quyết định, ghi vào nhật ký để đo độ chính xác của AI
    description: true, aiReview: true,
    price: true, expiresAt: true, startsAt: true, displayDays: true, revision: { select: { ...revisionSelect, aiReview: true } } } });

/** Áp bản sửa vào tin khi tin vẫn đúng trạng thái và bản sửa vẫn đúng updatedAt lúc admin mở; trả về số dòng đổi */
export async function applyRevision(tx: Db, id: string, status: ListingStatus, revisionUpdatedAt: Date,
  data: Prisma.ListingUncheckedUpdateManyInput) {
  const removed = await tx.listingRevision.deleteMany({ where: { listingId: id, status: 'PENDING', updatedAt: revisionUpdatedAt } });
  if (!removed.count) return 0;
  return (await tx.listing.updateMany({ where: { id, status }, data })).count;
}

/** Từ chối bản sửa khi bản sửa vẫn đúng updatedAt lúc admin mở; trả về số dòng đổi */
export async function rejectRevision(tx: Db, id: string, revisionUpdatedAt: Date, reason: string) {
  return (await tx.listingRevision.updateMany({ where: { listingId: id, status: 'PENDING', updatedAt: revisionUpdatedAt },
    data: { status: 'REJECTED', reviewReason: reason } })).count;
}

/** Đổi trạng thái khi tin vẫn đúng trạng thái và updatedAt lúc admin mở; trả về số dòng đổi */
export async function updateWhereVersion(tx: Db, id: string, status: ListingStatus, updatedAt: Date,
  data: { status: ListingStatus; reviewReason: string | null; paidCredits?: number; expiresAt?: Date; startsAt?: Date | null; publishedAt?: Date }) {
  const changed = await tx.listing.updateMany({ where: { id, status, updatedAt }, data });
  return changed.count;
}

/** Cột đang hiển thị để so với bản sửa (ngoài adminListingSelect) */
export const adminCompareSelect = {
  isNegotiable: true, isFree: true, multipleUnits: true, meetUp: true,
  allowSale: true, attributes: true, location: true,
} as const satisfies Prisma.ListingSelect;

/** Người đăng đang dùng gói [tier] (gói hết hạn hoặc chưa bắt đầu tính là PERSONAL) */
function sellerTierWhere(tier: StoreTier, now: Date): Prisma.ListingWhereInput {
  const active = { startsAt: { lte: now }, endsAt: { gt: now } };
  if (tier !== 'PERSONAL') return { owner: { storeSubscription: { is: { ...active, package: { tier } } } } };
  return { owner: { NOT: { storeSubscription: { is: { ...active, package: { tier: { in: ['BASIC', 'GROWING', 'PRO'] } } } } } } };
}

/** aiReview AI nghi là hàng cấm hoặc ảnh không khớp tiêu đề / danh mục */
const SUSPECT: Prisma.ListingWhereInput = { OR: ['SUSPECT', 'MISMATCH'].map((equals) => ({ aiReview: { path: ['verdict'], equals } })) };
const SUSPECT_EDIT: Prisma.ListingRevisionWhereInput = { OR: ['SUSPECT', 'MISMATCH'].map((equals) => ({ aiReview: { path: ['verdict'], equals } })) };

export type AdminListingFilters = { status?: ListingStatus; q?: string; tier?: StoreTier; edit?: 'PENDING'; flagged?: boolean; ai?: boolean; ownerIds?: string[] };

/**
 * Điều kiện lọc của trang quản trị; flagged: tin hoặc bản sửa chờ duyệt bị gắn cờ lúc gửi duyệt;
 * ai: tin hoặc bản sửa chờ duyệt AI nghi là hàng cấm hoặc ảnh không khớp tiêu đề / danh mục
 */
function adminWhere({ status, q, tier, edit, flagged, ai, ownerIds }: AdminListingFilters, now: Date): Prisma.ListingWhereInput {
  const contains = { contains: q, mode: 'insensitive' as const };
  const marks: Prisma.ListingWhereInput[] = [];
  if (flagged) marks.push({ OR: [{ flagged: true }, { revision: { status: 'PENDING', flagged: true } }] });
  if (ai) marks.push({ OR: [SUSPECT, { revision: { status: 'PENDING', ...SUSPECT_EDIT } }] });
  return {
    ...(status ? { status } : {}), ...(edit ? { revision: { status: edit } } : {}), 
    ...(ownerIds ? { ownerId: { in: ownerIds } } : {}),
    ...(marks.length ? { AND: marks } : {}),
    ...(q ? { OR: [{ title: contains }, { owner: { fullName: contains } }, { owner: { email: contains } }] } : {}),
    ...(tier ? sellerTierWhere(tier, now) : {}),
  };
}

/**
 * Trang tin cho admin. Hàng chờ (tin chờ duyệt, bản sửa chờ duyệt) xếp gửi sớm trước để tin cũ không bị chìm;
 * các trạng thái khác mới cập nhật trước. q tìm trong tiêu đề, họ tên hoặc email người đăng.
 */
export function findAdminPage(filters: AdminListingFilters, skip: number, take: number, now = new Date()) {
  const { status, edit } = filters;
  const where = adminWhere(filters, now);
  const orderBy: Prisma.ListingOrderByWithRelationInput[] = edit ? [{ revision: { submittedAt: 'asc' } }, { id: 'asc' }]
    : status === ListingStatus.PENDING ? [{ updatedAt: 'asc' }, { id: 'asc' }] : [{ updatedAt: 'desc' }, { id: 'desc' }];
  return Promise.all([
    prisma.listing.findMany({ where, select: { ...adminListingSelect, ...adminCompareSelect, revision: { select: { ...revisionSelect, flagged: true, aiReview: true } } },
      orderBy, skip, take }),
    prisma.listing.count({ where }),
  ]);
}

export const findAdminListing = (id: string) => prisma.listing.findUnique({ where: { id }, select: adminListingSelect });
export const findOwnerId = (id: string) => prisma.listing.findUnique({ where: { id }, select: { ownerId: true } });

/** Quyết định không duyệt (từ nhật ký quản trị, gồm cả trên bản sửa): từ chối, yêu cầu sửa, gỡ tin */
const STRIKES = { rejected: ['REJECT', 'REJECT_EDIT'], changesRequested: ['REQUEST_CHANGES', 'REQUEST_CHANGES_EDIT'], removed: ['REMOVE'] } as const;
/**
 * Người đăng tái phạm: từ REPEAT_STRIKES lần bị từ chối / gỡ (không tính yêu cầu sửa) trong REPEAT_DAYS ngày gần nhất.
 * ponytail: ngưỡng cố định trong code; cần chỉnh theo vận hành thì chuyển vào cấu hình admin.
 */
export const REPEAT_STRIKES = 3, REPEAT_DAYS = 30;
const SERIOUS = [...STRIKES.rejected, ...STRIKES.removed];
const repeatSince = (now: Date) => new Date(now.getTime() - REPEAT_DAYS * 86_400_000);

/** Số lần theo loại, và recentStrikes: số lần bị từ chối / gỡ trong REPEAT_DAYS ngày gần nhất */
export type SellerHistory = Record<keyof typeof STRIKES, number> & { recentStrikes: number };
export const NO_HISTORY: SellerHistory = { rejected: 0, changesRequested: 0, removed: 0, recentStrikes: 0 };

/**
 * Số lần tin của từng người đăng bị từ chối / yêu cầu sửa / gỡ. Người chưa từng bị thì không có trong Map.
 * Đếm theo AdminAudit.subjectId (chủ tin lúc kiểm duyệt), nên tin đã bị xoá hẳn vẫn được tính.
 */
export async function findSellerHistory(ownerIds: string[], now = new Date()) {
  if (!ownerIds.length) return new Map<string, SellerHistory>();
  const count = (actions: readonly string[]) => Prisma.sql`count(*) FILTER (WHERE a.action IN (${Prisma.join(actions)}))::int`;
  const rows = await prisma.$queryRaw<({ ownerId: string } & SellerHistory)[]>`
    SELECT a."subjectId" AS "ownerId", ${count(STRIKES.rejected)} AS rejected, ${count(STRIKES.changesRequested)} AS "changesRequested",
      ${count(STRIKES.removed)} AS removed,
      count(*) FILTER (WHERE a.action IN (${Prisma.join(SERIOUS)}) AND a."createdAt" >= ${repeatSince(now)})::int AS "recentStrikes"
    FROM "AdminAudit" a
    WHERE a."targetType" = 'LISTING' AND a."subjectId" IN (${Prisma.join([...new Set(ownerIds)])})
      AND a.action IN (${Prisma.join(Object.values(STRIKES).flat())})
    GROUP BY a."subjectId"`;
  return new Map(rows.map(({ ownerId, ...history }) => [ownerId, history]));
}

/** Người đăng tái phạm (xem REPEAT_STRIKES), cho bộ lọc offender của trang quản trị */
export async function findRepeatOffenders(now = new Date()) {
  const rows = await prisma.$queryRaw<{ ownerId: string }[]>`
    SELECT a."subjectId" AS "ownerId" FROM "AdminAudit" a
    WHERE a."targetType" = 'LISTING' AND a."subjectId" IS NOT NULL AND a.action IN (${Prisma.join(SERIOUS)}) AND a."createdAt" >= ${repeatSince(now)}
    GROUP BY a."subjectId" HAVING count(*) >= ${REPEAT_STRIKES}`;
  return rows.map((row) => row.ownerId);
}

/** [actorId] đã từng từ chối / yêu cầu sửa tin này (hoặc bản sửa của tin) chưa */
export const wasRefusedBy = async (actorId: string, listingId: string) => !!(await prisma.adminAudit.findFirst({
  where: { actorId, targetType: 'LISTING', targetId: listingId, action: { in: [...STRIKES.rejected, ...STRIKES.changesRequested] } },
  select: { id: true },
}));

/** 5 quyết định không duyệt gần nhất trên tin của một người đăng, kèm lý do; title null khi tin đã bị xoá */
export const findRecentStrikes = (ownerId: string) => prisma.$queryRaw<
  { listingId: string; title: string | null; action: string; reason: string; createdAt: Date }[]>`
  SELECT a."targetId" AS "listingId", l.title, a.action, a.reason, a."createdAt"
  FROM "AdminAudit" a LEFT JOIN "Listing" l ON l.id = a."targetId"
  WHERE a."targetType" = 'LISTING' AND a."subjectId" = ${ownerId} AND a.action IN (${Prisma.join(Object.values(STRIKES).flat())})
  ORDER BY a."createdAt" DESC LIMIT 5`;

/**
 * Giá thường gặp (median) của từng chuyên mục, tính trên tin đã duyệt có giá (đang hiện, đã ẩn, đặt trước, đã bán).
 * Chuyên mục chưa đủ MIN_SAMPLES tin thì không có trong Map.
 * ponytail: tính lại mỗi lần mở trang (một truy vấn cho các chuyên mục trên trang); chậm thì lưu sẵn theo ngày.
 */
export async function findTypicalPrices(categoryIds: (string | null)[], minSamples: number) {
  const ids = [...new Set(categoryIds.filter((id): id is string => !!id))];
  if (!ids.length) return new Map<string, number>();
  const rows = await prisma.$queryRaw<{ categoryId: string; typical: number }[]>`
    SELECT "categoryId", percentile_cont(0.5) WITHIN GROUP (ORDER BY price)::float8 AS typical
    FROM "Listing"
    WHERE "categoryId" IN (${Prisma.join(ids)}) AND price > 0 AND status IN ('AVAILABLE', 'HIDDEN', 'RESERVED', 'SOLD')
    GROUP BY "categoryId" HAVING count(*) >= ${minSamples}`;
  return new Map(rows.map((row) => [row.categoryId, row.typical]));
}

/* ---------- Vòng đời tin (job) ---------- */

const lifecycleSelect = { id: true, ownerId: true, title: true, images: true, expiresAt: true } as const;

/** Tin khớp [where] cho job vòng đời (hết hạn, nhắc hết hạn, hiện theo lịch) */
export const findForLifecycle = (where: Prisma.ListingWhereInput) => prisma.listing.findMany({ where, select: lifecycleSelect });

/** Đổi một tin nếu vẫn khớp [where] (tin đổi giữa chừng thì không đổi); trả về số dòng đã đổi */
export const updateIfStill = (id: string, where: Prisma.ListingWhereInput, data: Prisma.ListingUncheckedUpdateManyInput) =>
  prisma.listing.updateMany({ where: { ...where, id }, data });

/** Tin của [ownerId] trong chuyên mục [categoryId] có trạng thái trong [statuses] (để chặn đăng trùng) */
export const findOwnInCategory = (db: Db, ownerId: string, categoryId: string, statuses: ListingStatus[], excludeId?: string) =>
  db.listing.findMany({
    where: {
      ownerId, categoryId, ...(excludeId && { id: { not: excludeId } }),
      status: { in: statuses },
    },
    select: { id: true, title: true, status: true, expiresAt: true },
  });

/** Tên và metadata của chuyên mục đang bật */
export const findActiveCategoryMetadata = (id: string) =>
  prisma.category.findFirst({ where: { id, active: true }, select: { name: true, metadata: true } });

/** Tin đang hiển thị của người bán cho trang Boost, sắp hết hạn trước */
export const findPromotable = (db: Db, ownerId: string, take: number) =>
  db.listing.findMany({
    where: { ownerId, status: ListingStatus.AVAILABLE },
    select: { id: true, title: true, price: true, images: true, categoryId: true, viewCount: true,
      expiresAt: true, createdAt: true },
    orderBy: [{ expiresAt: { sort: 'asc', nulls: 'last' } }, { createdAt: 'desc' }],
    take,
  });
