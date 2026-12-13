import { disconnectUser } from '../../chat/services/chat.events.js';
import { createHmac, randomInt, randomUUID, timingSafeEqual } from 'node:crypto';
import bcrypt from 'bcrypt';
import { OtpPurpose, Prisma, User } from '@prisma/client';
import { getSecuritySecret } from '../../../config/env.js';
import { AppError } from '../../../common/errors/app-error.js';
import { sendOtpEmail } from '../../../services/email.service.js';
import { FirebaseTokenError, verifyFirebaseIdToken, type FirebaseTokenClaims } from '../../../services/firebase-token.service.js';
import { EMAIL_PATTERN, MAX_EMAIL_LENGTH, USERNAME_PATTERN } from '../auth.type.js';
import * as repository from '../repositories/auth.repository.js';
import * as tokens from './token.service.js';

const OTP_TTL_MS = 5 * 60 * 1000;
const OTP_RESEND_COOLDOWN_MS = 60 * 1000;
const MAX_OTP_ATTEMPTS = 5;
const DUMMY_PASSWORD_HASH = '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi.';

type RegistrationData = {
  email: string;
  password: string;
  username: string;
  fullName: string;
};

const publicUser = (user: User) => ({
  id: user.id,
  email: user.email,
  fullName: user.fullName,
  username: user.username,
  phone: user.phone,
  avatarUrl: user.avatarUrl,
  role: user.role,
  status: user.status,
  ratingAverage: user.ratingAverage,
  ratingCount: user.ratingCount,
  createdAt: user.createdAt,
  updatedAt: user.updatedAt,
});

const makeOtp = () => randomInt(100000, 1000000).toString();
const hashOtp = (userId: string, purpose: OtpPurpose, otp: string) =>
  createHmac('sha256', getSecuritySecret('OTP_SECRET'))
    .update(`${userId}:${purpose}:${otp}`)
    .digest('hex');

const otpMatches = (expectedHash: string, candidateHash: string) => {
  const expected = Buffer.from(expectedHash, 'hex');
  const candidate = Buffer.from(candidateHash, 'hex');
  return expected.length === candidate.length && timingSafeEqual(expected, candidate);
};

/** Còn bao nhiêu ms mới được gửi mã tiếp (<= 0 là gửi được) */
const otpRetryAfter = (lastSentAt: Date | null) =>
  lastSentAt ? OTP_RESEND_COOLDOWN_MS - (Date.now() - lastSentAt.getTime()) : 0;

const assertCanSendOtp = (lastSentAt: Date | null) => {
  const retryAfter = otpRetryAfter(lastSentAt);
  if (retryAfter > 0) {
    throw new AppError(
      429,
      'OTP_RATE_LIMITED',
      `Vui lòng chờ ${Math.ceil(retryAfter / 1000)} giây trước khi yêu cầu mã mới.`,
    );
  }
};

const validateOtpForUser = async (user: User, otp: string, purpose: OtpPurpose) => {
  if (user.otpPurpose !== purpose || !user.otpCode || !user.otpExpires) {
    throw new AppError(400, 'INVALID_OTP', 'Mã OTP không hợp lệ.');
  }
  if (user.otpExpires <= new Date()) {
    throw new AppError(410, 'OTP_EXPIRED', 'Mã OTP đã hết hạn. Vui lòng yêu cầu mã mới.');
  }
  if (user.otpAttempts >= MAX_OTP_ATTEMPTS) {
    throw new AppError(429, 'OTP_ATTEMPTS_EXCEEDED', 'Bạn đã nhập sai quá nhiều lần. Vui lòng yêu cầu mã mới.');
  }
  const candidate = hashOtp(user.id, purpose, otp);
  if (!otpMatches(user.otpCode, candidate)) {
    await repository.incrementOtpAttempts(user.id);
    throw new AppError(400, 'INVALID_OTP', 'Mã OTP không chính xác.');
  }
};

/** Gửi email trước rồi mới lưu mã: gửi lỗi thì mã cũ người dùng đã nhận vẫn dùng được */
const setAndSendOtp = async (user: User, purpose: OtpPurpose) => {
  assertCanSendOtp(user.otpLastSentAt);
  const otp = makeOtp();
  await sendOtpEmail(user.email, otp, purpose === 'REGISTER' ? 'register' : 'forgot-password');
  await repository.setOtp(user.id, {
    otpCode: hashOtp(user.id, purpose, otp),
    otpExpires: new Date(Date.now() + OTP_TTL_MS),
    otpPurpose: purpose,
  });
  await repository.markOtpSent(user.id);
};

