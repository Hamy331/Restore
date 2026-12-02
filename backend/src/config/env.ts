import { AppError } from '../common/errors/app-error.js';
import { paymentEnvironmentProblems } from '../modules/credits/credit.config.js';
import { validateStorageEnvironment } from '../services/storage.service.js';

export const getRequiredEnv = (name: string): string => {
  const value = process.env[name]?.trim();
  if (!value) throw new Error(`Missing required environment variable: ${name}`);
  return value;
};

export const getSecuritySecret = (name: string): string => {
  const value = process.env[name]?.trim();
  if (value) return value;
  if (process.env.NODE_ENV !== 'production') return getRequiredEnv('JWT_SECRET');
  throw new Error(`Missing required environment variable: ${name}`);
};

/** Web origin được gọi API và mở socket chat (CORS_ORIGINS, cách nhau dấu phẩy). */
export const corsOrigins = () =>
  (process.env.CORS_ORIGINS ?? '').split(',').map((origin) => origin.trim()).filter(Boolean);

/** Production: phải có ít nhất một origin, mỗi origin dạng https://domain[:port], không path, không dấu / cuối. */
export const assertCorsOrigins = (origins: string[]) => {
  if (!origins.length) {
    throw new Error('CORS_ORIGINS is required in production: comma-separated web origins, e.g. https://example.com');
  }
  const invalid = origins.filter((origin) => {
    try {
      const url = new URL(origin);
      return url.protocol !== 'https:' || url.origin !== origin;
    } catch {
      return true;
    }
  });
  if (invalid.length) {
    throw new Error(`CORS_ORIGINS must list https origins without path or trailing slash: ${invalid.join(', ')}`);
  }
};

const assertStrongSecret = (name: string) => {
  if (getRequiredEnv(name).length < 32) {
    throw new Error(`${name} must contain at least 32 characters.`);
  }
};

export const validateEnvironment = () => {
  getRequiredEnv('DATABASE_URL');
  getRequiredEnv('RESEND_API_KEY');
  const from = getRequiredEnv('EMAIL_FROM');
  if (process.env.NODE_ENV === 'production') {
    assertStrongSecret('JWT_SECRET');
    assertStrongSecret('JWT_REFRESH_SECRET');
    assertStrongSecret('JWT_RESET_SECRET');
    assertStrongSecret('OTP_SECRET');
    assertCorsOrigins(corsOrigins());
    const payment = paymentEnvironmentProblems();
    if (payment.length) throw new Error(`Cấu hình thanh toán production chưa đúng:\n - ${payment.join('\n - ')}`);
  } else {
    getRequiredEnv('JWT_SECRET');
  }
  validateStorageEnvironment();

  if (process.env.NODE_ENV === 'production' && from.endsWith('@resend.dev')) {
    throw new Error(
      'EMAIL_FROM must use a verified Resend domain in production; onboarding@resend.dev only supports Resend test recipients.',
    );
  }
};

export const ensureVerifiedEmailSender = (recipient: string) => {
  const from = getRequiredEnv('EMAIL_FROM');
  if (from.endsWith('@resend.dev')) {
    const testRecipient = process.env.RESEND_TEST_RECIPIENT?.trim().toLowerCase();
    if (!testRecipient || testRecipient !== recipient.toLowerCase()) {
      throw new AppError(
        503,
        'EMAIL_PROVIDER_RESTRICTED',
        'Dịch vụ email đang ở chế độ thử nghiệm. Quản trị viên cần xác minh domain Resend và cấu hình EMAIL_FROM trước khi gửi cho người dùng.',
      );
    }
  }
  return from;
};
