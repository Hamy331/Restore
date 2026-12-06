import { Prisma } from '@prisma/client';
import * as repository from '../repositories/profile.repository.js';
import { AppError } from '../../../common/errors/app-error.js';
import { fullName as parseFullName, username as parseUsername } from '../../auth/auth.validator.js';
import { USERNAME_CHANGE_COOLDOWN_DAYS } from '../../auth/auth.type.js';
import { publish } from '../../chat/services/chat.events.js';
import { heartbeat as chatHeartbeat } from '../../chat/services/chat.service.js';
import { isMediaUrl } from '../../media/services/media.service.js';
import { assertProfessional } from '../../commerce/index.js';
import { prisma } from '../../../lib/prisma.js';
import { FirebaseTokenError, verifyFirebaseIdToken, type FirebaseTokenClaims } from '../../../services/firebase-token.service.js';

import { parseProfileAddress, toProfileAddress } from '../profile-address.js';
import { profileSelect } from '../repositories/profile.repository.js';
import { emit } from '../../../common/events/domain-events.js';
const onlineThresholdMs = 2 * 60 * 1000;
type ProfileRow = Prisma.UserGetPayload<{ select: typeof profileSelect }>;
const formatProfile = (user: ProfileRow, followingPartnerCount: number) => ({
  id: user.id,
  fullName: user.fullName,
  username: user.username,
  avatarUrl: user.avatarUrl,
  bio: user.bio,
  ratingAverage: user.ratingAverage,
  ratingCount: user.ratingCount,
  createdAt: user.createdAt,
  followerCount: user._count.followers,
  followingCount: user._count.following,
  /** Số Đối tác đang theo dõi (tab Đối tác của trang Đang theo dõi), đã nằm trong followingCount */
  followingPartnerCount,
  presence: {
    isOnline: !!user.lastActiveAt && Date.now() - new Date(user.lastActiveAt).getTime() < onlineThresholdMs,
    lastActiveAt: user.lastActiveAt,
  },
  /** Đã xác minh số điện thoại bằng OTP (trang công khai chỉ thấy cờ này, không thấy số) */
  phoneVerified: !!user.phoneVerifiedAt,
});

/**
 * Số di động Việt Nam: bỏ khoảng trắng, dấu chấm, gạch, ngoặc; +84 / 84 đổi
 * thành 0; phải đủ 10 số bắt đầu bằng 03, 05, 07, 08, 09. null / rỗng là xoá số.
 */
export function parsePhone(value: unknown): string | null {
  if (value === null || value === undefined) return null;
  if (typeof value !== 'string') {
    throw new AppError(422, 'INVALID_PHONE', 'Số điện thoại không hợp lệ (VD 0901234567).', 'phone');
  }
  const digits = value.replace(/[\s.\-()]/g, '');
  if (!digits) return null;
  const local = digits.replace(/^(\+84|84)(?=[35789]\d{8}$)/, '0');
  if (!/^0[35789]\d{8}$/.test(local)) {
    throw new AppError(422, 'INVALID_PHONE', 'Số điện thoại không hợp lệ (VD 0901234567).', 'phone');
  }
  return local;
}

// [viewerId] khác [id] thì kèm `isFollowing` cho trang hồ sơ công khai.
export const getProfile = async (id: string, viewerId?: string) => {
  const user = await repository.findProfile(id);
  if (!user || user.status !== 'ACTIVE') {
    throw new AppError(404, 'USER_NOT_FOUND', 'Không tìm thấy người dùng.');
  }
  const followingPartnerCount = await repository.countFollowedPartners(id);
  if (!viewerId || viewerId === id) return formatProfile(user, followingPartnerCount);
  const follow = await repository.findFollow(id, viewerId);
  return { ...formatProfile(user, followingPartnerCount), isFollowing: !!follow };
};

const uuidPattern = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/**
 * Trang hồ sơ mở bằng `/u/@tên-người-dùng`: [idOrHandle] là UUID hoặc tên người
 * dùng (có hoặc không có `@` đầu), trả về id người dùng.
 */
export async function resolveUserId(idOrHandle: string) {
  if (uuidPattern.test(idOrHandle)) return idOrHandle;
  const isHandle = idOrHandle.startsWith('@');
  const found = await repository.findIdByUsername(idOrHandle.replace(/^@/, '').toLowerCase());
  if (found) return found.id;
  // Id không phải UUID (dữ liệu mẫu) vẫn tra theo id; `@tên` không có thì 404
  if (isHandle) throw new AppError(404, 'USER_NOT_FOUND', 'Không tìm thấy người dùng.');
  return idOrHandle;
}