/** Dấu lưu ở otpCode khi đã nhập đúng OTP đặt lại mật khẩu: OTP 6 số không bao giờ trùng */
const resetMarker = (resetId: string) => `reset:${resetId}`;

export const loginUser = async (email: string, password: string) => {
  const user = await repository.findUserByEmail(email);
  const matches = await bcrypt.compare(password, user?.password ?? DUMMY_PASSWORD_HASH);
  if (!user || !matches) {
    throw new AppError(401, 'INVALID_CREDENTIALS', 'Email hoặc mật khẩu không chính xác.');
  }
  if (user.status === 'UNVERIFIED') {
    throw new AppError(403, 'EMAIL_NOT_VERIFIED', 'Vui lòng xác minh email trước khi đăng nhập.');
  }
  if (user.status !== 'ACTIVE') {
    throw new AppError(403, 'ACCOUNT_DISABLED', 'Tài khoản đã bị tạm ngưng hoặc vô hiệu hóa.');
  }
  return { user: publicUser(user), ...(await tokens.issueAuthTokens(user)) };
};

export const registerUser = async (data: RegistrationData) => {
  const [emailUser, usernameUser] = await Promise.all([
    repository.findUserByEmail(data.email),
    repository.findUserByUsername(data.username),
  ]);
  if (usernameUser && usernameUser.id !== emailUser?.id) {
    throw new AppError(409, 'USERNAME_TAKEN', 'Tên người dùng đã được sử dụng.', 'username');
  }
  if (emailUser && emailUser.status !== 'UNVERIFIED') {
    throw new AppError(409, 'EMAIL_TAKEN', 'Email đã được sử dụng.', 'email');
  }
  if (emailUser) assertCanSendOtp(emailUser.otpLastSentAt);

  const password = await bcrypt.hash(data.password, 12);
  const otp = makeOtp();
  const otpExpires = new Date(Date.now() + OTP_TTL_MS);
  let user: User;
  if (emailUser) {
    // Đăng ký lại email đang chờ xác minh: gửi email trước, gửi lỗi thì mã cũ vẫn dùng được
    await sendOtpEmail(emailUser.email, otp, 'register');
    user = await repository.updateUnverifiedUser(emailUser.id, {
      username: data.username,
      fullName: data.fullName,
      password,
      otpCode: hashOtp(emailUser.id, 'REGISTER', otp),
      otpExpires,
    });
  } else {
    // Mã OTP băm theo id nên phải tạo tài khoản trước; gửi lỗi thì đăng ký lại sẽ đi nhánh trên
    user = await repository.createUnverifiedUser({ ...data, password, otpCode: '', otpExpires });
    await sendOtpEmail(user.email, otp, 'register');
    await repository.setOtp(user.id, {
      otpCode: hashOtp(user.id, 'REGISTER', otp),
      otpExpires,
      otpPurpose: 'REGISTER',
    });
  }
  await repository.markOtpSent(user.id);
  return { email: user.email, expiresIn: OTP_TTL_MS / 1000 };
};

export const resendRegistrationOtp = async (email: string) => {
  const user = await repository.findUserByEmail(email);
  if (!user) throw new AppError(404, 'ACCOUNT_NOT_FOUND', 'Không tìm thấy tài khoản.');
  if (user.status !== 'UNVERIFIED') {
    throw new AppError(409, 'ALREADY_VERIFIED', 'Tài khoản đã được xác minh.');
  }
  await setAndSendOtp(user, 'REGISTER');
  return { message: 'Mã OTP mới đã được gửi.', expiresIn: OTP_TTL_MS / 1000 };
};

export const verifyRegistrationOtp = async (email: string, otp: string) => {
  const user = await repository.findUserByEmail(email);
  if (!user) throw new AppError(400, 'INVALID_OTP', 'Mã OTP không hợp lệ.');
  if (user.status !== 'UNVERIFIED') {
    throw new AppError(409, 'ALREADY_VERIFIED', 'Tài khoản đã được xác minh.');
  }
  await validateOtpForUser(user, otp, 'REGISTER');
  const updatedUser = await repository.activateUserAndClearOtp(user.id);
  return { user: publicUser(updatedUser), ...(await tokens.issueAuthTokens(updatedUser)) };
};

/**
 * Luôn trả cùng một câu, kể cả khi chưa hết 60 giây chờ gửi lại, để không lộ email nào có tài khoản.
 * Gửi email lỗi vẫn báo 503 để người dùng biết mà thử lại.
 */
