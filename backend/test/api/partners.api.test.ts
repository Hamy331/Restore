import assert from 'node:assert/strict';
import { mkdtempSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { test } from 'node:test';
import { useApi } from './support/context.js';

process.env.STORAGE_DISK_ROOT = mkdtempSync(path.join(tmpdir(), 'restore-partners-'));

const { ctx, expect } = useApi('partners');
const DAY = 86_400_000;
const PNG = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 0]);

/**
 * Người bán Professional → Đối tác RoundStore: hợp đồng + trả xu (không dùng thử, không duyệt), ảnh bìa, hồ sơ giấy phép,
 * admin duyệt / từ chối / thu hồi, nhãn trên tin và trang cá nhân, lọc "Đăng bởi", mục Đối Tác RoundStore,
 * Professional hết hạn ẩn nhãn, gia hạn trong 7 ngày thì hiện lại, quá hạn phải gửi lại hồ sơ.
 */
test('partner tiers: Professional contract, partner application, badges, directory, grace period', async () => {
  const { api, tokens } = ctx;
  const { prisma } = await import('../../src/lib/prisma.js');
  const seller = tokens.seller;
  const upload = async (purpose: string, token = seller) => {
    const res = await api.post(`/media/images?purpose=${purpose}`, { token, raw: PNG, contentType: 'image/png' });
    assert.equal(res.status, 201, JSON.stringify(res.body));
    return res.body.data.imageUrl as string;
  };
  const me = () => api.get('/partners/me', { token: seller }).then((res) => res.body.data);
  const listing = () => api.get('/listings/listing-1', { token: tokens.buyer }).then((res) => res.body.data);
  const profile = () => api.get('/users/user-seller', { token: tokens.buyer }).then((res) => res.body.data);

  // Cá nhân: chưa có nhãn, chưa đặt được ảnh bìa hay gửi hồ sơ
  const personal = expect('personal applicant', await api.get('/partners/me', { token: seller })).body.data;
  assert.deepEqual([personal.state, personal.professional.status, personal.canApply], ['NONE', 'NONE', false]);
  assert.deepEqual([(await listing()).isProfessional, (await listing()).isPartner], [false, false]);
  const cover = await upload('cover');
  assert.ok(cover.startsWith('/api/v1/media/covers/user-seller_'), cover);
  assert.equal((await api.patch('/users/me', { token: seller, body: { coverUrl: cover } })).body.code, 'PROFESSIONAL_REQUIRED');

  // Chuyển sang Professional: phải đồng ý hợp đồng hiện hành, trả 3 tháng = 177.000 xu (59.000 xu / tháng), có hiệu lực ngay
  await prisma.creditTransaction.create({ data: { userId: 'user-seller', type: 'TOPUP', bucket: 'PAID', amount: 1_000_000 } });
  const info = await api.get('/stores/professional', { token: seller });
  assert.equal(info.status, 200, JSON.stringify(info.body));
  assert.equal(info.body.data.config.trialDays, undefined, 'không còn dùng thử');
  const subscribe = (termsVersion: unknown) => api.post('/stores/professional/subscribe', { token: seller, body: { months: 3, termsVersion } });
  assert.equal((await subscribe('2026-11-professional')).body.code, 'TERMS_NOT_ACCEPTED');
  const paid = await subscribe(info.body.data.termsVersion);
  assert.deepEqual([paid.status, paid.body.data.amount], [200, 177_000], JSON.stringify(paid.body));
  assert.equal((await api.post('/stores/professional/subscribe', { token: seller, body: { months: 13, termsVersion: info.body.data.termsVersion } })).status, 400,
    'trả trước tối đa 12 tháng');
  assert.equal((await api.post('/stores/professional/trial', { token: seller })).status, 404, 'không còn dùng thử');
  const terms = await prisma.professionalSubscription.findUniqueOrThrow({ where: { userId: 'user-seller' } });
  assert.deepEqual([terms.termsVersion, !!terms.termsAcceptedAt], [info.body.data.termsVersion, true]);
  assert.deepEqual([(await listing()).isProfessional, (await listing()).isPartner], [true, false]);

  // Ảnh bìa: chỉ ảnh bìa của chính mình
  assert.equal((await api.patch('/users/me', { token: seller, body: { coverUrl: await upload('cover', tokens.buyer) } })).body.code, 'INVALID_COVER_URL');
  assert.equal((await api.patch('/users/me', { token: seller, body: { coverUrl: cover } })).status, 200);
  const storefront = (await profile()).storefront;
  assert.deepEqual([storefront.isProfessional, storefront.isPartner, storefront.coverUrl, storefront.shop], [true, false, cover, undefined]);

  // Hồ sơ Đối tác
  const documentUrl = await upload('verification');
  const application = {
    businessName: 'Hộ kinh doanh Nội Thất Test', taxCode: '0312345678', documentUrls: [documentUrl], warrantyMonths: 3, returnDays: 7,
    termsVersion: (await me()).termsVersion,
  };
  const apply = (body: Record<string, unknown>) => api.post('/partners/me/application', { token: seller, body: { ...application, ...body } });
  assert.equal((await apply({ documentUrls: [await upload('verification', tokens.buyer)] })).body.code, 'INVALID_IMAGE_URL');
  assert.equal((await apply({ warrantyMonths: 1 })).status, 400);
  assert.equal((await apply({ termsVersion: 'old' })).status, 400);
  const pending = await apply({});
  expect('pending application', pending);
  assert.equal(pending.status, 200, JSON.stringify(pending.body));
  assert.deepEqual([pending.body.data.state, pending.body.data.canApply, pending.body.data.application.taxCode], ['PENDING', false, '0312345678']);
  assert.equal((await apply({})).body.code, 'PARTNER_PENDING');
  assert.equal((await api.patch('/partners/me/policy', { token: seller, body: { warrantyMonths: 12, returnDays: 30 } })).body.code, 'PARTNER_REQUIRED');
  assert.equal((await listing()).isPartner, false, 'chờ duyệt chưa có nhãn');

  // Admin từ chối rồi duyệt
  assert.equal((await api.get('/admin/partner-applications', { token: seller })).status, 403);
  const queue = await api.get('/admin/partner-applications', { token: tokens.admin });
  assert.equal(queue.status, 200, JSON.stringify(queue.body));
  assert.equal(queue.body.data.pendingCount, 1);
  const id = queue.body.data.items[0].id as string;
  assert.deepEqual([queue.body.data.items[0].user.id, queue.body.data.items[0].user.phoneVerified], ['user-seller', true]);
  assert.equal((await api.post(`/admin/partner-applications/${id}/reject`, { token: tokens.admin, body: { note: 'Ảnh giấy phép bị mờ' } })).status, 200);
  const rejected = await me();
  assert.deepEqual([rejected.state, rejected.application.rejectNote, rejected.canApply], ['REJECTED', 'Ảnh giấy phép bị mờ', true]);
  assert.equal((await apply({ warrantyMonths: 6, returnDays: 15 })).body.data.state, 'PENDING', 'sửa rồi gửi lại');
  // Duyệt khi chưa có gói Business trả phí: chưa hiện nhãn, có 14 ngày để mua gói
  const approved = await api.post(`/admin/partner-applications/${id}/approve`, { token: tokens.admin });
  assert.deepEqual([approved.status, approved.body.data.state], [200, 'SUSPENDED']);
  assert.deepEqual([(await me()).state, (await me()).business.active, (await listing()).isPartner], ['SUSPENDED', false, false]);
  await prisma.storeSubscription.create({ data: { userId: 'user-seller', packageId: 'basic', startsAt: new Date(), endsAt: new Date(Date.now() + 60 * DAY) } });
  assert.deepEqual([(await me()).state, (await me()).business.active], ['APPROVED', true]);
  assert.equal((await api.post(`/admin/partner-applications/${id}/approve`, { token: tokens.admin })).body.code, 'PARTNER_NOT_PENDING');
  assert.equal((await apply({})).body.code, 'PARTNER_ALREADY');

  // Nhãn Đối tác và chính sách trên tin, trang cá nhân, kết quả tìm người dùng
  const partnerListing = await listing();
  assert.deepEqual([partnerListing.isProfessional, partnerListing.isPartner, partnerListing.partnerPolicy],
    [true, true, { warrantyMonths: 6, returnDays: 15 }]);
  const partnerProfile = (await profile()).storefront;
  assert.deepEqual([partnerProfile.isPartner, partnerProfile.partnerPolicy, partnerProfile.posters], [true, { warrantyMonths: 6, returnDays: 15 }, []]);
  const users = await api.get('/search/users?q=user_seller');
  assert.deepEqual(users.body.data.map((user: { id: string; isPartner: boolean }) => [user.id, user.isPartner]), [['user-seller', true]]);
  assert.equal((await api.get('/search/shops?q=user')).status, 404, 'không còn tìm shop');

  // Sửa chính sách (vẫn ≥ cam kết tối thiểu)
  assert.equal((await api.patch('/partners/me/policy', { token: tokens.buyer, body: { warrantyMonths: 3, returnDays: 7 } })).body.code, 'PARTNER_REQUIRED');
  assert.equal((await api.patch('/partners/me/policy', { token: seller, body: { warrantyMonths: 2, returnDays: 7 } })).status, 400);
  assert.equal((await api.patch('/partners/me/policy', { token: seller, body: { warrantyMonths: 12, returnDays: 30 } })).body.data.application.returnDays, 30);

  // "Đăng bởi": Cá nhân / Professional / Đối tác
  const sellerIds = async (seller: string) => (await api.get(`/listings?seller=${seller}&limit=50`)).body.data
    .map((item: { ownerId: string }) => item.ownerId);
  assert.ok((await sellerIds('partner')).length > 0 && (await sellerIds('partner')).every((owner: string) => owner === 'user-seller'));
  assert.ok(!(await sellerIds('personal')).includes('user-seller'));
  assert.ok(!(await sellerIds('pro')).includes('user-seller'), 'lọc theo nhãn đang hiển thị');
  assert.ok((await api.get('/listings?partnerOnly=true')).body.data.length > 0);

  // Mục Đối Tác RoundStore và theo dõi
  const overview = await api.get('/partners/overview', { token: tokens.buyer });
  assert.equal(overview.status, 200, JSON.stringify(overview.body));
  assert.equal(overview.body.data.stats.partnerCount, 1);
  assert.deepEqual(overview.body.data.newPartners.map((partner: { id: string }) => partner.id), ['user-seller']);
  assert.deepEqual([overview.body.data.showcases[0].partner.id, overview.body.data.showcases[0].partner.isFollowing], ['user-seller', false]);
  assert.equal((await api.post('/users/user-seller/follow', { token: tokens.buyer })).status, 200);
  const following = await api.get('/partners/following', { token: tokens.buyer });
  assert.deepEqual(following.body.data.map((partner: { id: string; isFollowing: boolean }) => [partner.id, partner.isFollowing]), [['user-seller', true]]);
  assert.ok((await api.get('/partners/following/listings', { token: tokens.buyer })).body.data.length > 0);
  assert.equal((await api.get('/users/user-buyer', { token: tokens.buyer })).body.data.followingPartnerCount, 1);
  assert.deepEqual((await api.get('/partners/following/suggestions', { token: tokens.buyer })).body.data, [], 'đã theo dõi hết');

  // Professional hết hạn: ẩn mọi nhãn và ảnh bìa; còn trong 14 ngày thì SUSPENDED, gia hạn là hiện lại
  await prisma.professionalSubscription.update({ where: { userId: 'user-seller' }, data: { paidUntil: new Date(Date.now() - 2 * DAY) } });
  assert.deepEqual([(await listing()).isProfessional, (await listing()).isPartner, (await listing()).partnerPolicy], [false, false, null]);
  assert.equal((await profile()).storefront.coverUrl, null);
  assert.equal((await me()).state, 'SUSPENDED');
  assert.ok((await me()).graceEndsAt);
  assert.equal((await api.get('/partners/overview')).body.data.stats.partnerCount, 0);
  assert.equal((await subscribe(info.body.data.termsVersion)).status, 200);
  assert.deepEqual([(await me()).state, (await listing()).isPartner], ['APPROVED', true], 'gia hạn trong 14 ngày giữ tư cách Đối tác');

  // Gói Business hết hạn cũng tạm ẩn nhãn Đối tác (Professional vẫn còn)
  await prisma.storeSubscription.update({ where: { userId: 'user-seller' }, data: { endsAt: new Date(Date.now() - DAY) } });
  assert.deepEqual([(await me()).state, (await listing()).isProfessional, (await listing()).isPartner], ['SUSPENDED', true, false]);
  await prisma.storeSubscription.update({ where: { userId: 'user-seller' }, data: { endsAt: new Date(Date.now() + 60 * DAY) } });

  // Quá 14 ngày: hồ sơ hết hạn, phải gửi lại giấy phép (ân hạn không tính trước ngày duyệt nên lùi cả ngày duyệt)
  await prisma.partnerApplication.update({ where: { userId: 'user-seller' }, data: { approvedAt: new Date(Date.now() - 30 * DAY) } });
  await prisma.professionalSubscription.update({ where: { userId: 'user-seller' }, data: { paidUntil: new Date(Date.now() - 15 * DAY) } });
  assert.equal((await me()).state, 'EXPIRED');
  const tab = async (status: string) => (await api.get('/admin/partner-applications?status=' + status, { token: tokens.admin }))
    .body.data.items.map((item: { id: string }) => item.id);
  assert.deepEqual([(await tab('EXPIRED')).includes(id), (await tab('APPROVED')).includes(id)], [true, false],
    'admin lọc theo trạng thái thực tế dù hồ sơ vẫn lưu APPROVED');
  assert.equal((await subscribe(info.body.data.termsVersion)).status, 200);
  const lapsed = await me();
  assert.deepEqual([lapsed.state, lapsed.application.status, lapsed.canApply], ['EXPIRED', 'EXPIRED', true]);
  assert.deepEqual([(await listing()).isProfessional, (await listing()).isPartner], [true, false]);

  // Gửi lại, duyệt, rồi admin thu hồi
  assert.equal((await apply({})).body.data.state, 'PENDING');
  assert.equal((await api.post(`/admin/partner-applications/${id}/approve`, { token: tokens.admin })).status, 200);
  assert.equal((await api.post(`/admin/partner-applications/${id}/revoke`, { token: tokens.admin, body: { note: 'Không bảo hành như cam kết' } })).status, 200);
  assert.deepEqual([(await me()).state, (await listing()).isPartner], ['REJECTED', false]);
  assert.equal((await api.post(`/admin/partner-applications/${id}/revoke`, { token: tokens.admin, body: { note: 'x' } })).body.code, 'PARTNER_NOT_APPROVED');
  const audits = await prisma.adminAudit.findMany({ where: { targetId: id }, orderBy: { createdAt: 'asc' }, select: { action: true } });
  assert.deepEqual(audits.map((row) => row.action), ['PARTNER_REJECT', 'PARTNER_APPROVE', 'PARTNER_APPROVE', 'PARTNER_REVOKE']);
});
