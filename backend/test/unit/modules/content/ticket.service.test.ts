import assert from 'node:assert/strict';
import test from 'node:test';
import { prisma } from '../../../../src/lib/prisma.js';
import { adminTicketListQuery, adminTicketReplyBody } from '../../../../src/modules/content/content.validator.js';
import { adminWhere } from '../../../../src/modules/content/repositories/ticket.repository.js';
import { adminReply, awaitingAdmin, repliedNotice } from '../../../../src/modules/content/services/ticket.service.js';

const updatedAt = '2026-12-06T08:00:00.000Z';

test('admin reply body: resolve is optional and must be a boolean', () => {
  assert.equal(adminTicketReplyBody.parse({ content: 'Đã xử lý', updatedAt }).resolve, false);
  assert.equal(adminTicketReplyBody.parse({ content: 'Đã xử lý', updatedAt, resolve: true }).resolve, true);
  assert.throws(() => adminTicketReplyBody.parse({ content: 'Đã xử lý', updatedAt, resolve: 'yes' }));
  assert.throws(() => adminTicketReplyBody.parse({ content: 'Đã xử lý', updatedAt, close: true }));
});

test('admin ticket list query: q is trimmed, blank means no search, too long is refused', () => {
  assert.equal(adminTicketListQuery.parse({ q: '  phat@example.com ' }).q, 'phat@example.com');
  assert.equal(adminTicketListQuery.parse({ q: '   ' }).q, undefined);
  assert.equal(adminTicketListQuery.parse({}).q, undefined);
  assert.throws(() => adminTicketListQuery.parse({ q: 'x'.repeat(101) }));
  assert.equal(adminTicketListQuery.parse({ status: 'OPEN', q: 'đăng tin' }).status, 'OPEN');
});

test('admin search matches subject, sender name or email, case-insensitive', () => {
  assert.deepEqual(adminWhere('OPEN'), { status: 'OPEN' });
  const where = adminWhere(undefined, 'Phát');
  const contains = { contains: 'Phát', mode: 'insensitive' };
  assert.deepEqual(where.OR, [{ subject: contains }, { user: { fullName: contains } }, { user: { email: contains } }]);
});

test('a ticket awaits the admin only while open and the last message is from the user', () => {
  assert.equal(awaitingAdmin({ status: 'OPEN', messages: [{ isAdmin: true }, { isAdmin: false }] }), true);
  assert.equal(awaitingAdmin({ status: 'OPEN', messages: [{ isAdmin: false }, { isAdmin: true }] }), false);
  assert.equal(awaitingAdmin({ status: 'RESOLVED', messages: [{ isAdmin: false }] }), false);
  assert.equal(awaitingAdmin({ status: 'OPEN', messages: [] }), false);
});

/** Transaction giả: ghi lại thứ tự ghi DB */
function database(stale = false) {
  const calls: string[] = [];
  const db = {
    supportTicket: {
      updateMany: async () => { calls.push('touch'); return { count: stale ? 0 : 1 }; },
      update: async ({ data }: any) => { calls.push(`status:${data.status}`); return {}; },
      findUnique: async () => ({ userId: 'buyer', subject: 'Không đăng được tin' }),
    },
    supportMessage: { create: async ({ data }: any) => { calls.push(`message:${data.isAdmin}`); return { id: 'm1', ...data }; } },
    adminAudit: { create: async ({ data }: any) => { calls.push(`audit:${data.action}`); return {}; } },
    notification: {
      createMany: async ({ data }: any) => { calls.push(...data.map((n: any) => `notify:${n.userId}:${n.type}:${n.link}`)); return { count: data.length }; },
      findFirst: async () => null,
      deleteMany: async () => ({ count: 0 }),
    },
  };
  return { db, calls };
}

const input = (resolve: boolean) => ({ content: 'Bạn thử cập nhật ứng dụng.', expected: new Date(updatedAt), resolve });

test('admin reply notifies the ticket owner in the same transaction', async (t) => {
  const { db, calls } = database();
  t.mock.method(prisma, '$transaction', async (work: any) => work(db));
  await adminReply('admin', 't1', input(false));
  assert.deepEqual(calls, ['touch', 'message:true', 'audit:REPLY', 'notify:buyer:SUPPORT_REPLIED:/support/tickets/t1']);
});

test('reply and resolve in one call: closes the ticket and writes two audit rows', async (t) => {
  const { db, calls } = database();
  t.mock.method(prisma, '$transaction', async (work: any) => work(db));
  await adminReply('admin', 't1', input(true));
  assert.deepEqual(calls, [
    'touch', 'message:true', 'audit:REPLY', 'status:RESOLVED', 'audit:RESOLVED', 'notify:buyer:SUPPORT_REPLIED:/support/tickets/t1',
  ]);
});

test('a stale reply writes nothing and notifies nobody', async (t) => {
  const { db, calls } = database(true);
  t.mock.method(prisma, '$transaction', async (work: any) => work(db));
  await assert.rejects(adminReply('admin', 't1', input(true)), { code: 'ADMIN_STALE' });
  assert.deepEqual(calls, ['touch']);
});

test('replied notice says whether the ticket was also resolved', () => {
  assert.match(repliedNotice('t1', 'Lỗi đăng tin', true).body, /đã giải quyết/);
  assert.doesNotMatch(repliedNotice('t1', 'Lỗi đăng tin', false).body, /đã giải quyết/);
  assert.deepEqual(repliedNotice('t1', 'Lỗi đăng tin', false).data, { ticketId: 't1', subject: 'Lỗi đăng tin', resolved: false });
});
