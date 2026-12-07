import assert from 'node:assert/strict';
import { mkdtempSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { test } from 'node:test';
import { useApi } from './support/context.js';

process.env.STORAGE_DISK_ROOT = mkdtempSync(path.join(tmpdir(), 'restore-posters-'));

const { ctx, expect } = useApi('partner-posters');
const DAY = 86_400_000;
const PNG = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 0]);

/**
 * Poster Đối tác: gói 3 / 7 / 14 ngày trả xu, 5 chỗ trang chủ ai đặt trước giữ trước (hai người đặt chỗ cuối cùng lúc thì
 * một người nhận POSTER_SLOT_FULL và không mất xu), giữ xu khi gửi, tiêu khi duyệt, hoàn khi từ chối / hủy trước ngày chạy,
 * dừng khi đang chạy không hoàn; poster phải kết thúc trước hạn Professional và gói Business (1 xu = 1 đ).
 */
test('partner posters: packages, home slots, race, credits, review, stop', async () => {
  const { api, tokens } = ctx;
  const { prisma } = await import('../../src/lib/prisma.js');
  const later = (days: number) => new Date(Date.now() + days * DAY);
  const base = await prisma.user.findUniqueOrThrow({ where: { id: 'user-seller' } });

  // Hai Đối tác: user-seller và user-partner2 (Professional và gói Basic còn 60 ngày, hồ sơ đã duyệt, 2.000.000 xu)
  await prisma.user.create({ data: { id: 'user-partner2', email: 'user-partner2@restore.test', fullName: 'Đối tác 2', username: 'user_partner2',
    password: base.password, status: 'ACTIVE', role: 'USER', phoneVerifiedAt: new Date() } });
  for (const [index, userId] of ['user-seller', 'user-partner2'].entries()) {
    await prisma.professionalSubscription.create({ data: { userId, paidUntil: later(60) } });
    await prisma.storeSubscription.create({ data: { userId, packageId: 'basic', startsAt: new Date(), endsAt: later(60) } });
    await prisma.partnerApplication.create({ data: {
      userId, status: 'APPROVED', businessName: `Đối tác ${index + 1}`, taxCode: `031234567${index}`, documentUrls: [],
      warrantyMonths: 3, returnDays: 7, termsVersion: '2026-12-partner', approvedAt: new Date(),
    } });
    await prisma.creditTransaction.create({ data: { userId, type: 'TOPUP', bucket: 'PAID', amount: 2_000_000 } });
  }
  const partner2 = (await api.post('/auth/login', { body: { email: 'user-partner2@restore.test', password: 'Password@123' } })).body.data.accessToken as string;
  const credits = async (userId: string) =>
    (await prisma.creditTransaction.aggregate({ where: { userId }, _sum: { amount: true } }))._sum.amount ?? 0;
  const upload = async (token: string) => {
    const res = await api.post('/media/images?purpose=poster', { token, raw: PNG, contentType: 'image/png' });
    assert.equal(res.status, 201, JSON.stringify(res.body));
    return res.body.data.imageUrl as string;
  };
  const sellerImage = await upload(tokens.seller);
  const partner2Image = await upload(partner2);
  const send = (token: string, extra: Record<string, unknown> = {}) => api.post('/partners/me/posters', {
    token, body: { title: 'Sale cuối tuần', imageUrl: token === partner2 ? partner2Image : sellerImage, days: 7, ...extra },
  });
  // Admin duyệt / từ chối kèm updatedAt mới nhất của poster
  const version = async (id: string) =>
    ({ updatedAt: (await prisma.partnerPoster.findUniqueOrThrow({ where: { id } })).updatedAt.toISOString() });
  const approve = async (id: string) => api.post(`/admin/partner-posters/${id}/approve`, { token: tokens.admin, body: await version(id) });

  // Gói và hạn mức
  const mine = await api.get('/partners/me/posters', { token: tokens.seller });
  expect('booking packages and limits', mine);
  assert.equal(mine.status, 200, JSON.stringify(mine.body));
  assert.deepEqual(mine.body.data.packages, [{ days: 3, price: 150_000 }, { days: 7, price: 315_000 }, { days: 14, price: 560_000 }]);
  assert.deepEqual(mine.body.data.limits, {
    activeLimit: 2, monthlyLimit: 4, usedThisMonth: 0, slotsInUse: 0, homeSlots: 5, maxLeadDays: 14, cooldownUntil: null,
  });

  // Không phải Đối tác / đầu vào sai
  assert.equal((await api.post('/partners/me/posters', { token: tokens.buyer, body: { title: 'x', imageUrl: await upload(tokens.buyer), days: 3 } })).body.code, 'PARTNER_REQUIRED');
  assert.equal((await send(tokens.seller, { imageUrl: partner2Image })).body.code, 'INVALID_IMAGE_URL', 'ảnh của người khác');
  assert.equal((await send(tokens.seller, { days: 5 })).status, 400, 'chỉ gói 3 / 7 / 14 ngày');
  assert.equal((await send(tokens.seller, { startsAt: later(15).toISOString() })).body.code, 'POSTER_START_TOO_LATE');
  assert.equal((await send(tokens.seller, { listingId: 'nope' })).body.code, 'POSTER_LISTING_INVALID');
  await prisma.professionalSubscription.update({ where: { userId: 'user-seller' }, data: { paidUntil: later(10) } });
  assert.equal((await send(tokens.seller, { days: 14 })).body.code, 'POSTER_AFTER_PROFESSIONAL', 'phải kết thúc trước hạn Professional');
  await prisma.professionalSubscription.update({ where: { userId: 'user-seller' }, data: { paidUntil: later(60) } });

  // 3 chỗ đã có người giữ (poster của tài khoản khác) → còn 2 chỗ
  await prisma.partnerPoster.createMany({ data: Array.from({ length: 3 }, (_, index) => ({
    id: `poster-filler-${index}`, userId: 'user-admin', title: 'Giữ chỗ', imageUrl: '/api/v1/media/posters/x.png', status: 'APPROVED' as const,
    startsAt: later(-1), endsAt: later(5), days: 7, priceCredits: 0,
  })) });

  const a = await send(tokens.seller, { listingId: 'listing-1' });
  assert.equal(a.status, 201, JSON.stringify(a.body));
  assert.deepEqual([a.body.data.state, a.body.data.priceCredits, a.body.data.listing.id], ['PENDING', 315_000, 'listing-1']);
  assert.equal(await credits('user-seller'), 2_000_000 - 315_000, 'giữ xu khi gửi');

  const free = await api.get('/partners/me/posters/availability?days=3', { token: tokens.seller });
  assert.deepEqual([free.body.data.available, free.body.data.price], [true, 150_000]);

  // Chỗ cuối cùng: hai Đối tác đặt cùng lúc, đúng một người được, người kia không mất xu
  const [first, second] = await Promise.all([send(tokens.seller, { days: 3 }), send(partner2, { days: 3 })]);
  const results = [first, second].map((res) => [res.status, res.body.code ?? null]);
  assert.deepEqual(results.map(([status]) => status).sort(), [201, 409], JSON.stringify(results));
  const loser = first.status === 409 ? first : second;
  const winner = first.status === 201 ? first : second;
  assert.equal(loser.body.code, 'POSTER_SLOT_FULL');
  assert.ok(new Date(loser.body.details.nextStartsAt).getTime() > Date.now(), 'gợi ý ngày còn chỗ');
  const loserId = loser === first ? 'user-seller' : 'user-partner2';
  assert.equal(await credits(loserId), loserId === 'user-seller' ? 2_000_000 - 315_000 : 2_000_000, 'người thua không bị trừ xu');
  const full = await api.get('/partners/me/posters/availability?days=3', { token: partner2 });
  assert.deepEqual([full.body.data.available, full.body.data.nextStartsAt], [false, loser.body.details.nextStartsAt]);

  // Admin duyệt (tiêu xu) / từ chối (hoàn xu)
  assert.equal((await api.get('/admin/partner-posters', { token: tokens.seller })).status, 403);
  const queue = await api.get('/admin/partner-posters', { token: tokens.admin });
  assert.equal(queue.status, 200, JSON.stringify(queue.body));
  assert.deepEqual(queue.body.data.items.map((item: { id: string }) => item.id), [a.body.data.id, winner.body.data.id]);
  assert.equal(queue.body.data.items[0].partner.businessName, 'Đối tác 1');
  // Đối tác sửa poster sau khi admin tải danh sách: duyệt theo bản cũ thì 409 ADMIN_STALE
  const seen = { updatedAt: queue.body.data.items[0].updatedAt };
  const edited = await api.patch(`/partners/me/posters/${a.body.data.id}`, { token: tokens.seller, body: { title: 'Sale cuối tuần mới' } });
  assert.equal(edited.status, 200, JSON.stringify(edited.body));
  assert.equal((await api.post(`/admin/partner-posters/${a.body.data.id}/approve`, { token: tokens.admin, body: seen })).body.code, 'ADMIN_STALE');
  const approved = await approve(a.body.data.id);
  assert.deepEqual([approved.status, approved.body.data.state], [200, 'RUNNING']);
  assert.equal((await approve(a.body.data.id)).body.code, 'POSTER_NOT_PENDING');
  const winnerId = winner === first ? 'user-seller' : 'user-partner2';
  const before = await credits(winnerId);
  const reject = async (id: string, body: Record<string, unknown>) =>
    api.post(`/admin/partner-posters/${id}/reject`, { token: tokens.admin, body: { ...body, ...await version(id) } });
  assert.equal((await reject(winner.body.data.id, { reason: 'OTHER' })).body.code, 'REJECT_NOTE_REQUIRED');
  assert.equal((await reject(winner.body.data.id, { reason: 'WRONG_SIZE' })).body.data.state, 'REJECTED');
  assert.equal(await credits(winnerId), before + 150_000, 'từ chối thì hoàn xu');

  // Poster đang chạy hiện ở trang chủ / trang cá nhân (poster của tài khoản không phải Đối tác thì không)
  const hero = (await api.get('/home/banners')).body.data;
  assert.deepEqual(hero.filter((item: { sponsored?: boolean }) => item.sponsored), [{
    id: a.body.data.id, imageUrl: a.body.data.imageUrl, route: '/listings/listing-1', sponsored: true,
  }]);
  assert.equal(hero.at(-1).id, a.body.data.id);
  const running = await api.get('/partners/posters');
  assert.deepEqual(running.body.data.map((item: { id: string; listingId: string; partner: { id: string } }) =>
    [item.id, item.listingId, item.partner.id]), [[a.body.data.id, 'listing-1', 'user-seller']]);
  assert.deepEqual((await api.get('/users/user-seller', { token: tokens.buyer })).body.data.storefront.posters
    .map((item: { id: string }) => item.id), [a.body.data.id]);

  // Lên lịch rồi hủy trước ngày chạy: hoàn đủ xu
  const scheduled = await send(tokens.seller, { startsAt: later(8).toISOString(), days: 3 });
  assert.equal(scheduled.status, 201, JSON.stringify(scheduled.body));
  assert.equal((await approve(scheduled.body.data.id)).body.data.state, 'SCHEDULED');
  const beforeCancel = await credits('user-seller');
  const cancelled = await api.post(`/partners/me/posters/${scheduled.body.data.id}/stop`, { token: tokens.seller });
  assert.deepEqual([cancelled.body.data.poster.state, cancelled.body.data.refunded], ['STOPPED', 150_000]);
  assert.equal(await credits('user-seller'), beforeCancel + 150_000);

  // Không gia hạn poster: chỉ sửa nội dung khi còn chờ duyệt
  assert.equal((await api.patch(`/partners/me/posters/${a.body.data.id}`, { token: tokens.seller, body: { title: 'Mới' } })).body.code, 'POSTER_NOT_EDITABLE');
  assert.equal((await api.patch(`/partners/me/posters/${a.body.data.id}`, { token: tokens.seller, body: { days: 14 } })).status, 400);

  // Dừng poster đang chạy: không hoàn xu, gỡ khỏi trang chủ
  const stopped = await api.post(`/partners/me/posters/${a.body.data.id}/stop`, { token: tokens.seller });
  assert.deepEqual([stopped.body.data.poster.state, stopped.body.data.refunded], ['STOPPED', 0]);
  assert.deepEqual((await api.get('/partners/posters')).body.data, []);
  assert.equal((await api.post(`/partners/me/posters/${a.body.data.id}/stop`, { token: tokens.seller })).body.code, 'POSTER_NOT_STOPPABLE');

  // Hạn mức tháng (gồm cả poster bị từ chối / đã dừng) và giá do admin chỉnh
  await prisma.professionalConfig.update({ where: { id: 'default' }, data: { posterMonthlyLimit: 2 } });
  assert.equal((await send(tokens.seller, { days: 3 })).body.code, 'POSTER_MONTHLY_LIMIT');
  const config = await api.put('/admin/professional-config', { token: tokens.admin, body: {
    monthlyPrice: '59000', minMonths: 1, businessDiscountPercent: 7, posterPrice3d: 200_000, posterMonthlyLimit: 4,
  } });
  assert.equal(config.status, 200, JSON.stringify(config.body));
  const priced = await api.get('/partners/me/posters', { token: tokens.seller });
  assert.deepEqual(priced.body.data.packages[0], { days: 3, price: 200_000 });
  assert.equal(priced.body.data.limits.homeSlots, 5, 'trường không gửi thì giữ nguyên');

  const removal = await send(partner2, { days: 3, startsAt: later(8).toISOString() });
  assert.equal(removal.status, 201);
  const path = '/admin/partner-posters/' + removal.body.data.id;
  assert.equal((await approve(removal.body.data.id)).status, 200);
  const charged = await credits('user-partner2');
  assert.equal((await api.post(path + '/remove', { token: partner2 })).status, 403);
  assert.equal((await api.post(path + '/remove', { token: tokens.admin })).body.data.state, 'STOPPED');
  assert.equal(await credits('user-partner2'), charged);
  assert.equal((await api.post(path + '/remove', { token: tokens.admin })).status, 409);

  // Chờ duyệt quá ngày kết thúc mà admin chưa xử lý: job hoàn xu đang giữ, chạy lại không hoàn hai lần
  const { refundExpiredPendingPosters } = await import('../../src/modules/partners/index.js');
  const beforePending = await credits('user-partner2');
  const stale = await send(partner2, { days: 3 });
  assert.equal(stale.status, 201, JSON.stringify(stale.body));
  await prisma.partnerPoster.update({ where: { id: stale.body.data.id }, data: { startsAt: later(-4), endsAt: later(-1) } });
  assert.equal(await refundExpiredPendingPosters(), 1);
  assert.equal(await refundExpiredPendingPosters(), 0);
  assert.equal(await credits('user-partner2'), beforePending);
  assert.equal((await prisma.partnerPoster.findUniqueOrThrow({ where: { id: stale.body.data.id } })).status, 'STOPPED');

  // Thu hồi Đối tác: poster đã lên lịch dừng và được hoàn xu
  const beforeRevoke = await credits('user-partner2');
  const queued = await send(partner2, { days: 3, startsAt: later(8).toISOString() });
  assert.equal((await approve(queued.body.data.id)).status, 200);
  const application = await prisma.partnerApplication.findUniqueOrThrow({ where: { userId: 'user-partner2' } });
  const revoked = await api.post(`/admin/partner-applications/${application.id}/revoke`, { token: tokens.admin, body: { note: 'Vi phạm cam kết' } });
  assert.equal(revoked.status, 200, JSON.stringify(revoked.body));
  assert.equal((await prisma.partnerPoster.findUniqueOrThrow({ where: { id: queued.body.data.id } })).status, 'STOPPED');
  assert.equal(await credits('user-partner2'), beforeRevoke, 'poster chưa chạy được hoàn xu khi thu hồi');
  const notice = await prisma.notification.findFirstOrThrow({ where: { userId: 'user-partner2', type: 'PARTNER_REJECTED' } });
  assert.equal(notice.title, 'Tư cách Đối tác đã bị thu hồi');
  assert.match(notice.body, /hoàn 200.000 xu cho poster chưa chạy/);
});
