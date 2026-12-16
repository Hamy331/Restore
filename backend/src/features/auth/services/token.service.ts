import { disconnectSession } from '../../chat/services/chat.events.js';
import { createHash, randomUUID, timingSafeEqual } from 'node:crypto';
import jwt, { JwtPayload } from 'jsonwebtoken';
import { Role } from '@prisma/client';
import { getRequiredEnv, getSecuritySecret } from '../../../config/env.js';
import { AppError } from '../../../common/errors/app-error.js';
import * as repository from '../repositories/auth.repository.js';

const ISSUER = 'restore-api';
const AUDIENCE = 'restore-mobile';
const ACCESS_TTL_SECONDS = 15 * 60;
/** Phiên đăng nhập 60 ngày, gia hạn mỗi lần refresh (refresh token xoay vòng) */
const REFRESH_TTL_SECONDS = 60 * 24 * 60 * 60;
export const RESET_TTL_SECONDS = 10 * 60;
/**
 * Token cũ bị dùng lại trong khoảng này sau khi đã đổi: coi là hai tab / hai request refresh cùng lúc
 * (chỉ từ chối). Quá khoảng này: coi như token bị lộ, thu hồi cả chuỗi phiên.
 */
const REUSE_GRACE_MS = 30 * 1000;

/** Những trường của user cần để ký token (khác AuthUser của repository, là user cho middleware) */
type TokenUser = { id: string; email: string; role: Role; authVersion: number };
type TypedPayload = JwtPayload & {
  type?: string;
  email?: string;
  role?: Role;
  authVersion?: number;
};

const hashToken = (token: string) =>
  createHash('sha256').update(token).digest('hex');

const matchesHash = (token: string, storedHash: string) => {
  const candidate = Buffer.from(hashToken(token), 'hex');
  const stored = Buffer.from(storedHash, 'hex');
  return candidate.length === stored.length && timingSafeEqual(candidate, stored);
};

const signAccessToken = (user: TokenUser, sessionId: string) =>
  jwt.sign(
    {
      email: user.email,
      role: user.role,
      authVersion: user.authVersion,
      type: 'access',
      sessionId,
    },
    getRequiredEnv('JWT_SECRET'),
    {
      subject: user.id,
      issuer: ISSUER,
      audience: AUDIENCE,
      expiresIn: ACCESS_TTL_SECONDS,
    },
  );

const buildRefreshToken = (user: TokenUser) => {
  const sessionId = randomUUID();
  const expiresAt = new Date(Date.now() + REFRESH_TTL_SECONDS * 1000);
  const token = jwt.sign(
    { type: 'refresh' },
    getSecuritySecret('JWT_REFRESH_SECRET'),
    {
      subject: user.id,
      jwtid: sessionId,
      issuer: ISSUER,
      audience: AUDIENCE,
      expiresIn: REFRESH_TTL_SECONDS,
    },
  );
  return { sessionId, token, expiresAt, tokenHash: hashToken(token) };
};

/** Cặp token trả cho app: access token ký theo phiên [refresh] vừa lưu */
const sessionTokens = (user: TokenUser, refresh: ReturnType<typeof buildRefreshToken>) => ({
  accessToken: signAccessToken(user, refresh.sessionId),
  refreshToken: refresh.token,
  expiresIn: ACCESS_TTL_SECONDS,
});

const verifyTypedToken = (token: string, secret: string, type: string) => {
  try {
    const payload = jwt.verify(token, secret, {
      issuer: ISSUER,
      audience: AUDIENCE,
    }) as TypedPayload;
    if (payload.type !== type || !payload.sub) throw new Error('Wrong token type');
    return payload;
  } catch {
    throw new AppError(401, 'INVALID_TOKEN', 'Phiên đăng nhập không hợp lệ hoặc đã hết hạn.');
  }
};

export const issueAuthTokens = async (user: TokenUser) => {
  const refresh = buildRefreshToken(user);
  // Đăng nhập mới: bắt đầu một chuỗi phiên mới
  await repository.createSession({
    id: refresh.sessionId,
    userId: user.id,
    tokenHash: refresh.tokenHash,
    expiresAt: refresh.expiresAt,
    familyId: refresh.sessionId,
  });
  return sessionTokens(user, refresh);
};

export const rotateRefreshToken = async (token: string) => {
  const payload = verifyTypedToken(token, getSecuritySecret('JWT_REFRESH_SECRET'), 'refresh');
  if (!payload.jti) throw new AppError(401, 'INVALID_TOKEN', 'Phiên đăng nhập không hợp lệ.');

  const session = await repository.findSessionWithUser(payload.jti);
  const expired = () => new AppError(401, 'INVALID_REFRESH_TOKEN', 'Phiên đăng nhập đã hết hiệu lực.');
  if (
    !session ||
    session.expiresAt <= new Date() ||
    !matchesHash(token, session.tokenHash) ||
    session.user.status !== 'ACTIVE'
  ) {
    throw expired();
  }
  const familyId = session.familyId ?? session.id;
  if (session.revokedAt) {
    // Token thật nhưng đã bị thay (hoặc đã đăng xuất) mà vẫn có người gửi lại: nếu không phải hai request
    // refresh cùng lúc thì có thể token đã bị lộ, thu hồi cả chuỗi để kẻ đang giữ token mới cũng mất phiên
    if (Date.now() - session.revokedAt.getTime() > REUSE_GRACE_MS) {
      const revoked = await repository.revokeSessionFamily(familyId);
      for (const id of revoked) disconnectSession(id);
    }
    throw expired();
  }

  const user = session.user;
  const refresh = buildRefreshToken(user);
  await repository.rotateSession(session.id, {
    id: refresh.sessionId,
    userId: user.id,
    tokenHash: refresh.tokenHash,
    expiresAt: refresh.expiresAt,
    familyId,
  });
  disconnectSession(session.id);
  return sessionTokens(user, refresh);
};

export const revokeRefreshToken = async (token: string) => {
  try {
    const payload = verifyTypedToken(token, getSecuritySecret('JWT_REFRESH_SECRET'), 'refresh');
    if (payload.jti) {
      await repository.revokeSession(payload.jti);
      disconnectSession(payload.jti);
    }
  } catch {
    // Logout is idempotent; local credentials will still be cleared by the client.
  }
};

export const verifyAccessToken = (token: string) => {
  const payload = verifyTypedToken(token, getRequiredEnv('JWT_SECRET'), 'access');
  return {
    userId: payload.sub!,
    exp: payload.exp,
    sessionId: typeof payload.sessionId === 'string' ? payload.sessionId : undefined,
    email: payload.email,
    role: payload.role,
    authVersion: payload.authVersion,
  };
};

/** [resetId]: mã của lượt xác minh OTP đã cấp token này (xem verifyPasswordResetOtp) */
export const issuePasswordResetToken = (user: Pick<TokenUser, 'id' | 'email'>, resetId: string) =>
  jwt.sign(
    { email: user.email, type: 'password-reset' },
    getSecuritySecret('JWT_RESET_SECRET'),
    {
      subject: user.id,
      jwtid: resetId,
      issuer: ISSUER,
      audience: AUDIENCE,
      expiresIn: RESET_TTL_SECONDS,
    },
  );

export const verifyPasswordResetToken = (token: string) => {
  const payload = verifyTypedToken(
    token,
    getSecuritySecret('JWT_RESET_SECRET'),
    'password-reset',
  );
  return { userId: payload.sub!, email: payload.email ?? '', resetId: payload.jti ?? '' };
};
