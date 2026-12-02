import { generateKeyPairSync } from 'node:crypto';
import jwt from 'jsonwebtoken';

/**
 * ID token Firebase giả cho test: tự tạo cặp khoá RSA, chặn request lấy khoá công khai của Google
 * và trả khoá của test, nên backend kiểm chữ ký thật mà không cần Firebase.
 */
export const FIREBASE_TEST_PROJECT = 'restore-test';
process.env.FIREBASE_PROJECT_ID = FIREBASE_TEST_PROJECT;

const KID = 'test-key';
const { privateKey, publicKey } = generateKeyPairSync('rsa', { modulusLength: 2048 });
const publicPem = publicKey.export({ type: 'spki', format: 'pem' }).toString();
const CERTS_URL = 'https://www.googleapis.com/robot/v1/metadata/x509/securetoken@system.gserviceaccount.com';

const realFetch = globalThis.fetch;
globalThis.fetch = (async (input: RequestInfo | URL, init?: RequestInit) => {
  const url = typeof input === 'string' ? input : input instanceof URL ? input.href : input.url;
  if (url === CERTS_URL) {
    return new Response(JSON.stringify({ [KID]: publicPem }), {
      status: 200, headers: { 'content-type': 'application/json', 'cache-control': 'public, max-age=3600' },
    });
  }
  return realFetch(input, init);
}) as typeof fetch;

type GoogleTokenOptions = {
  uid: string;
  email?: string;
  emailVerified?: boolean;
  name?: string;
  provider?: string;
  /** Số giây trước lúc ký mà người dùng đăng nhập (mặc định vừa đăng nhập) */
  authAgeSeconds?: number;
  project?: string;
};

/** ID token như Firebase cấp sau khi đăng nhập bằng Google */
export function googleIdToken(options: GoogleTokenOptions) {
  const now = Math.floor(Date.now() / 1000);
  const project = options.project ?? FIREBASE_TEST_PROJECT;
  return jwt.sign(
    {
      name: options.name,
      email: options.email,
      email_verified: options.emailVerified ?? true,
      auth_time: now - (options.authAgeSeconds ?? 0),
      firebase: { sign_in_provider: options.provider ?? 'google.com', identities: {} },
    },
    privateKey,
    {
      algorithm: 'RS256', keyid: KID, subject: options.uid, audience: project,
      issuer: `https://securetoken.google.com/${project}`, expiresIn: 3600,
    },
  );
}