export const forgotPassword = async (email: string) => {
  const user = await repository.findUserByEmail(email);
  if (user?.status === 'ACTIVE' && otpRetryAfter(user.otpLastSentAt) <= 0) {
    await setAndSendOtp(user, 'PASSWORD_RESET');
  }
  return {
    message: 'Nếu email tồn tại và đang hoạt động, mã OTP đã được gửi.',
    expiresIn: OTP_TTL_MS / 1000,
  };
};

export const verifyPasswordResetOtp = async (email: string, otp: string) => {
  const user = await repository.findUserByEmail(email);
  if (!user || user.status !== 'ACTIVE') {
    throw new AppError(400, 'INVALID_OTP', 'Mã OTP không hợp lệ.');
  }
  await validateOtpForUser(user, otp, 'PASSWORD_RESET');
  // Nhập đúng thì OTP hết dùng được: thay bằng dấu của phiên đặt lại, sống bằng reset token
  // (10 phút) chứ không theo thời gian còn lại của OTP. Gửi mã mới sẽ ghi đè dấu này nên token cũ mất hiệu lực.
  const resetId = randomUUID();
  const started = await repository.startPasswordReset(user.id, user.otpCode!, {
    otpCode: hashOtp(user.id, 'PASSWORD_RESET', resetMarker(resetId)),
    otpExpires: new Date(Date.now() + tokens.RESET_TTL_SECONDS * 1000),
  });
  if (!started) throw new AppError(400, 'INVALID_OTP', 'Mã OTP không hợp lệ.');
  return { resetToken: tokens.issuePasswordResetToken(user, resetId) };
};

export const resetPassword = async (resetToken: string, newPassword: string) => {
  const payload = tokens.verifyPasswordResetToken(resetToken);
  const user = await repository.findUserByEmail(payload.email);
  if (
    !user ||
    user.id !== payload.userId ||
    user.otpPurpose !== 'PASSWORD_RESET' ||
    !user.otpCode ||
    !user.otpExpires ||
    user.otpExpires <= new Date() ||
    !payload.resetId ||
    !otpMatches(user.otpCode, hashOtp(user.id, 'PASSWORD_RESET', resetMarker(payload.resetId)))
  ) {
    throw new AppError(401, 'INVALID_RESET_SESSION', 'Phiên đặt lại mật khẩu không hợp lệ hoặc đã hết hạn.');
  }
  const password = await bcrypt.hash(newPassword, 12);
  await repository.updatePasswordAndRevokeSessions(user.id, password);
  disconnectUser(user.id);
  return { message: 'Đổi mật khẩu thành công.' };
};

/**
 * Đổi mật khẩu khi đang đăng nhập. Tài khoản đã có mật khẩu phải nhập đúng mật khẩu hiện tại và
 * mật khẩu mới phải khác; tài khoản chỉ đăng nhập Google (password null) được đặt mật khẩu đầu tiên
 * không cần mật khẩu hiện tại. Như đặt lại mật khẩu: tăng authVersion và thu hồi mọi phiên (thiết bị
 * khác bị đăng xuất), rồi cấp phiên mới cho thiết bị đang đổi để khỏi phải đăng nhập lại.
 */
export const changePassword = async (userId: string, currentPassword: string, newPassword: string) => {
  const user = await repository.findUserById(userId);
  if (!user || user.status !== 'ACTIVE') {
    throw new AppError(401, 'ACCOUNT_UNAVAILABLE', 'Tài khoản không còn khả dụng.');
  }
  if (user.password) {
    if (!currentPassword) {
      throw new AppError(422, 'PASSWORD_REQUIRED', 'Vui lòng nhập mật khẩu hiện tại.', 'currentPassword');
    }
    if (!(await bcrypt.compare(currentPassword, user.password))) {
      throw new AppError(400, 'WRONG_PASSWORD', 'Mật khẩu hiện tại không đúng.', 'currentPassword');
    }
    if (newPassword === currentPassword) {
      throw new AppError(422, 'SAME_PASSWORD', 'Mật khẩu mới phải khác mật khẩu hiện tại.', 'newPassword');
    }
  }
  const [updated] = await repository.updatePasswordAndRevokeSessions(user.id, await bcrypt.hash(newPassword, 12));
  disconnectUser(user.id);
  return {
    message: user.password ? 'Đổi mật khẩu thành công.' : 'Đặt mật khẩu thành công.',
    session: await tokens.issueAuthTokens(updated),
  };
};

/** Token Google phải mới (vừa chọn tài khoản xong), tránh dùng lại token cũ */
const GOOGLE_TOKEN_MAX_AGE_MS = 10 * 60 * 1000;
const invalidGoogleToken = () =>
  new AppError(401, 'INVALID_GOOGLE_TOKEN', 'Không xác minh được tài khoản Google. Vui lòng thử lại.');

