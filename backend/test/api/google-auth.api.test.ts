import './support/firebase-tokens.js';
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { useApi } from './support/context.js';
import { PASSWORD } from './support/database.js';
import { googleIdToken } from './support/firebase-tokens.js';

const { ctx, expect } = useApi('google-auth');
const prisma = async () => (await import('../../src/lib/prisma.js')).prisma;
const google = (idToken: unknown, headers?: Record<string, string>) =>
  ctx.api.post('/auth/google', { body: { idToken }, headers });

test('google: new account, then the same Google account signs in again', async () => {
  const token = googleIdToken({ uid: 'google-new', email: 'New.Person+shop@Gmail.com', name: '  Người   Mới  ' });
  const first = expect('new account', await google(token));
  assert.equal(first.status, 200);
  const user = first.body.data.user;
  assert.equal(user.email, 'new.person+shop@gmail.com');
  assert.equal(user.username, 'new.personshop');
  assert.equal(user.fullName, 'Người Mới');
  assert.equal(user.status, 'ACTIVE');

  const stored = await (await prisma()).user.findUniqueOrThrow({ where: { id: user.id } });
  assert.equal(stored.googleUid, 'google-new');
  assert.equal(stored.password, null);

  expect('me with google session', await ctx.api.get('/auth/me', { token: first.body.data.accessToken }));
  const again = await google(googleIdToken({ uid: 'google-new', email: 'new.person+shop@gmail.com' }));
  assert.equal(again.status, 200);
  assert.equal(again.body.data.user.id, user.id);
  expect('password login on google-only account', await ctx.api.post('/auth/login', {
    body: { email: 'new.person+shop@gmail.com', password: PASSWORD },
  }));
});

test('google: taken username gets a suffix, short name falls back to the email', async () => {
  const res = await google(googleIdToken({ uid: 'google-buyer-twin', email: 'user_buyer@gmail.com', name: 'A' }));
  assert.equal(res.status, 200);
  assert.match(res.body.data.user.username, /^user_buyer_\d+$/);
  assert.equal(res.body.data.user.fullName, 'user_buyer');
});

test('google: existing password account is linked by verified email', async () => {
  const linked = expect('link existing account', await google(googleIdToken({ uid: 'google-buyer', email: 'user-buyer@restore.test' })));
  assert.equal(linked.body.data.user.id, 'user-buyer');
  const stored = await (await prisma()).user.findUniqueOrThrow({ where: { id: 'user-buyer' } });
  assert.equal(stored.googleUid, 'google-buyer');
  assert.ok(stored.password, 'password is kept');
  assert.equal((await ctx.api.post('/auth/login', { body: { email: 'user-buyer@restore.test', password: PASSWORD } })).status, 200);

  expect('email linked to another google account', await google(googleIdToken({ uid: 'google-other', email: 'user-buyer@restore.test' })));
});

test('google: pending registration is activated without its password', async () => {
  const email = 'pending@restore.test';
  await ctx.api.post('/auth/register', { body: { email, password: PASSWORD, username: 'pending_user', fullName: 'Ai Đó Gõ Nhầm' } });
  const res = expect('activate unverified account', await google(googleIdToken({ uid: 'google-pending', email, name: 'Chủ Email' })));
  assert.equal(res.body.data.user.status, 'ACTIVE');
  assert.equal(res.body.data.user.fullName, 'Chủ Email');
  const stored = await (await prisma()).user.findUniqueOrThrow({ where: { email } });
  assert.equal(stored.password, null);
  assert.equal(stored.otpCode, null);
  assert.equal((await ctx.api.post('/auth/login', { body: { email, password: PASSWORD } })).status, 401);
});

test('google: banned and suspended accounts are refused', async () => {
  expect('banned account', await google(googleIdToken({ uid: 'google-banned', email: 'user-banned@restore.test' })));
  await (await prisma()).user.update({
    where: { id: 'user-seller' },
    data: { status: 'SUSPENDED', suspendedUntil: new Date(Date.now() + 86_400_000), googleUid: 'google-seller' },
  });
  expect('suspended account', await google(googleIdToken({ uid: 'google-seller', email: 'seller@gmail.com' })));
});

test('google: rejected tokens', async () => {
  expect('missing token', await ctx.api.post('/auth/google', { body: {} }));
  expect('malformed token', await google('not-a-jwt'));
  expect('email not verified', await google(googleIdToken({ uid: 'google-x', email: 'x@gmail.com', emailVerified: false })));
  expect('not a google sign in', await google(googleIdToken({ uid: 'google-x', email: 'x@gmail.com', provider: 'password' })));
  expect('no email', await google(googleIdToken({ uid: 'google-x' })));
  expect('stale sign in', await google(googleIdToken({ uid: 'google-x', email: 'x@gmail.com', authAgeSeconds: 11 * 60 })));
  expect('other firebase project', await google(googleIdToken({ uid: 'google-x', email: 'x@gmail.com', project: 'someone-else' })));
  assert.equal(await (await prisma()).user.count({ where: { email: 'x@gmail.com' } }), 0);
});

test('google: admin web gets the refresh token as an httpOnly cookie', async () => {
  const res = await google(googleIdToken({ uid: 'google-admin', email: 'user-admin@restore.test' }), { 'X-Session-Cookie': '1' });
  assert.equal(res.status, 200);
  assert.equal(res.body.data.refreshToken, undefined);
  assert.ok(res.body.data.accessToken);
  assert.match(res.headers.get('set-cookie') ?? '', /restore_refresh=.+HttpOnly/i);
});
