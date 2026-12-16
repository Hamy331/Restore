import { releaseExpiredSuspensions } from '../../../lib/account-status.js';
import { AccountStatus, OtpPurpose, Prisma, User } from '@prisma/client';
import { prisma } from '../../../lib/prisma.js';
import { AppError } from '../../../common/errors/app-error.js';

/** Thông tin người dùng được trả cho app (/auth/me, đăng nhập...): không có mật khẩu, OTP, googleUid */
const publicUserSelect = {
  id: true,
  email: true,
  fullName: true,
  username: true,
  phone: true,
  avatarUrl: true,
  role: true,
  status: true,
  ratingAverage: true,
  ratingCount: true,
  createdAt: true,
  updatedAt: true,
} satisfies Prisma.UserSelect;
type PublicUserField = keyof typeof publicUserSelect;
export type PublicUser = Pick<User, PublicUserField>;
const PUBLIC_USER_FIELDS = Object.keys(publicUserSelect) as PublicUserField[];

/** Cắt một User đầy đủ (đã đọc sẵn) về đúng các trường của [publicUserSelect] */
export const toPublicUser = (user: User): PublicUser =>
  Object.fromEntries(PUBLIC_USER_FIELDS.map((field) => [field, user[field]])) as PublicUser;

/** Ghi vào user khi xoá mã OTP (đã dùng xong hoặc không còn cần) */
const CLEARED_OTP = {
  otpCode: null,
  otpExpires: null,
  otpPurpose: null,
  otpAttempts: 0,
  otpLastSentAt: null,
} satisfies Prisma.UserUpdateInput;

/**
 * Đọc user bằng [find]; nếu đang bị đình chỉ mà đã hết hạn thì gỡ đình chỉ rồi đọc lại.
 * Chỉ mở transaction khi thật sự cần, nên request thường chỉ tốn một câu SELECT (pool Supabase rất ít kết nối).
 */
async function releasingExpiredSuspension<U extends { id: string; status: AccountStatus; suspendedUntil: Date | null }>(
  find: () => Promise<U | null>,
) {
  const user = await find();
  if (user?.status !== 'SUSPENDED' || !user.suspendedUntil || user.suspendedUntil > new Date()) return user;
  await releaseExpiredSuspensions(user.id);
  return find();
}

export const findUserByEmail = (email: string) =>
  releasingExpiredSuspension(() => prisma.user.findUnique({ where: { email } }));

export const findUserById = (id: string) => prisma.user.findUnique({ where: { id } });

export const findPublicUserById = (id: string) =>
  prisma.user.findUnique({ where: { id }, select: publicUserSelect });

const authUserSelect = {
  id: true,
  email: true,
  role: true,
  status: true,
  authVersion: true,
  suspendedUntil: true,
  // Thêm các cột hồ sơ để GET /admin/me dùng lại, khỏi đọc user lần nữa
  fullName: true,
  username: true,
  createdAt: true,
  updatedAt: true,
} satisfies Prisma.UserSelect;
export type AuthUser = Prisma.UserGetPayload<{ select: typeof authUserSelect }>;

/** Người dùng cho middleware xác thực (chạy ở mọi request có token) */
export const findAuthUserById = (id: string) =>
  releasingExpiredSuspension(() => prisma.user.findUnique({ where: { id }, select: authUserSelect }));

export const findUserByUsername = (username: string) =>
  prisma.user.findUnique({ where: { username } });

export const findUserByGoogleUid = (googleUid: string) =>
  releasingExpiredSuspension(() => prisma.user.findUnique({ where: { googleUid } }));

export const linkGoogleAccount = (id: string, googleUid: string) =>
  prisma.user.update({ where: { id }, data: { googleUid } });

/**
 * Tài khoản đăng ký dở (chưa xác minh email) mà chủ email đăng nhập bằng Google: Google đã xác minh email
 * nên kích hoạt luôn. Bỏ mật khẩu và họ tên đã nhập lúc đăng ký vì có thể do người khác gõ nhầm / chiếm email.
 */
export const activateWithGoogle = (id: string, data: { googleUid: string; fullName: string }) =>
  prisma.user.update({
    where: { id },
    data: {
      ...data,
      status: 'ACTIVE',
      password: null,
      authVersion: { increment: 1 },
      ...CLEARED_OTP,
    },
  });

export const createGoogleUser = (data: { email: string; username: string; fullName: string; googleUid: string }) =>
  prisma.user.create({ data: { ...data, status: 'ACTIVE' } });

