import { releaseExpiredSuspensions } from '../../../lib/account-status.js';
import { OtpPurpose, Prisma } from '@prisma/client';
import { prisma } from '../../../lib/prisma.js';
import { AppError } from '../../../common/errors/app-error.js';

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

export const findUserByEmail = async (email: string) => { const user=await prisma.user.findUnique({where:{email}}); if(user?.status==='SUSPENDED'){await releaseExpiredSuspensions(user.id);return prisma.user.findUnique({where:{email}});} return user; };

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

/**
 * Người dùng cho middleware xác thực (chạy ở mọi request có token).
 * Chỉ mở transaction gỡ đình chỉ khi tài khoản thật sự đang bị đình chỉ và đã hết hạn,
 * để request thường chỉ tốn một câu SELECT (pool Supabase rất ít kết nối).
 */
export const findAuthUserById = async (id: string) => {
  const user = await prisma.user.findUnique({ where: { id }, select: authUserSelect });
  if (user?.status !== 'SUSPENDED' || !user.suspendedUntil || user.suspendedUntil > new Date()) return user;
  await releaseExpiredSuspensions(id);
  return prisma.user.findUnique({ where: { id }, select: authUserSelect });
};

export const findUserByUsername = (username: string) =>
  prisma.user.findUnique({ where: { username } });

export const findUserByGoogleUid = async (googleUid: string) => {
  const user = await prisma.user.findUnique({ where: { googleUid } });
  if (user?.status !== 'SUSPENDED') return user;
  await releaseExpiredSuspensions(user.id);
  return prisma.user.findUnique({ where: { googleUid } });
};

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
      otpCode: null,
      otpExpires: null,
      otpPurpose: null,
      otpAttempts: 0,
      otpLastSentAt: null,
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
    },
  });

export const setOtp = (
  id: string,
  data: { otpCode: string; otpExpires: Date; otpPurpose: OtpPurpose },
) =>
  prisma.user.update({
    where: { id },
    data: { ...data, otpAttempts: 0 },
  });

export const markOtpSent = (id: string) =>
  prisma.user.update({ where: { id }, data: { otpLastSentAt: new Date() } });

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
    data: {
      status: 'ACTIVE',
      otpCode: null,
      otpExpires: null,
      otpPurpose: null,
      otpAttempts: 0,
      otpLastSentAt: null,
    },
  });

export const updatePasswordAndRevokeSessions = async (id: string, password: string) =>
  prisma.$transaction([
    prisma.user.update({
      where: { id },
      data: {
        password,
        authVersion: { increment: 1 },
        otpCode: null,
        otpExpires: null,
        otpPurpose: null,
        otpAttempts: 0,
        otpLastSentAt: null,
      },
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
}) => prisma.authSession.create({ data });

export const findSessionWithUser = (id: string) =>
  prisma.authSession.findUnique({ where: { id }, include: { user: true } });

export const rotateSession = async (
  oldSessionId: string,
  next: { id: string; userId: string; tokenHash: string; expiresAt: Date },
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

export const revokeSession = (id: string) =>
  prisma.authSession.updateMany({
    where: { id, revokedAt: null },
    data: { revokedAt: new Date() },
  });
