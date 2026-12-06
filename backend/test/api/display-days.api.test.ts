import assert from 'node:assert/strict';
import { test } from 'node:test';
import { useApi } from './support/context.js';
import { listingBody, PNG } from './support/fixtures.js';

const { ctx } = useApi('display-days');
const DAY = 86_400_000;

/** Thời hạn hiển thị theo gói Business (không mua thêm ngày lúc đăng), ngày hẹn bắt đầu; tắt tự gia hạn cũ */
test('display days: plan days only, scheduled start, auto-extend', async () => {
  const { api, tokens } = ctx;
  const { prisma } = await import('../../src/lib/prisma.js');
  const { autoExtendDueListings, publishScheduledListings } = await import('../../src/modules/listings/services/listing-lifecycle.service.js');
  const token = tokens.buyer;
  const wallet = async () => (await api.get('/credits/wallet', { token })).body.data;
  const approve = async (id: string) => {
    await api.post(`/listings/${id}/images`, { token, raw: PNG, contentType: 'image/png' });
    const pending = await api.get('/listings/admin/pending', { token: tokens.admin });
    const updatedAt = pending.body.data.find((item: { id: string }) => item.id === id).updatedAt;
    return api.post(`/listings/admin/${id}/decision`, { token: tokens.admin, body: { decision: 'APPROVED', updatedAt } });
  };

  const quota = (await api.get('/listings/posting-quota', { token })).body.data;
  const other = quota.categories.find((item: { categoryId: string }) => item.categoryId === 'other');
  assert.deepEqual([other.displayDays, other.extendCredits], [60, 6000]);
  assert.deepEqual([quota.display.displayDays, quota.display.autoExtend], [60, false]);
  assert.deepEqual(quota.display.packs.map((p: { days: number }) => p.days), [15, 30]);

  const tooFar = await api.post('/listings', { token, body: { ...listingBody('Đèn ngủ gốm'), startsAt: new Date(Date.now() + 15 * DAY).toISOString() } });
  assert.deepEqual([tooFar.status, tooFar.body.field], [400, 'startsAt']);

  // App cũ gửi displayDays thì bỏ qua: luôn 60 ngày của gói Miễn phí, không giữ xu; hẹn bắt đầu sau 3 ngày
  const startsAt = new Date(Date.now() + 3 * DAY);
  const created = await api.post('/listings', { token, body: { ...listingBody('Đèn ngủ gốm'), displayDays: 75, startsAt: startsAt.toISOString() } });
  assert.equal(created.status, 201, JSON.stringify(created.body));
  assert.deepEqual([created.body.data.displayDays, created.body.data.paidDays, created.body.data.paidCredits], [60, 0, 0]);
  assert.deepEqual([(await wallet()).available, (await wallet()).held], [0, 0]);

  assert.equal((await approve(created.body.data.id)).status, 200);
  const waiting = (await api.get(`/listings/mine/${created.body.data.id}`, { token })).body.data;
  assert.equal(waiting.status, 'HIDDEN', 'chưa tới ngày hẹn thì chờ');
  assert.equal(new Date(waiting.expiresAt).getTime(), startsAt.getTime() + 60 * DAY);

  assert.equal(await publishScheduledListings(new Date(startsAt.getTime() + 1000)), 1);
  const shown = (await api.get(`/listings/mine/${created.body.data.id}`, { token })).body.data;
  assert.deepEqual([shown.status, shown.startsAt], ['AVAILABLE', null]);

  // Chính sách mới từ chối bật; dọn cờ app cũ mà không gia hạn hay trừ xu.
  const id = created.body.data.id;
  const denied = await api.patch(`/listings/${id}/auto-extend`, { token, body: { enabled: true } });
  assert.equal(denied.body.code, 'AUTO_EXTEND_NOT_AVAILABLE');
  const soon = new Date(Date.now() + 12 * 3_600_000);
  const before = (await wallet()).available;
  await prisma.listing.update({ where: { id }, data: { autoExtend: true, expiresAt: soon } });
  assert.equal(await autoExtendDueListings(), 0);
  const after = (await api.get(`/listings/mine/${id}`, { token })).body.data;
  assert.equal(after.autoExtend, false);
  assert.equal(new Date(after.expiresAt).getTime(), soon.getTime());
  assert.equal((await wallet()).available, before);
});
