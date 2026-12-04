import assert from 'node:assert/strict';
import { test } from 'node:test';
import { useApi } from './support/context.js';
import { listingBody, PNG } from './support/fixtures.js';

const { ctx, expect } = useApi('posting-quota');

const DAY = 86_400_000;

/**
 * Hạn mức theo nhóm mặt hàng cho tài khoản Personal (nhóm thử "Đồ cổ": 2 lượt / tháng; nhóm giá "khác":
 * đăng thêm 9 xu, Bump 9 / 24 / 54 xu, gia hạn 30 ngày 6 xu, Spotlight 24 giờ 20 xu), trả xu khi vượt lượt,
 * hết hạn / kích hoạt lại / gia hạn, Bump, Spotlight chỉ cho người bán Professional, chặn tin trùng.
 */
test('posting quota: pay with points, expiry, reactivate, extend, duplicates', async () => {
  const { api, tokens } = ctx;
  const { prisma } = await import('../../src/lib/prisma.js');
  const { expireDueListings } = await import('../../src/modules/listings/services/listing-lifecycle.service.js');
  const token = tokens.buyer;
  const wallet = async () => (await api.get('/credits/wallet', { token })).body.data;
  const decide = async (id: string, decision: 'APPROVED' | 'REJECTED') => {
    await api.post(`/listings/${id}/images`, { token, raw: PNG, contentType: 'image/png' });
    const pending = await api.get('/listings/admin/pending', { token: tokens.admin });
    const updatedAt = pending.body.data.find((item: { id: string }) => item.id === id).updatedAt;
    return api.post(`/listings/admin/${id}/decision`, { token: tokens.admin, body: { decision, updatedAt, reason: 'Ảnh không rõ sản phẩm' } });
  };

  // Danh mục "khác" có danh mục con "Đồ cổ" thuộc nhóm hạn mức thử 2 lượt mỗi tháng
  const category = await prisma.category.findUniqueOrThrow({ where: { id: 'other' } });
  await prisma.category.update({ where: { id: 'other' }, data: {
    metadata: { ...(category.metadata as object), subcategories: [{ id: 'do-co', name: { vi: 'Đồ cổ', en: 'Antiques' } }] } } });
  await prisma.quotaGroup.create({ data: { id: 'test-antiques', name: 'Đồ cổ', baseLimit: 2, cycleMonths: 1,
    members: { create: [{ subcategoryId: 'do-co' }] } } });
  const body = (title: string) => ({ ...listingBody(title), subcategoryId: 'do-co' });

  const quota = expect('quota', await api.get('/listings/posting-quota', { token })).body.data;
  const group = quota.groups.find((item: { groupId: string }) => item.groupId === 'test-antiques');
  assert.deepEqual([group.limit, group.used, group.extraCredits, group.freeAvailable], [2, 0, 9, true]);
  const other = quota.categories.find((item: { categoryId: string }) => item.categoryId === 'other');
  assert.deepEqual([other.displayDays, other.maxDisplayDays, other.extendCredits], [45, 120, 6]);

  const a = expect('create free 1', await api.post('/listings', { token, body: body('Đồng hồ treo tường cũ') })).body.data.id;
  expect('create free 2', await api.post('/listings', { token, body: body('Quạt bàn mini') }));
  const over = expect('create over limit', await api.post('/listings', { token, body: body('Máy may cổ') }));
  assert.equal(over.body.code, 'POSTING_LIMIT_REACHED');
  assert.deepEqual([over.body.details.groupId, over.body.details.used, over.body.details.limit, over.body.details.extraCredits],
    ['test-antiques', 2, 2, 9]);
  const poor = expect('pay without points', await api.post('/listings', { token, body: { ...body('Máy may cổ'), payWithCredits: true } }));
  assert.equal(poor.body.code, 'NOT_ENOUGH_CREDITS');

  await prisma.creditTransaction.create({ data: { userId: 'user-buyer', type: 'TOPUP', bucket: 'PAID', amount: 50, note: 'test' } });
  const paid = expect('pay with points', await api.post('/listings', { token, body: { ...body('Máy may cổ'), payWithCredits: true } }));
  assert.equal(paid.status, 201);
  assert.deepEqual([(await wallet()).available, (await wallet()).held], [41, 9]);

  const duplicate = expect('duplicate of active', await api.post('/listings', { token, body: body('đồng hồ TREO tường cũ!!') }));
  assert.equal(duplicate.body.code, 'DUPLICATE_LISTING');

  assert.equal((await decide(a, 'APPROVED')).status, 200);
  const approved = await api.get(`/listings/mine/${a}`, { token });
  assert.ok(approved.body.data.expiresAt, 'duyệt xong phải có hạn hiển thị');
  assert.equal((await decide(paid.body.data.id, 'REJECTED')).status, 200);
  assert.equal((await wallet()).available, 50, 'từ chối thì hoàn xu');

  await prisma.listing.update({ where: { id: a }, data: { expiresAt: new Date(Date.now() - 1000) } });
  assert.equal(await expireDueListings(), 1);
  expect('expired listing', await api.get(`/listings/mine/${a}`, { token }));
  const inactive = expect('duplicate of expired', await api.post('/listings', { token, body: body('Đồng hồ treo tường cũ') }));
  assert.equal(inactive.body.code, 'DUPLICATE_INACTIVE');
  assert.equal(inactive.body.details.expired, true);

  // Tin đã tính lượt trong kỳ này: kích hoạt lại không tính thêm
  const free = expect('reactivate same cycle', await api.patch(`/listings/${a}/status`, { token, body: { status: 'AVAILABLE' } }));
  assert.deepEqual([free.body.data.status, free.body.data.paidCredits], ['AVAILABLE', 0]);
  assert.equal((await wallet()).available, 50);

  // Tin đăng từ kỳ trước, hết hạn khi nhóm đã đủ lượt: kích hoạt lại tính như đăng mới, phải trả xu
  await prisma.listing.update({ where: { id: a }, data: { publishedAt: new Date(Date.now() - 40 * DAY), expiresAt: new Date(Date.now() - 1000) } });
  await expireDueListings();
  await prisma.listing.create({ data: {
    ownerId: 'user-buyer', categoryId: 'other', subcategoryId: 'do-co', title: 'Ấm siêu tốc', description: 'Mô tả đủ dài cho tin thử.',
    price: 100_000, condition: 'USED_GOOD', status: 'AVAILABLE', images: [], location: {}, publishedAt: new Date(),
  } });
  const full = expect('reactivate over limit', await api.patch(`/listings/${a}/status`, { token, body: { status: 'AVAILABLE' } }));
  assert.equal(full.body.code, 'POSTING_LIMIT_REACHED');
  const bought = expect('reactivate with points', await api.patch(`/listings/${a}/status`, { token, body: { status: 'AVAILABLE', payWithCredits: true } }));
  assert.deepEqual([bought.body.data.status, bought.body.data.paidCredits], ['AVAILABLE', 9]);
  assert.deepEqual([(await wallet()).available, (await wallet()).held], [41, 0]);

  // "Khác": miễn phí 45 ngày, tối đa 120 ngày, gia hạn 30 ngày 6 xu; ngày lẻ tính theo mốc 30 ngày, làm tròn lên
  const before = new Date(bought.body.data.expiresAt).getTime();
  assert.equal(Math.round((before - Date.now()) / DAY), 45);
  const extended = expect('extend', await api.post(`/listings/${a}/extend`, { token, body: { days: 30 } }));
  assert.equal(new Date(extended.body.data.expiresAt).getTime() - before, 30 * DAY);
  assert.equal((await wallet()).available, 35);
  const tooLong = expect('extend too long', await api.post(`/listings/${a}/extend`, { token, body: { days: 50 } }));
  assert.deepEqual([tooLong.body.code, tooLong.body.details.addableDays], ['EXTEND_TOO_LONG', 45]);
  expect('extend bad body', await api.post(`/listings/${a}/extend`, { token, body: {} }));
  expect('extend hidden', await api.post('/listings/listing-1/extend', { token, body: { days: 7 } }));
  const odd = expect('extend 7 days', await api.post(`/listings/${a}/extend`, { token, body: { days: 7 } }));
  assert.equal(new Date(odd.body.data.expiresAt).getTime() - before, 37 * DAY);
  assert.equal((await wallet()).available, 33, '7 ngày x 6.000đ / 30 ngày = 1.400đ, làm tròn lên 2 xu');

  // Bump 24 giờ theo giá nhóm "khác"; tài khoản Personal không có lượt tặng
  const boosted = expect('boost with points', await api.post(`/listings/${a}/boost`, { token }));
  assert.deepEqual([boosted.body.data.free, boosted.body.data.credits, boosted.body.data.days], [false, 9, 1]);
  // Số xu đã trả lưu trên lượt quảng bá (nguồn doanh thu đẩy tin của dashboard)
  const promotionCredits = () => prisma.promotion.findMany({ where: { listingId: a }, orderBy: { createdAt: 'asc' }, select: { credits: true } });
  assert.deepEqual((await promotionCredits()).map((row) => row.credits), [9]);
  assert.equal((await wallet()).available, 24);
  assert.equal(expect('boost too soon', await api.post(`/listings/${a}/boost`, { token })).body.code, 'BOOST_TOO_SOON');
  expect('boost hidden', await api.post('/listings/listing-1/boost', { token }));

  // Spotlight: chỉ người bán Professional; Personal xem được giá 24 giờ nhưng không mua được
  const quote = expect('feature quote', await api.get(`/listings/${a}/feature`, { token })).body.data;
  assert.deepEqual([quote.professional, quote.runningUntil, quote.available], [false, null, 24]);
  assert.deepEqual(quote.options.map((o: { packageId: string; credits: number; kind: string }) => [o.packageId, o.credits, o.kind]),
    [['featured-1', 20, 'START']]);
  assert.equal(expect('feature without Professional', await api.post(`/listings/${a}/feature`, { token, body: { packageId: 'featured-1' } })).body.code,
    'PROFESSIONAL_REQUIRED');
  assert.equal((await wallet()).available, 24);

  // Lên người bán Professional (còn hạn): mua Spotlight 24 giờ, sau đó chỉ còn gói gia hạn
  await prisma.professionalSubscription.create({ data: { userId: 'user-buyer', paidUntil: new Date(Date.now() + 30 * DAY) } });
  assert.equal(expect('feature extend before start', await api.post(`/listings/${a}/feature`, { token, body: { packageId: 'featured-3' } })).body.code,
    'SPOTLIGHT_START_REQUIRED');
  const featured = expect('feature start', await api.post(`/listings/${a}/feature`, { token, body: { packageId: 'featured-1' } })).body.data;
  assert.deepEqual([featured.kind, featured.credits], ['START', 20]);
  assert.deepEqual((await promotionCredits()).map((row) => row.credits), [9, 20]);
  assert.equal((await wallet()).available, 4);
  const extendQuote = expect('feature extend quote', await api.get(`/listings/${a}/feature`, { token })).body.data;
  assert.deepEqual(extendQuote.options.map((o: { durationDays: number; credits: number; kind: string }) => [o.durationDays, o.credits, o.kind]),
    [[1, 15, 'EXTEND'], [3, 40, 'EXTEND'], [7, 90, 'EXTEND']]);
  assert.equal(expect('feature extend not enough', await api.post(`/listings/${a}/feature`, { token, body: { packageId: 'featured-1' } })).body.code,
    'NOT_ENOUGH_CREDITS');

  const overview = (await api.get(`/listings/${a}/promotion`, { token })).body.data;
  assert.deepEqual([overview.promotable, overview.available, overview.boost.credits, overview.boost.free, overview.feature.professional],
    [true, 4, 9, false, true]);
  assert.deepEqual(overview.boost.options.map((o: { days: number; credits: number }) => [o.days, o.credits]), [[1, 9], [3, 24], [7, 54]]);
  assert.ok(overview.boost.runningUntil && overview.feature.runningUntil);
  assert.deepEqual(overview.history.map((h: { kind: string }) => h.kind), ['FEATURED', 'BUMP']);
  // Đang Spotlight nên đứng trang 1 của danh mục
  assert.deepEqual([overview.placement.page, overview.placement.pageSize], [1, 10]);
  assert.ok(overview.placement.rank >= 1 && overview.placement.total >= overview.placement.rank && overview.placement.categoryName);
  const placement = await api.get(`/listings/${a}/placement`, { token });
  assert.equal(placement.status, 200);
  assert.deepEqual(placement.body.data, overview.placement);
  assert.equal((await api.get('/listings/listing-1/placement', { token })).status, 404, 'tin của người khác');
  assert.equal((await api.get('/listings/listing-1/promotion', { token })).status, 404, 'tin của người khác');
  assert.equal((await api.get(`/listings/${a}/promotion`)).status, 401);
  const hub = (await api.get('/listings/promotions', { token })).body.data;
  const row = hub.items.find((item: { id: string }) => item.id === a);
  assert.ok(row?.bumpUntil && row.featuredUntil, 'tin đang đẩy và đang Spotlight');
  assert.equal(row.boostCredits, 9);
  assert.deepEqual([hub.available, hub.professional, hub.thisMonth.boosts, hub.thisMonth.features], [4, true, 1, 1]);
  assert.ok(hub.items.every((item: { id: string }) => item.id !== 'listing-1'), 'chỉ tin của mình');

  // Chủ tin xem không tính lượt mở; Professional nhận thêm thống kê theo kỳ 7 ngày
  await api.get(`/listings/${a}`);
  await api.get(`/listings/${a}`);
  await api.get(`/listings/${a}`, { token });
  const insights = (await api.get('/listings/insights?days=7', { token })).body.data;
  assert.deepEqual([insights.professional, insights.days], [true, 7]);
  assert.equal(insights.listingViews.find((item: { id: string }) => item.id === a).totalViews, 2);
  assert.equal((await api.get('/listings/insights?days=30', { token })).status, 400);
  assert.equal((await api.get('/listings/insights')).status, 401);

  const hot = await api.get('/listings/recommended?categoryId=other');
  assert.ok(hot.body.data.some((item: { id: string }) => item.id === a));
  const nextPage = await api.get('/listings/recommended?categoryId=other&limit=20&page=2');
  assert.deepEqual(nextPage.body.data, []);
  const otherHot = await api.get('/listings/recommended?categoryId=phones');
  assert.ok(!otherHot.body.data.some((item: { id: string }) => item.id === a));

  await prisma.creditTransaction.create({ data: { userId: 'user-buyer', type: 'TOPUP', bucket: 'PAID', amount: 20, note: 'test' } });
  const past = new Date(Date.now() - 1000);
  await prisma.promotion.updateMany({ where: { listingId: a, package: { kind: 'BUMP' } }, data: { endsAt: past } });
  const racing = await Promise.all([api.post(`/listings/${a}/boost`, { token }), api.post(`/listings/${a}/boost`, { token })]);
  assert.deepEqual(racing.map((res) => res.status).sort(), [200, 409]);
  assert.equal((await wallet()).available, 15);
  expect('quota after', await api.get('/listings/posting-quota', { token }));
});
