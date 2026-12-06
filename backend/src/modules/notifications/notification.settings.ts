import { prisma } from '../../lib/prisma.js';
import { NOTIFICATION_GROUPS } from './notification.type.js';

/**
 * Tùy chọn push theo nhóm của từng người (trang Cài đặt > Thông báo của app).
 * Tắt một nhóm chỉ bỏ push lên máy; thông báo vẫn ghi vào trang Thông báo trong app.
 *
 * Nhóm: chat (tin nhắn) + các nhóm của Notification (listing, wallet, activity, system).
 * Lưu ở User.notificationSettings dạng { listing: false, ... }; thiếu khoá = bật.
 */
export const PUSH_CATEGORIES = ['chat', ...NOTIFICATION_GROUPS] as const;
export type PushCategory = (typeof PUSH_CATEGORIES)[number];
export type NotificationSettings = Record<PushCategory, boolean>;

/** Đọc cột JSON: chỉ nhận khoá biết trước, giá trị false mới là tắt */
export function settingsOf(stored: unknown): NotificationSettings {
  const raw = stored && typeof stored === 'object' && !Array.isArray(stored) ? stored as Record<string, unknown> : {};
  return Object.fromEntries(PUSH_CATEGORIES.map((key) => [key, raw[key] !== false])) as NotificationSettings;
}

export async function getSettings(userId: string): Promise<NotificationSettings> {
  const user = await prisma.user.findUnique({ where: { id: userId }, select: { notificationSettings: true } });
  return settingsOf(user?.notificationSettings);
}

/** Đổi một vài nhóm, giữ nguyên các nhóm khác; trả về tùy chọn sau khi lưu */
export async function updateSettings(userId: string, changes: Partial<NotificationSettings>) {
  const next = { ...(await getSettings(userId)), ...changes };
  // Chỉ lưu các nhóm đã tắt, cho gọn
  const stored = Object.fromEntries(PUSH_CATEGORIES.filter((key) => !next[key]).map((key) => [key, false]));
  await prisma.user.update({ where: { id: userId }, data: { notificationSettings: stored }, select: { id: true } });
  return next;
}

/** Người trong [userIds] đã tắt push nhóm nào: Map userId → các nhóm đã tắt */
export async function mutedCategories(userIds: string[]): Promise<Map<string, Set<PushCategory>>> {
  if (!userIds.length) return new Map();
  const users = await prisma.user.findMany({ where: { id: { in: userIds } }, select: { id: true, notificationSettings: true } });
  return new Map(users.map((user) => {
    const settings = settingsOf(user.notificationSettings);
    return [user.id, new Set(PUSH_CATEGORIES.filter((key) => !settings[key]))];
  }));
}
