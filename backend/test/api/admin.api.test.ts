import assert from 'node:assert/strict';
import { test } from 'node:test';
import { useApi } from './support/context.js';

const { ctx, expect } = useApi('admin');

test('admin: access and overview', async () => {
  const { api, tokens } = ctx;
  expect('admin me as user', await api.get('/admin/me', { token: tokens.buyer }));
  expect('admin me as guest', await api.get('/admin/me'));
  expect('admin me', await api.get('/admin/me', { token: tokens.admin }));
  expect('dashboard', await api.get('/admin/dashboard', { token: tokens.admin }));
  expect('listings', await api.get('/admin/listings?status=AVAILABLE&q=gh%E1%BA%BF', { token: tokens.admin }));
  expect('listings invalid page', await api.get('/admin/listings?page=0', { token: tokens.admin }));
  expect('store packages', await api.get('/admin/store-packages', { token: tokens.admin }));
  expect('store orders', await api.get('/admin/store-orders?status=PENDING', { token: tokens.admin }));
  assert.equal((await api.get('/admin/promotion-orders', { token: tokens.admin })).status, 404);
});

test('admin: users', async () => {
  const { api, tokens } = ctx;
  const users = expect('users', await api.get('/admin/users?q=user-seller', { token: tokens.admin }));
  const seller = users.body.data.items[0];
  expect('warn user', await api.post(`/admin/users/${seller.id}/action`, { token: tokens.admin, body: { action: 'WARN', reason: 'Nhắc nhở lần đầu', updatedAt: seller.updatedAt } }));
  expect('suspend user', await api.post(`/admin/users/${seller.id}/action`, { token: tokens.admin, body: { action: 'SUSPEND', reason: 'Vi phạm nhiều lần', days: 3, updatedAt: seller.updatedAt } }));
  expect('suspended token rejected', await api.get('/stores/me', { token: tokens.seller }));
  const after = await api.get('/admin/users?q=user-seller', { token: tokens.admin });
  expect('restore user', await api.post(`/admin/users/${seller.id}/action`, { token: tokens.admin, body: { action: 'RESTORE', reason: 'Đã khắc phục vi phạm', updatedAt: after.body.data.items[0].updatedAt } }));
});

test('admin: member types', async () => {
  const { api, tokens } = ctx;
  const { prisma } = await import('../../src/lib/prisma.js');
  const list = async (query: string) => (await api.get(`/admin/users?details=1&${query}`, { token: tokens.admin })).body.data;
  const all = await list('');
  const { PERSONAL, BASIC, PRO, ADMIN } = all.counts;
  assert.equal(PERSONAL + BASIC + PRO, all.total, 'tất cả = cá nhân + bán chuyên + cửa hàng');
  assert.ok(ADMIN >= 1);
  assert.ok(all.items.every((item: { role: string }) => item.role === 'USER'), 'mặc định không lẫn admin');
  const admins = await list('type=ADMIN');
  assert.equal(admins.total, ADMIN);
  assert.ok(admins.items.every((item: { role: string }) => item.role === 'ADMIN'));
  // Cho người bán gói Cửa hàng còn hạn: chuyển từ Cá nhân sang Cửa hàng; hết hạn thì về lại Cá nhân
  const pro = await prisma.storePackage.findFirstOrThrow({ where: { tier: 'PRO' } });
  const before = await prisma.storeSubscription.findUnique({ where: { userId: 'user-seller' } });
  const endsAt = new Date(Date.now() + 86_400_000);
  await prisma.storeSubscription.upsert({ where: { userId: 'user-seller' },
    create: { userId: 'user-seller', packageId: pro.id, endsAt }, update: { packageId: pro.id, endsAt } });
  try {
    const shops = await list('type=PRO&q=user-seller');
    assert.deepEqual(shops.items.map((item: { id: string; planTier: string }) => [item.id, item.planTier]), [['user-seller', 'PRO']]);
    assert.equal((await list('type=PERSONAL&q=user-seller')).total, 0);
    await prisma.storeSubscription.update({ where: { userId: 'user-seller' }, data: { endsAt: new Date(Date.now() - 1000) } });
    const personal = await list('type=PERSONAL&q=user-seller');
    assert.deepEqual(personal.items.map((item: { planTier: string }) => item.planTier), ['PERSONAL']);
  } finally {
    if (before) await prisma.storeSubscription.update({ where: { userId: 'user-seller' }, data: before });
    else await prisma.storeSubscription.delete({ where: { userId: 'user-seller' } });
  }
  // Tài khoản admin không xử lý được (chỉ xem)
  const admin = admins.items[0];
  const act = await api.post(`/admin/users/${admin.id}/action`, { token: tokens.admin,
    body: { action: 'WARN', reason: 'Thử cảnh cáo admin', updatedAt: admin.updatedAt } });
  assert.equal(act.status, 409);
  assert.equal((await api.get('/admin/users?details=1&type=SHOP', { token: tokens.admin })).status, 400);
});