export async function getPublicProfile(idOrHandle: string, viewerId: string) {
  const id = await resolveUserId(idOrHandle);
  const result = await repository.findStorefront(id, viewerId);
  if (!result) throw new AppError(404, 'USER_NOT_FOUND', 'Không tìm thấy người dùng.');
  const followingPartnerCount = await repository.countFollowedPartners(id);
  return { ...formatProfile(result.user, followingPartnerCount), isFollowing: result.user.followers.length > 0, storefront: result.storefront };
}

const followPageSize = 20;
export function followPage(value: unknown) {
  if (value === undefined) return 1;
  const page = Number(value);
  if (!Number.isSafeInteger(page) || page < 1) {
    throw new AppError(400, 'INVALID_PAGINATION', 'Trang không hợp lệ.');
  }
  return page;
}

// Danh sách người theo dõi ([kind] = followers) hoặc đang theo dõi của [id].
export const listFollows = async (
  id: string,
  viewerId: string,
  kind: 'followers' | 'following',
  pageValue: unknown,
) => {
  const page = followPage(pageValue);
  const [rows, total] = await repository.findFollows(id, viewerId, kind, page, followPageSize);
  return {
    items: rows.map((row) => {
      const user = kind === 'followers' ? row.follower : row.following;
      return {
        id: user.id, fullName: user.fullName, username: user.username, avatarUrl: user.avatarUrl,
        isFollowing: user.followers.length > 0,
        isMe: user.id === viewerId,
      };
    }),
    hasMore: page * followPageSize < total,
  };
};

const dayMs = 24 * 60 * 60 * 1000;

/**
 * Gửi lại đúng tên đang dùng thì bỏ qua (không kiểm luật mới, không tính là đổi).
 * Tên khác: kiểm luật, và lần đổi trước chưa đủ USERNAME_CHANGE_COOLDOWN_DAYS ngày thì từ chối.
 */
async function applyUsernameChange(
  current: Awaited<ReturnType<typeof repository.findEditState>>, value: unknown, data: Prisma.UserUpdateInput,
) {
  if (typeof value === 'string' && value.trim().toLowerCase() === current?.username) return;
  const username = parseUsername(value);
  const nextChangeAt = current?.usernameChangedAt
    ? new Date(current.usernameChangedAt.getTime() + USERNAME_CHANGE_COOLDOWN_DAYS * dayMs)
    : null;
  if (nextChangeAt && nextChangeAt > new Date()) {
    throw new AppError(422, 'USERNAME_CHANGE_TOO_SOON',
      `Bạn chỉ có thể đổi tên người dùng ${USERNAME_CHANGE_COOLDOWN_DAYS} ngày một lần.`, 'username',
      { nextChangeAt: nextChangeAt.toISOString() });
  }
  data.username = username;
  data.usernameChangedAt = new Date();
}

export const updateProfile = async (id: string, body: unknown) => {
  if (!body || typeof body !== 'object' || Array.isArray(body)) {
    throw new AppError(422, 'INVALID_PROFILE', 'Thông tin hồ sơ không hợp lệ.');
  }
  const input = body as Record<string, unknown>;
  const allowed = ['fullName', 'username', 'bio', 'avatarUrl', 'coverUrl', 'phone', 'address'];
  if (!Object.keys(input).length || Object.keys(input).some((key) => !allowed.includes(key))) {
    throw new AppError(422, 'INVALID_PROFILE_FIELDS', 'Hồ sơ chứa trường không hợp lệ.');
  }
  const data: Prisma.UserUpdateInput = {};
  const current = 'username' in input || 'phone' in input ? await repository.findEditState(id) : null;
  if ('fullName' in input) data.fullName = parseFullName(input.fullName);
  if ('username' in input) await applyUsernameChange(current, input.username, data);
  if ('bio' in input) {
    if (input.bio !== null && (typeof input.bio !== 'string' || input.bio.trim().length > 300)) {
      throw new AppError(422, 'INVALID_BIO', 'Giới thiệu tối đa 300 ký tự.', 'bio');
    }
    data.bio = input.bio === null ? null : (input.bio as string).trim();
  }
  if ('avatarUrl' in input) {
    if (input.avatarUrl !== null && !isMediaUrl(input.avatarUrl, 'avatar') && (typeof input.avatarUrl !== 'string' ||
        input.avatarUrl.length > 2000 || !/^https:\/\//.test(input.avatarUrl))) {
      throw new AppError(422, 'INVALID_AVATAR_URL', 'Ảnh đại diện cần URL HTTPS hợp lệ.', 'avatarUrl');
    }
    data.avatarUrl = input.avatarUrl as string | null;
  }
  // Ảnh bìa trang cá nhân: chỉ người bán Professional còn hạn, ảnh tải qua /media/images?purpose=cover của chính mình
  if ('coverUrl' in input) {
    if (input.coverUrl !== null) {
      await assertProfessional(prisma, id, new Date(), 'Ảnh bìa');
      if (!isMediaUrl(input.coverUrl, 'cover') || !(input.coverUrl as string).includes(`/covers/${id}_`)) {
        throw new AppError(422, 'INVALID_COVER_URL', 'Ảnh bìa không hợp lệ.', 'coverUrl');
      }
    }
    data.coverUrl = input.coverUrl as string | null;
  }
  // Số điện thoại sửa thẳng được (null / chuỗi rỗng để xoá); đổi sang số khác thì mất trạng thái đã xác minh
  if ('phone' in input) {
    const phone = parsePhone(input.phone);
    if (phone !== current?.phone) {
      data.phone = phone;
      data.phoneVerifiedAt = null;
    }
  }
  if ('address' in input) Object.assign(data, parseProfileAddress(input.address));
  try {
    const user = await repository.updateProfile(id, data);
    // Trả kèm email / số điện thoại (chỉ người dùng tự xem) để app cập nhật ngay
    return {
      ...formatProfile(user, await repository.countFollowedPartners(id)),
      email: user.email, phone: user.phone, address: toProfileAddress(user),
    };
  } catch (error) {
    if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
      throw new AppError(409, 'USERNAME_TAKEN', 'Tên người dùng đã được sử dụng.', 'username');
    }
    throw error;
  }
};