export const createUnverifiedUser = (data: {
  email: string;
  username: string;
  fullName: string;
  password: string;
  otpCode: string;
  otpExpires: Date;
}) =>
  prisma.user.create({
    data: { ...data, status: 'UNVERIFIED', otpPurpose: 'REGISTER' },
  });

/** Đăng ký lại email đang chờ xác minh: ghi thông tin mới và mã OTP vừa gửi */
export const updateUnverifiedUser = (
  id: string,
  data: {
    username: string;
    fullName: string;
    password: string;
    otpCode: string;
    otpExpires: Date;
  },
) =>
  prisma.user.update({
    where: { id },
    data: {
      ...data,
      otpPurpose: 'REGISTER',
      otpAttempts: 0,
      otpLastSentAt: new Date(),
    },
  });

/** Lưu mã OTP vừa gửi qua email (đã băm), đếm lại số lần nhập sai và tính lại 60 giây chờ gửi tiếp */
export const setOtp = (
  id: string,
  data: { otpCode: string; otpExpires: Date; otpPurpose: OtpPurpose },
) =>
  prisma.user.update({
    where: { id },
    data: { ...data, otpAttempts: 0, otpLastSentAt: new Date() },
  });

/**
 * Nhập đúng OTP đặt lại mật khẩu: thay mã OTP [currentCode] bằng dấu của phiên đặt lại [otpCode]
 * (sống tới [otpExpires]). Chỉ đổi khi mã vẫn là [currentCode], nên hai lần xác minh cùng một mã
 * chỉ một lần thành công. Trả false nếu mã đã bị dùng hoặc đã được thay bằng mã mới.
 */
export const startPasswordReset = async (
  id: string,
  currentCode: string,
  data: { otpCode: string; otpExpires: Date },
) => {
  const { count } = await prisma.user.updateMany({
    where: { id, otpCode: currentCode, otpPurpose: 'PASSWORD_RESET' },
    data: { ...data, otpAttempts: 0 },
  });
  return count === 1;
};

export const incrementOtpAttempts = (id: string) =>
  prisma.user.update({ where: { id }, data: { otpAttempts: { increment: 1 } } });

export const activateUserAndClearOtp = (id: string) =>
  prisma.user.update({
    where: { id },
    data: { status: 'ACTIVE', ...CLEARED_OTP },
  });

export const updatePasswordAndRevokeSessions = async (id: string, password: string) =>
  prisma.$transaction([
    prisma.user.update({
      where: { id },
      data: { password, authVersion: { increment: 1 }, ...CLEARED_OTP },
    }),
    prisma.authSession.updateMany({
      where: { userId: id, revokedAt: null },
      data: { revokedAt: new Date() },
    }),
  ]);

export const createSession = (data: {
  id: string;
  userId: string;
  tokenHash: string;
  expiresAt: Date;
  familyId: string;
}) => prisma.authSession.create({ data });

export const findSessionWithUser = (id: string) =>
  prisma.authSession.findUnique({ where: { id }, include: { user: true } });

export const rotateSession = async (
  oldSessionId: string,
  next: { id: string; userId: string; tokenHash: string; expiresAt: Date; familyId: string },
) => {
  await prisma.$transaction(async (tx) => {
    const revoked = await tx.authSession.updateMany({
      where: { id: oldSessionId, revokedAt: null },
      data: { revokedAt: new Date() },
    });
    if (revoked.count !== 1) {
      throw new AppError(401, 'REFRESH_TOKEN_REUSED', 'Phiên đăng nhập đã hết hiệu lực.');
    }
    await tx.authSession.create({ data: next });
  });
};

/**
 * Thu hồi mọi phiên còn hiệu lực của chuỗi [familyId] (phiên cũ chưa có familyId thì id chính là familyId).
 * Trả id các phiên vừa thu hồi để ngắt kết nối realtime của chúng.
 */
export const revokeSessionFamily = async (familyId: string) => {
  const active = await prisma.authSession.findMany({
    where: { OR: [{ familyId }, { id: familyId }], revokedAt: null },
    select: { id: true },
  });
  const ids = active.map((session) => session.id);
  if (ids.length) {
    await prisma.authSession.updateMany({ where: { id: { in: ids }, revokedAt: null }, data: { revokedAt: new Date() } });
  }
  return ids;
};

export const revokeSession = (id: string) =>
  prisma.authSession.updateMany({
    where: { id, revokedAt: null },
    data: { revokedAt: new Date() },
  });
