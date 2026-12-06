import './support/firebase-tokens.js';
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { useApi } from './support/context.js';
import { lastOtp } from './support/email-outbox.js';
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

test('auth: forgot and reset password', async () => {
  const { api } = ctx;
  const target = 'user-buyer@restore.test';
  expect('forgot password', await api.post('/auth/forgot-password', { body: { email: target } }));
  expect('forgot password unknown email', await api.post('/auth/forgot-password', { body: { email: 'nobody@restore.test' } }));
  const verified = expect('verify reset otp', await api.post('/auth/verify-otp', { body: { email: target, otp: lastOtp(target) } }));
  expect('reset password', await api.post('/auth/reset-password', { body: { resetToken: verified.body.data?.resetToken, newPassword: 'NewPassword@123' } }));
  expect('login with new password', await api.post('/auth/login', { body: { email: target, password: 'NewPassword@123' } }));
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
