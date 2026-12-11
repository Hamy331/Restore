import { Prisma } from '@prisma/client';
import { prisma } from '../../../lib/prisma.js';
import { notificationSelect } from '../notification.dto.js';

type Db = Prisma.TransactionClient;

export const findPage = (where: Prisma.NotificationWhereInput, limit: number, skip: number) =>
  prisma.$transaction([
    prisma.notification.findMany({ where, select: notificationSelect, orderBy: [{ createdAt: 'desc' }, { id: 'desc' }], take: limit, skip }),
    prisma.notification.count({ where }),
  ]);

export const countUnread = (userId: string) => prisma.notification.count({ where: { userId, readAt: null } });

export const markRead = (userId: string, id: string, at: Date) =>
  prisma.notification.updateMany({ where: { id, userId, readAt: null }, data: { readAt: at } });

export const markAllRead = (userId: string, at: Date) =>
  prisma.notification.updateMany({ where: { userId, readAt: null }, data: { readAt: at } });

export const exists = (userId: string, id: string) =>
  prisma.notification.count({ where: { id, userId } }).then((count) => count > 0);

export const remove = (userId: string, id: string) => prisma.notification.deleteMany({ where: { id, userId } });

/** Thêm nhiều thông báo; dòng trùng (userId, dedupeKey) bị bỏ qua */
export const createMany = (data: Prisma.NotificationCreateManyInput[], db: Db = prisma) =>
  db.notification.createMany({ data, skipDuplicates: true });

/** Xoá thông báo cũ quá [keep] cái mới nhất của mỗi người trong [userIds] */
export async function trim(userIds: string[], keep: number, db: Db = prisma) {
  for (const userId of userIds) {
    const edge = await db.notification.findFirst({
      where: { userId }, orderBy: [{ createdAt: 'desc' }, { id: 'desc' }], skip: keep, select: { createdAt: true },
    });
    if (edge) await db.notification.deleteMany({ where: { userId, createdAt: { lte: edge.createdAt } } });
  }
}

/* ---------- Đọc dữ liệu cho thông báo hoạt động (mục 3) ---------- */

/** Tên hiển thị của người dùng, chỉ tài khoản còn hoạt động */
export const findActiveUser = (id: string) =>
  prisma.user.findFirst({ where: { id, status: 'ACTIVE' }, select: { id: true, fullName: true, avatarUrl: true } });

export const findListingBrief = (id: string) =>
  prisma.listing.findUnique({ where: { id }, select: { id: true, ownerId: true, title: true, images: true, status: true } });

/** Người theo dõi [ownerId] (tài khoản còn hoạt động, không gồm chính chủ) */
export async function findFollowerIds(ownerId: string) {
  const rows = await prisma.userFollow.findMany({
    where: { followingId: ownerId, followerId: { not: ownerId }, follower: { status: 'ACTIVE' } }, select: { followerId: true },
  });
  return rows.map((row) => row.followerId);
}

/** Người đã lưu tin (tài khoản còn hoạt động, không gồm chủ tin) */
export const findSaverIds = async (listingId: string, ownerId: string) =>
  (await prisma.listingFavorite.findMany({
    where: { listingId, userId: { not: ownerId }, user: { status: 'ACTIVE' } }, select: { userId: true },
  })).map((row) => row.userId);

export const findPost = (id: string) =>
  prisma.feedPost.findUnique({ where: { id }, select: { id: true, authorId: true, text: true, media: true } });

export const findComment = (id: string) =>
  prisma.feedComment.findUnique({ where: { id }, select: { id: true, authorId: true, postId: true, text: true, parentId: true } });

/** Thành viên khác của cuộc trò chuyện và số tin chưa đọc của họ trong cuộc đó */
export async function findChatRecipients(conversationId: string, senderId: string) {
  const members = await prisma.conversationMember.findMany({
    where: { conversationId, userId: { not: senderId }, user: { status: 'ACTIVE' } },
    select: { userId: true, lastReadSequence: true },
  });
  return Promise.all(members.map(async (member) => ({
    userId: member.userId,
    unread: await prisma.message.count({
      where: { conversationId, senderId: { not: member.userId }, sequence: { gt: member.lastReadSequence } },
    }),
  })));
}

/* ---------- Gộp thông báo (notifyGrouped) ---------- */

/** Thông báo của [userId] có khoá chống trùng [dedupeKey] */
export const findByDedupeKey = (userId: string, dedupeKey: string) =>
  prisma.notification.findFirst({
    where: { userId, dedupeKey }, select: { id: true, readAt: true, data: true },
  });

export const update = (id: string, data: Prisma.NotificationUpdateInput) => prisma.notification.update({ where: { id }, data });

/* ---------- Push (notification.push.ts) ---------- */

/** Thông báo chưa push tạo từ [since], cũ trước */
export const findUnpushed = (since: Date, take: number) =>
  prisma.notification.findMany({
    where: { pushedAt: null, createdAt: { gte: since } },
    orderBy: { createdAt: 'asc' },
    take,
    select: { id: true, userId: true, type: true, title: true, body: true, data: true, imageUrl: true, link: true, createdAt: true },
  });

/** Đánh dấu đã push (chỉ dòng chưa ai nhận); trả về số dòng đã đánh dấu */
export const markPushed = (ids: string[], at: Date) =>
  prisma.notification.updateMany({
    where: { id: { in: ids }, pushedAt: null },
    data: { pushedAt: at },
  });

/** Số thông báo chưa đọc theo người dùng */
export const countUnreadByUser = (userIds: string[]) =>
  prisma.notification.groupBy({ by: ['userId'], where: { userId: { in: userIds }, readAt: null }, _count: { _all: true } });

export const findDevices = (userIds: string[]) =>
  prisma.pushDevice.findMany({ where: { userId: { in: userIds } }, select: { token: true, userId: true } });

export const deleteDevicesByToken = (tokens: string[]) => prisma.pushDevice.deleteMany({ where: { token: { in: tokens } } });

/** Lưu token FCM của thiết bị cho người dùng (token đã thuộc người khác thì chuyển sang người này) */
export const upsertDevice = (userId: string, token: string, platform: string) =>
  prisma.pushDevice.upsert({
    where: { token },
    create: { userId, token, platform },
    update: { userId, platform },
    select: { id: true },
  });

export const deleteDevice = (userId: string, token: string) =>
  prisma.pushDevice.deleteMany({ where: { userId, token } });

/* ---------- Tùy chọn push (notification.settings.ts) ---------- */

export const findSettings = (userId: string) =>
  prisma.user.findUnique({ where: { id: userId }, select: { notificationSettings: true } });

export const saveSettings = (userId: string, settings: Prisma.InputJsonValue) =>
  prisma.user.update({ where: { id: userId }, data: { notificationSettings: settings }, select: { id: true } });

export const findSettingsOf = (userIds: string[]) =>
  prisma.user.findMany({ where: { id: { in: userIds } }, select: { id: true, notificationSettings: true } });
