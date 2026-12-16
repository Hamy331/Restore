import { createHmac, randomInt, timingSafeEqual } from 'node:crypto';
import { OtpPurpose, User } from '@prisma/client';
import { getSecuritySecret } from '../../../config/env.js';
import { AppError } from '../../../common/errors/app-error.js';
import { sendOtpEmail } from '../../../services/email.service.js';
import * as repository from '../repositories/auth.repository.js';

/*
 * Mã OTP 6 số gửi qua email (xác minh email khi đăng ký, quên mật khẩu).
 * Chỉ lưu bản băm HMAC (OTP_SECRET) theo id người dùng + mục đích, nên mã của người này
 * hoặc của mục đích khác không dùng thay được.
 */

/** Mã sống 5 phút */
export const OTP_TTL_MS = 5 * 60 * 1000;
/** Gửi mã xong phải chờ 60 giây mới gửi tiếp */
const OTP_RESEND_COOLDOWN_MS = 60 * 1000;
/** Nhập sai quá 5 lần thì phải xin mã mới */
const MAX_OTP_ATTEMPTS = 5;

export const makeOtp = () => randomInt(100000, 1000000).toString();

export const hashOtp = (userId: string, purpose: OtpPurpose, otp: string) =>
  createHmac('sha256', getSecuritySecret('OTP_SECRET'))
    .update(`${userId}:${purpose}:${otp}`)
    .digest('hex');

/** So hai bản băm, thời gian so không phụ thuộc mã đúng tới đâu */
export const otpMatches = (expectedHash: string, candidateHash: string) => {
  const expected = Buffer.from(expectedHash, 'hex');
  const candidate = Buffer.from(candidateHash, 'hex');
  return expected.length === candidate.length && timingSafeEqual(expected, candidate);
};

/** Còn bao nhiêu ms mới được gửi mã tiếp (<= 0 là gửi được) */
export const otpRetryAfter = (lastSentAt: Date | null) =>
  lastSentAt ? OTP_RESEND_COOLDOWN_MS - (Date.now() - lastSentAt.getTime()) : 0;

/** Chưa hết 60 giây chờ thì báo 429 OTP_RATE_LIMITED */
export const assertCanSendOtp = (lastSentAt: Date | null) => {
  const retryAfter = otpRetryAfter(lastSentAt);
  if (retryAfter > 0) {
    throw new AppError(
      429,
      'OTP_RATE_LIMITED',
      `Vui lòng chờ ${Math.ceil(retryAfter / 1000)} giây trước khi yêu cầu mã mới.`,
    );
  }
};

/** Kiểm tra mã người dùng nhập: đúng mục đích, còn hạn, chưa sai quá số lần; sai thì đếm thêm một lần */
export const validateOtpForUser = async (user: User, otp: string, purpose: OtpPurpose) => {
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

/** Gửi mã mới. Gửi email trước rồi mới lưu mã: gửi lỗi thì mã cũ người dùng đã nhận vẫn dùng được */
export const setAndSendOtp = async (user: User, purpose: OtpPurpose) => {
  assertCanSendOtp(user.otpLastSentAt);
  const otp = makeOtp();
  await sendOtpEmail(user.email, otp, purpose === 'REGISTER' ? 'register' : 'forgot-password');
  await repository.setOtp(user.id, {
    otpCode: hashOtp(user.id, purpose, otp),
    otpExpires: new Date(Date.now() + OTP_TTL_MS),
    otpPurpose: purpose,
  });
};
