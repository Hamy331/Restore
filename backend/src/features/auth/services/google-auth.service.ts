import { randomInt } from 'node:crypto';
import { Prisma } from '@prisma/client';
import { AppError } from '../../../common/errors/app-error.js';
import { FirebaseTokenError, verifyFirebaseIdToken, type FirebaseTokenClaims } from '../../../services/firebase-token.service.js';
import { EMAIL_PATTERN, MAX_EMAIL_LENGTH, USERNAME_PATTERN } from '../auth.type.js';
import * as repository from '../repositories/auth.repository.js';
import * as tokens from './token.service.js';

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
  return { user: repository.toPublicUser(user), ...(await tokens.issueAuthTokens(user)) };
};
