import { randomUUID } from 'node:crypto';
import bcrypt from 'bcrypt';
import { User } from '@prisma/client';
import { AppError } from '../../../common/errors/app-error.js';
import { sendOtpEmail } from '../../../services/email.service.js';
import { disconnectUser } from '../../chat/services/chat.events.js';
import * as repository from '../repositories/auth.repository.js';
import { assertCanSendOtp, hashOtp, makeOtp, OTP_TTL_MS, otpMatches, otpRetryAfter, setAndSendOtp, validateOtpForUser } from './otp.service.js';
import * as tokens from './token.service.js';

/*
 * Đăng nhập / đăng ký bằng email + mật khẩu, xác minh email, quên / đặt lại / đổi mật khẩu.
 * Mã OTP ở otp.service.ts, đăng nhập Google ở google-auth.service.ts, token và phiên ở token.service.ts.
 */

const BCRYPT_ROUNDS = 12;
const hashPassword = (password: string) => bcrypt.hash(password, BCRYPT_ROUNDS);
/** Hash giả để so khi email không tồn tại: thời gian trả lời như email có thật, không đoán được email nào có tài khoản */
const DUMMY_PASSWORD_HASH = '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi.';

type RegistrationData = {
  email: string;
  password: string;
  username: string;
  fullName: string;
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
  return { user: repository.toPublicUser(user), ...(await tokens.issueAuthTokens(user)) };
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

  const password = await hashPassword(data.password);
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
  return { user: repository.toPublicUser(updatedUser), ...(await tokens.issueAuthTokens(updatedUser)) };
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
  const password = await hashPassword(newPassword);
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
  const [updated] = await repository.updatePasswordAndRevokeSessions(user.id, await hashPassword(newPassword));
  disconnectUser(user.id);
  return {
    message: user.password ? 'Đổi mật khẩu thành công.' : 'Đặt mật khẩu thành công.',
    session: await tokens.issueAuthTokens(updated),
  };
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