test('admin: catalog, packages, listing decisions, audit', async () => {
  const { api, tokens } = ctx;
  expect('catalog', await api.get('/admin/catalog', { token: tokens.admin }));
  expect('create category invalid id', await api.post('/admin/catalog/categories', { token: tokens.admin, body: { id: 'Bad Id', name: 'Đồ cổ', description: '', active: true } }));
  expect('create category', await api.post('/admin/catalog/categories', { token: tokens.admin, body: { id: 'antiques', name: 'Đồ cổ', description: 'Đồ sưu tầm', active: true } }));
  expect('create category duplicate', await api.post('/admin/catalog/categories', { token: tokens.admin, body: { id: 'antiques-2', name: 'Đồ cổ', description: '', active: true } }));
  expect('update category', await api.put('/admin/catalog/categories/antiques', { token: tokens.admin, body: { name: 'Đồ cổ sưu tầm', description: 'Đồ sưu tầm', active: false } }));
  expect('update condition', await api.put('/admin/catalog/conditions/FOR_PARTS', { token: tokens.admin, body: { name: 'Bán xác', active: true } }));
  expect('update store package', await api.put('/admin/store-packages/basic', { token: tokens.admin, body: { name: 'Basic', monthlyPrice: '109000', serviceDiscountPercent: 5, displayDays: 60, priorityLevel: 1 } }));
  expect('update personal package invalid', await api.put('/admin/store-packages/personal', { token: tokens.admin, body: { name: 'Cá nhân', monthlyPrice: '1000', serviceDiscountPercent: 0, displayDays: 60, priorityLevel: 0 } }));

  const listing = (await api.get('/admin/listings?q=B%C3%A0n', { token: tokens.admin })).body.data.items[0];
  expect('remove listing', await api.post(`/admin/listings/${listing.id}/decision`, { token: tokens.admin, body: { action: 'REMOVE', reason: 'Vi phạm chính sách', updatedAt: listing.updatedAt } }));
  expect('remove listing stale', await api.post(`/admin/listings/${listing.id}/decision`, { token: tokens.admin, body: { action: 'REMOVE', reason: 'Vi phạm chính sách', updatedAt: listing.updatedAt } }));
  expect('audit', await api.get('/admin/audit', { token: tokens.admin }));
});

test('admin dashboard groups paid promotions by Vietnam date and audit filters before paging', async () => {
  const { api, tokens } = ctx;
  const { prisma } = await import('../../src/lib/prisma.js');
  // 18:30 UTC là 01:30 hôm sau giờ Việt Nam; lượt tặng (0 xu) không tính doanh thu; 1 xu = 1 đ
  const createdAt = new Date();
  createdAt.setUTCDate(createdAt.getUTCDate() - 1);
  createdAt.setUTCHours(18, 30, 0, 0);
  const day = new Date(+createdAt + 7 * 3600000).toISOString().slice(0, 10);
  const promotion = { userId: 'user-seller', listingId: 'listing-1', packageId: 'bump-1', createdAt, startsAt: createdAt,
    endsAt: new Date(+createdAt + 86400000) };
  await prisma.promotion.createMany({ data: [
    { ...promotion, source: 'PURCHASED', credits: 27_000 }, { ...promotion, source: 'INCLUDED', credits: 0 },
  ] });
  const options = { token: tokens.admin };
  const result = await api.get('/admin/dashboard/insights', options);
  assert.equal(result.status, 200);
  const bucket = result.body.data.daily.find((row: { day: string; packageId: string }) =>
    row.day === day && row.packageId === promotion.packageId);
  assert.equal(bucket?.orders, 1);
  assert.equal(Number(bucket.amount), 27000);
  assert.equal((await api.get('/admin/dashboard/insights', { token: tokens.buyer })).status, 403);
  await prisma.adminAudit.createMany({ data: [
    { actorId:'user-admin', action:'CREATE',targetType:'POST',targetId:'qa-post',reason:'Kiểm tra bộ lọc' },
    { actorId:'user-admin', action:'CREATE',targetType:'CATEGORY',targetId:'qa-category',reason:'Kiểm tra bộ lọc' },
  ] });
  const filtered = await api.get('/admin/audit?targetType=POST&action=CREATE&q=qa-', options);
  assert.equal(filtered.status, 200);
  assert.equal(filtered.body.data.total, 1);
  assert.equal(filtered.body.data.items[0].targetId, 'qa-post');
  const old = await api.get('/admin/audit?targetType=POST&before=2000-01-01T00:00:00.000Z', options);
  assert.equal(old.body.data.total, 0);
});
