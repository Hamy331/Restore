import './support/firebase-tokens.js';
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { useApi } from './support/context.js';
import { prisma } from '../../src/lib/prisma.js';
import bcrypt from 'bcrypt';
import { failNextEmail, lastOtp } from './support/email-outbox.js';
import { PASSWORD } from './support/database.js';
import { googleIdToken } from './support/firebase-tokens.js';

const { ctx, expect } = useApi('auth');
const email = 'new-user@restore.test';

test('auth: register, verify, login, refresh, logout', async () => {
  const { api } = ctx;
  expect('register', await api.post('/auth/register', { body: { email, password: PASSWORD, username: 'new_user', fullName: 'Người Dùng Mới' } }));
  expect('register duplicate', await api.post('/auth/register', { body: { email: 'user-buyer@restore.test', password: PASSWORD, username: 'other_name', fullName: 'Trùng Email' } }));
  expect('login before verify', await api.post('/auth/login', { body: { email, password: PASSWORD } }));
  expect('resend otp too soon', await api.post('/auth/resend-registration-otp', { body: { email } }));
  expect('verify wrong otp', await api.post('/auth/verify-registration-otp', { body: { email, otp: '000000' } }));
  expect('verify otp', await api.post('/auth/verify-registration-otp', { body: { email, otp: lastOtp(email) } }));

  const login = expect('login', await api.post('/auth/login', { body: { email, password: PASSWORD } }));
  expect('login wrong password', await api.post('/auth/login', { body: { email, password: 'Wrong@12345' } }));
  expect('login banned', await api.post('/auth/login', { body: { email: 'user-banned@restore.test', password: PASSWORD } }));
  expect('me', await api.get('/auth/me', { token: login.body.data.accessToken }));
  expect('me without token', await api.get('/auth/me'));

  const refreshed = expect('refresh', await api.post('/auth/refresh', { body: { refreshToken: login.body.data.refreshToken } }));
  expect('refresh reused token', await api.post('/auth/refresh', { body: { refreshToken: login.body.data.refreshToken } }));
  expect('logout', await api.post('/auth/logout', { body: { refreshToken: refreshed.body.data.refreshToken } }));
});

test('auth: reused refresh token revokes its session chain, not other devices', async () => {
  const { api } = ctx;
  const signIn = async () => (await api.post('/auth/login', { body: { email: 'user-seller@restore.test', password: PASSWORD } })).body.data;
  const refresh = (refreshToken: string) => api.post('/auth/refresh', { body: { refreshToken } });
  const phone = await signIn();
  const laptop = await signIn();

  const rotated = await refresh(phone.refreshToken);
  assert.equal(rotated.status, 200);
  // Hai request refresh gần như cùng lúc (hai tab): token cũ bị từ chối nhưng phiên mới vẫn dùng được
  assert.equal((await refresh(phone.refreshToken)).status, 401);
  const next = await refresh(rotated.body.data.refreshToken);
  assert.equal(next.status, 200);

  // Token cũ bị dùng lại sau thời gian chờ: coi như bị lộ, cả chuỗi của điện thoại bị thu hồi
  await prisma.authSession.updateMany({ where: { revokedAt: { not: null } }, data: { revokedAt: new Date(Date.now() - 60_000) } });
  assert.equal((await refresh(rotated.body.data.refreshToken)).status, 401);
  assert.equal((await refresh(next.body.data.refreshToken)).status, 401);
  // Máy khác (chuỗi khác) không bị ảnh hưởng
  assert.equal((await refresh(laptop.refreshToken)).status, 200);
});

test('auth: forgot and reset password', async () => {
  const { api } = ctx;
  const target = 'user-buyer@restore.test';
  expect('forgot password', await api.post('/auth/forgot-password', { body: { email: target } }));
  expect('forgot password unknown email', await api.post('/auth/forgot-password', { body: { email: 'nobody@restore.test' } }));
  const verified = expect('verify reset otp', await api.post('/auth/verify-otp', { body: { email: target, otp: lastOtp(target) } }));
  expect('reset password', await api.post('/auth/reset-password', { body: { resetToken: verified.body.data?.resetToken, newPassword: 'NewPassword@123' } }));
  expect('login with new password', await api.post('/auth/login', { body: { email: target, password: 'NewPassword@123' } }));
});