/** Tên người dùng từ phần trước @ của email, đúng USERNAME_PATTERN; trùng thì thêm số ngẫu nhiên */
const usernameFromEmail = async (email: string) => {
  let base = email.split('@')[0]!.toLowerCase().replace(/[^a-z0-9._]/g, '').replace(/\.{2,}/g, '.')
    .slice(0, 24).replace(/^\.+|\.+$/g, '');
  if (!/[a-z]/.test(base)) base = `user${base}`;
  if (base.length < 3) base = `${base}_rs`;
  for (let attempt = 0; attempt < 8; attempt++) {
    const candidate = attempt === 0 ? base : `${base}_${randomInt(1000, 1000000)}`;
    if (USERNAME_PATTERN.test(candidate) && !(await repository.findUserByUsername(candidate))) return candidate;
  }
  return `user_${randomInt(100000000, 1000000000)}`;
};

/** Họ tên từ Google (2-80 ký tự), thiếu thì lấy phần trước @ của email */
const fullNameFrom = (name: string | undefined, email: string) => {
  const cleaned = (name ?? '').trim().replace(/\s+/g, ' ').slice(0, 80).trim();
  if (cleaned.length >= 2) return cleaned;
  const local = email.split('@')[0]!.slice(0, 80);
  return local.length >= 2 ? local : 'Người dùng RoundStore';
};

const isUniqueViolation = (error: unknown) =>
  error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002';

/**
 * Đăng nhập bằng Google: app đăng nhập Google qua Firebase Authentication rồi gửi ID token lên.
 * Tìm tài khoản theo Google uid đã liên kết, rồi theo email Google đã xác minh (liên kết luôn);
 * chưa có thì tạo tài khoản ACTIVE không mật khẩu. Trả phiên giống đăng nhập bằng mật khẩu.
 */
export const loginWithGoogle = async (idToken: string) => {
  let claims: FirebaseTokenClaims;
  try {
    claims = await verifyFirebaseIdToken(idToken);
  } catch (error) {
    if (error instanceof FirebaseTokenError && error.reason !== 'invalid') {
      throw new AppError(503, 'GOOGLE_SIGN_IN_UNAVAILABLE', 'Chưa đăng nhập bằng Google được lúc này. Vui lòng thử lại sau.');
    }
    throw invalidGoogleToken();
  }
  const email = claims.email?.trim().toLowerCase() ?? '';
  if (claims.firebase?.sign_in_provider !== 'google.com' || claims.email_verified !== true
      || !EMAIL_PATTERN.test(email) || email.length > MAX_EMAIL_LENGTH
      || Date.now() - claims.auth_time * 1000 > GOOGLE_TOKEN_MAX_AGE_MS) {
    throw invalidGoogleToken();
  }

  let user = await repository.findUserByGoogleUid(claims.sub) ?? await repository.findUserByEmail(email);
  if (user?.googleUid && user.googleUid !== claims.sub) {
    throw new AppError(409, 'GOOGLE_ACCOUNT_CONFLICT', 'Email này đã liên kết với một tài khoản Google khác.');
  }
  if (user && user.status !== 'ACTIVE' && user.status !== 'UNVERIFIED') {
    throw new AppError(403, 'ACCOUNT_DISABLED', 'Tài khoản đã bị tạm ngưng hoặc vô hiệu hóa.');
  }

  if (!user) {
    try {
      user = await repository.createGoogleUser({
        email, googleUid: claims.sub, fullName: fullNameFrom(claims.name, email), username: await usernameFromEmail(email),
      });
    } catch (error) {
      // Hai lần bấm cùng lúc: lần kia đã tạo xong tài khoản, đăng nhập vào đó
      if (!isUniqueViolation(error)) throw error;
      user = await repository.findUserByGoogleUid(claims.sub);
      if (!user) throw error;
    }
  } else if (user.status === 'UNVERIFIED') {
    user = await repository.activateWithGoogle(user.id, { googleUid: claims.sub, fullName: fullNameFrom(claims.name, email) });
  } else if (!user.googleUid) {
    user = await repository.linkGoogleAccount(user.id, claims.sub);
  }
  return { user: publicUser(user), ...(await tokens.issueAuthTokens(user)) };
};

export const refreshSession = tokens.rotateRefreshToken;
export const logout = tokens.revokeRefreshToken;

export const getCurrentUser = async (userId: string) => {
  const user = await repository.findPublicUserById(userId);
  if (!user || user.status !== 'ACTIVE') {
    throw new AppError(401, 'ACCOUNT_UNAVAILABLE', 'Tài khoản không còn khả dụng.');
  }
  return user;
};