/** Token xác minh phải mới (vừa nhập OTP xong), tránh dùng lại token cũ */
const phoneTokenMaxAgeMs = 10 * 60 * 1000;

/**
 * App xác minh số qua OTP của Firebase rồi gửi ID token lên. Số lấy từ token (không tin số app gửi),
 * lưu làm số của tài khoản và đánh dấu đã xác minh. Một số chỉ xác minh cho một tài khoản.
 */
export const verifyPhone = async (id: string, body: unknown) => {
  const idToken = (body as { idToken?: unknown } | null)?.idToken;
  if (typeof idToken !== 'string' || !idToken || idToken.length > 4096) {
    throw new AppError(422, 'INVALID_PHONE_TOKEN', 'Thiếu mã xác minh số điện thoại.', 'idToken');
  }
  let claims: FirebaseTokenClaims;
  try {
    claims = await verifyFirebaseIdToken(idToken);
  } catch (error) {
    if (error instanceof FirebaseTokenError && error.reason !== 'invalid') {
      throw new AppError(503, 'PHONE_VERIFY_UNAVAILABLE', 'Chưa xác minh được số điện thoại lúc này. Vui lòng thử lại sau.');
    }
    throw new AppError(422, 'INVALID_PHONE_TOKEN', 'Mã xác minh không hợp lệ hoặc đã hết hạn. Vui lòng gửi lại mã.', 'idToken');
  }
  if (claims.firebase?.sign_in_provider !== 'phone' || !claims.phone_number
      || Date.now() - claims.auth_time * 1000 > phoneTokenMaxAgeMs) {
    throw new AppError(422, 'INVALID_PHONE_TOKEN', 'Mã xác minh không hợp lệ hoặc đã hết hạn. Vui lòng gửi lại mã.', 'idToken');
  }
  let phone: string | null;
  try {
    phone = parsePhone(claims.phone_number);
  } catch {
    phone = null;
  }
  if (!phone) throw new AppError(422, 'INVALID_PHONE', 'Chỉ xác minh được số di động Việt Nam.', 'phone');
  if (await repository.findOtherVerifiedPhone(id, phone)) {
    throw new AppError(409, 'PHONE_IN_USE', 'Số điện thoại này đã được xác minh cho tài khoản khác.', 'phone');
  }
  const user = await repository.markPhoneVerified(id, phone);
  return { phone: user.phone, phoneVerified: true, phoneVerifiedAt: user.phoneVerifiedAt };
};

export const heartbeat = async (id: string) => {
  const user = await chatHeartbeat(id);
  publish(user.peers, 'presence', {
    userId: id, isOnline: true, lastActiveAt: user.lastActiveAt,
  });
  return { isOnline: true, lastActiveAt: user.lastActiveAt };
};

export const follow = async (selfId: string, targetId: string) => {
  if (selfId === targetId) throw new AppError(422, 'CANNOT_FOLLOW_SELF', 'Không thể theo dõi chính mình.');
  const target = await repository.findTarget(targetId);
  if (!target || target.status !== 'ACTIVE') throw new AppError(404, 'USER_NOT_FOUND', 'Không tìm thấy người dùng.');
  await repository.upsertFollow(selfId, targetId);
  await emit('user.followed', { followerId: selfId, followingId: targetId });
  return { following: true };
};

export const unfollow = async (selfId: string, targetId: string) => {
  await repository.deleteFollow(selfId, targetId);
  return { following: false };
};