test('auth: reset session is single-use and outlives the OTP', async () => {
  const { api } = ctx;
  const { prisma } = await import('../../src/lib/prisma.js');
  const target = 'reset-user@restore.test';
  await prisma.user.create({
    data: { id: 'user-reset', email: target, username: 'reset_user', fullName: 'Reset User', status: 'ACTIVE',
      password: await bcrypt.hash(PASSWORD, 4) },
  });
  /** Bỏ qua 60 giây chờ gửi lại mã */
  const skipCooldown = () => prisma.user.update({ where: { email: target }, data: { otpLastSentAt: new Date(Date.now() - 61_000) } });
  const forgot = () => api.post('/auth/forgot-password', { body: { email: target } });
  const verify = (otp: string) => api.post('/auth/verify-otp', { body: { email: target, otp } });
  const reset = (resetToken: string, newPassword: string) => api.post('/auth/reset-password', { body: { resetToken, newPassword } });

  // Bấm gửi lại ngay vẫn trả như email không tồn tại, không lộ tài khoản
  expect('forgot password for reset session', await forgot());
  const firstOtp = lastOtp(target);
  expect('forgot password again before cooldown looks the same', await forgot());
  assert.equal(lastOtp(target), firstOtp, 'không gửi mã mới khi chưa hết 60 giây');

  // Gửi email lỗi thì báo 503 và mã cũ vẫn dùng được
  await skipCooldown();
  failNextEmail();
  expect('forgot password when email delivery fails', await forgot());

  // Nhập OTP khi mã chỉ còn 1 giây: phiên đặt lại sống theo reset token, không theo OTP
  await prisma.user.update({ where: { email: target }, data: { otpExpires: new Date(Date.now() + 1_000) } });
  const first = expect('verify old otp after failed resend', await verify(firstOtp));
  expect('verify same otp twice', await verify(firstOtp));
  await new Promise((resolve) => setTimeout(resolve, 1_500));
  expect('reset after the otp lifetime has passed', await reset(first.body.data.resetToken, 'Another@123'));
  expect('reset token cannot be used twice', await reset(first.body.data.resetToken, 'Third@1234'));
  expect('login after reset session', await api.post('/auth/login', { body: { email: target, password: 'Another@123' } }));

  // Gửi mã mới thì reset token cũ hết hiệu lực
  await skipCooldown();
  await forgot();
  const second = await verify(lastOtp(target));
  await skipCooldown();
  await forgot();
  expect('reset with token from an older code', await reset(second.body.data.resetToken, 'Fourth@1234'));
});

test('auth: change password while signed in', async () => {
  const { api } = ctx;
  const target = 'user-seller@restore.test';
  const signIn = (password: string) => api.post('/auth/login', { body: { email: target, password } });
  const change = (token: string | undefined, body: Record<string, unknown>) =>
    api.post('/auth/change-password', { token, body });
  const device = (await signIn(PASSWORD)).body.data;
  const otherDevice = (await signIn(PASSWORD)).body.data;

  expect('change password without token', await change(undefined, { currentPassword: PASSWORD, newPassword: 'Changed@123' }));
  expect('change password weak new password', await change(device.accessToken, { currentPassword: PASSWORD, newPassword: 'weakpass' }));
  expect('change password missing current password', await change(device.accessToken, { newPassword: 'Changed@123' }));
  expect('change password wrong current password', await change(device.accessToken, { currentPassword: 'Wrong@12345', newPassword: 'Changed@123' }));
  expect('change password same as current', await change(device.accessToken, { currentPassword: PASSWORD, newPassword: PASSWORD }));
  const changed = expect('change password', await change(device.accessToken, { currentPassword: PASSWORD, newPassword: 'Changed@123' }));

  // Mọi phiên cũ bị thu hồi, kể cả của thiết bị đang đổi; thiết bị này dùng phiên mới trả về
  expect('change password old access token revoked', await api.get('/auth/me', { token: device.accessToken }));
  expect('change password other device refresh revoked', await api.post('/auth/refresh', { body: { refreshToken: otherDevice.refreshToken } }));
  expect('change password new session', await api.get('/auth/me', { token: changed.body.data.accessToken }));
  assert.equal((await api.post('/auth/refresh', { body: { refreshToken: changed.body.data.refreshToken } })).status, 200);
  expect('login with old password after change', await signIn(PASSWORD));
  expect('login with changed password', await signIn('Changed@123'));
});

test('auth: Google-only account sets its first password', async () => {
  const { api } = ctx;
  const email = 'google-only@gmail.com';
  const google = await api.post('/auth/google', { body: { idToken: googleIdToken({ uid: 'google-only', email, name: 'Google Only' }) } });
  assert.equal(google.status, 200);
  const token = google.body.data.accessToken;
  assert.equal((await api.get('/users/me', { token })).body.data.hasPassword, false);

  const set = expect('set first password', await api.post('/auth/change-password', { token, body: { newPassword: 'FirstPass@123' } }));
  assert.equal((await api.get('/users/me', { token: set.body.data.accessToken })).body.data.hasPassword, true);
  expect('login with first password', await api.post('/auth/login', { body: { email, password: 'FirstPass@123' } }));
  // Đã có mật khẩu thì lần sau phải nhập mật khẩu hiện tại
  expect('change password after first set needs current password', await api.post('/auth/change-password', {
    token: set.body.data.accessToken, body: { newPassword: 'SecondPass@123' },
  }));
});
