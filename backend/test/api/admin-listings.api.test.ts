import assert from 'node:assert/strict';
import { test } from 'node:test';
import { SAIGON } from './support/database.js';
import { useApi } from './support/context.js';
import { listingBody } from './support/fixtures.js';

const { ctx } = useApi('admin-listings');

/** Hàng chờ duyệt tin: cũ trước, lọc theo gói người đăng, tìm theo người đăng, kèm gói và nhãn Professional / Đối tác của người đăng */
test('admin listings: oldest pending first, seller plan filter and search', async () => {
  const { api, tokens } = ctx;
  const { prisma } = await import('../../src/lib/prisma.js');
  const DAY = 86_400_000, now = Date.now();
  const pending = (id: string, ownerId: string, title: string, daysAgo: number) => prisma.listing.create({ data: {
    id, ownerId, categoryId: 'furniture', title, description: 'Mô tả sản phẩm dùng để kiểm thử API.', price: 500_000,
    condition: 'USED_GOOD', status: 'PENDING', images: [], location: SAIGON, updatedAt: new Date(now - daysAgo * DAY),
  } });
  await pending('pending-new', 'user-buyer', 'Tủ quần áo mới gửi', 1);
  await pending('pending-old', 'user-seller', 'Kệ sách gửi từ lâu', 3);
  await prisma.storeSubscription.create({ data: { userId: 'user-seller', packageId: 'pro',
    startsAt: new Date(now - DAY), endsAt: new Date(now + 20 * DAY) } });
  await prisma.professionalSubscription.create({ data: { userId: 'user-seller', paidUntil: new Date(now + 30 * DAY) } });
  await prisma.partnerApplication.create({ data: { userId: 'user-seller', status: 'APPROVED', businessName: 'Nội Thất Test',
    taxCode: '0312345678', documentUrls: [], warrantyMonths: 3, returnDays: 7, termsVersion: '2026-12-partner', approvedAt: new Date() } });
  const admin = { token: tokens.admin };
  const ids = (res: { body: { data: { items: { id: string }[] } } }) => res.body.data.items.map((item) => item.id);

  const queue = await api.get('/admin/listings?status=PENDING', admin);
  assert.equal(queue.status, 200, JSON.stringify(queue.body));
  assert.deepEqual(ids(queue), ['pending-old', 'pending-new'], 'gửi sớm lên trước');
  assert.deepEqual(queue.body.data.items[0].owner, {
    id: 'user-seller', fullName: 'user-seller', email: 'user-seller@restore.test', planTier: 'PRO',
    isProfessional: true, isPartner: true, history: { rejected: 0, changesRequested: 0, removed: 0, recentStrikes: 0 },
  });
  assert.deepEqual(queue.body.data.items[1].owner.planTier, 'PERSONAL');
  assert.deepEqual([queue.body.data.items[1].owner.isProfessional, queue.body.data.items[1].owner.isPartner], [false, false]);

  assert.deepEqual(ids(await api.get('/admin/listings?status=PENDING&tier=PRO', admin)), ['pending-old']);
  assert.deepEqual(ids(await api.get('/admin/listings?status=PENDING&tier=PERSONAL', admin)), ['pending-new']);
  assert.deepEqual(ids(await api.get('/admin/listings?status=PENDING&tier=BASIC', admin)), []);
  assert.equal((await api.get('/admin/listings?tier=VIP', admin)).status, 400);
  assert.deepEqual(ids(await api.get('/admin/listings?status=PENDING&q=user-buyer%40restore', admin)), ['pending-new'], 'tìm theo email');
  assert.deepEqual(ids(await api.get('/admin/listings?status=PENDING&q=k%E1%BB%87%20s%C3%A1ch', admin)), ['pending-old'], 'vẫn tìm theo tiêu đề');

  // Cờ nội dung tự động: tin có số điện thoại; tin đã duyệt có bản sửa chứa link (flagged: lưu lúc gửi duyệt)
  await prisma.listing.update({ where: { id: 'pending-new' }, data: { description: 'Liên hệ 0912 345 678 để xem hàng.', flagged: true } });
  await prisma.listingRevision.create({ data: {
    listingId: 'listing-1', status: 'PENDING', submittedAt: new Date(), title: 'Bàn gỗ sồi thật', description: 'Xem thêm ở banghe.vn', flagged: true,
    price: 1_200_000, condition: 'USED_GOOD', isNegotiable: false, allowSale: true,
    images: [], location: SAIGON,
  } });
  const flaggedQueue = await api.get('/admin/listings?status=PENDING', admin);
  assert.deepEqual(flaggedQueue.body.data.items.find((item: { id: string }) => item.id === 'pending-new').flags,
    [{ code: 'CONTACT', match: '0912 345 678' }]);
  assert.deepEqual(flaggedQueue.body.data.items.find((item: { id: string }) => item.id === 'pending-old').flags, []);
  assert.deepEqual(ids(await api.get('/admin/listings?status=PENDING&flagged=1', admin)), ['pending-new']);
  const edits = await api.get('/admin/listings?edit=PENDING&flagged=1', admin);
  assert.deepEqual(ids(edits), ['listing-1'], 'bản sửa chờ duyệt bị gắn cờ cũng được lọc');
  assert.deepEqual(edits.body.data.items[0].pendingEdit.flags, [{ code: 'LINK', match: 'banghe.vn' }]);
  assert.equal(edits.body.data.items[0].pendingEdit.flagged, true);
  assert.deepEqual(edits.body.data.items[0].flags, [], 'nội dung đang hiển thị không có cờ');

  // Gói hết hạn thì người đăng tính là Cá nhân
  await prisma.storeSubscription.update({ where: { userId: 'user-seller' }, data: { endsAt: new Date(now - 1000) } });
  assert.deepEqual(ids(await api.get('/admin/listings?status=PENDING&tier=PERSONAL', admin)), ['pending-old', 'pending-new']);
});

/** Đăng tin có SĐT: cảnh báo trước, vẫn gửi được; admin thấy số lần tin của người đăng bị từ chối / gỡ */
test('posting warns about flagged content, admin sees seller history', async () => {
  const { api, tokens } = ctx;
  const token = tokens.buyer, admin = { token: tokens.admin };
  const { prisma } = await import('../../src/lib/prisma.js');
  const body = { ...listingBody('Ghế gỗ cũ còn tốt'), description: 'Ghế còn chắc, liên hệ zalo 0987 654 321 nhé.' };

  const warned = await api.post('/listings', { token, body });
  assert.deepEqual([warned.status, warned.body.code], [409, 'CONTENT_FLAGGED']);
  assert.deepEqual(warned.body.details.flags, [{ code: 'CONTACT', match: '0987 654 321' }]);
  assert.equal((await api.post('/listings', { token, body: { ...body, acceptFlags: 'yes' } })).status, 400);
  const sent = await api.post('/listings', { token, body: { ...body, acceptFlags: true } });
  assert.equal(sent.status, 201, JSON.stringify(sent.body));
  const id = sent.body.data.id;
  const stored = async () => (await prisma.listing.findUniqueOrThrow({ where: { id } })).flagged;
  assert.equal(await stored(), true, 'lưu lại là người đăng đã được cảnh báo và vẫn gửi');
  const flaggedIds = async () => (await api.get('/admin/listings?status=PENDING&flagged=1', admin)).body.data.items.map((item: { id: string }) => item.id);
  assert.ok((await flaggedIds()).includes(id), 'bộ lọc dùng dấu đã lưu');
  assert.equal((await api.put(`/listings/${id}`, { token, body })).body.code, 'CONTENT_FLAGGED', 'sửa tin cũng cảnh báo');
  assert.equal((await api.put(`/listings/${id}`, { token, body: { ...body, description: 'Ghế còn chắc, nhắn tin trong ứng dụng.' } })).status, 200);
  assert.equal(await stored(), false, 'sửa hết nội dung bị gắn cờ thì bỏ dấu');
  assert.ok(!(await flaggedIds()).includes(id));

  const history = async () => (await api.get(`/admin/listings/${id}/seller-history`, admin)).body.data;
  assert.deepEqual(await history(), { rejected: 0, changesRequested: 0, removed: 0, recentStrikes: 0, recent: [] });
  const pending = (await api.get('/admin/listings?status=PENDING&q=Gh%E1%BA%BF%20g%E1%BB%97', admin)).body.data.items[0];
  assert.deepEqual(pending.owner.history, { rejected: 0, changesRequested: 0, removed: 0, recentStrikes: 0 });
  const rejected = await api.post(`/admin/listings/${id}/decision`, { ...admin,
    body: { action: 'REJECT', reason: 'Ghi số điện thoại trong tin', updatedAt: pending.updatedAt } });
  assert.equal(rejected.status, 200, JSON.stringify(rejected.body));

  const after = await history();
  assert.deepEqual([after.rejected, after.changesRequested, after.removed], [1, 0, 0]);
  assert.deepEqual(after.recent.map((r: { listingId: string; action: string; reason: string }) => [r.listingId, r.action, r.reason]),
    [[id, 'REJECT', 'Ghi số điện thoại trong tin']]);
  const listed = (await api.get('/admin/listings?status=REJECTED', admin)).body.data.items.find((item: { id: string }) => item.id === id);
  assert.deepEqual(listed.owner.history, { rejected: 1, changesRequested: 0, removed: 0, recentStrikes: 1 });

  // Tái phạm: từ 3 lần bị từ chối / gỡ trong 30 ngày; lần cũ hơn 30 ngày không tính
  const offenders = async () => (await api.get('/admin/listings?status=REJECTED&offender=1', admin)).body.data.items.map((item: { id: string }) => item.id);
  const strike = (daysAgo: number) => prisma.adminAudit.create({ data: { actorId: 'user-admin', action: 'REMOVE', targetType: 'LISTING',
    targetId: id, subjectId: 'user-buyer', reason: 'Vi phạm', createdAt: new Date(Date.now() - daysAgo * 86_400_000) } });
  await strike(40);
  await strike(2);
  assert.deepEqual(await offenders(), [], 'mới 2 lần trong 30 ngày');
  await strike(1);
  assert.deepEqual(await offenders(), [id]);
  assert.equal((await history()).recentStrikes, 3);
  assert.equal((await api.get('/admin/listings/missing/seller-history', admin)).status, 404);
  assert.equal((await api.get(`/admin/listings/${id}/seller-history`, { token })).status, 403);
});

/** Admin thêm từ vào bộ lọc: áp dụng ngay cho tin gửi sau, bỏ từ thì hết bị chặn */
test('admin banned terms join the content filter', async () => {
  const { api, tokens } = ctx;
  const admin = { token: tokens.admin }, token = tokens.buyer;
  const body = { ...listingBody('Đồng hồ cũ còn chạy'), description: 'Đồng hồ hàng xách tay, kiểu dáng y hệt bản gốc.' };

  assert.equal((await api.get('/admin/banned-terms', { token })).status, 403);
  const added = await api.post('/admin/banned-terms', { ...admin, body: { term: '  Y  hệt bản gốc ', code: 'BANNED' } });
  assert.equal(added.status, 201, JSON.stringify(added.body));
  assert.deepEqual([added.body.data.term, added.body.data.code], ['y hệt bản gốc', 'BANNED']);
  assert.equal((await api.post('/admin/banned-terms', { ...admin, body: { term: 'Y HỆT BẢN GỐC', code: 'BANNED' } })).body.code, 'TERM_EXISTS');
  assert.equal((await api.post('/admin/banned-terms', { ...admin, body: { term: 'abc', code: 'LINK' } })).status, 400);
  assert.deepEqual((await api.get('/admin/banned-terms', admin)).body.data.map((t: { term: string }) => t.term), ['y hệt bản gốc']);

  const warned = await api.post('/listings', { token, body });
  assert.deepEqual([warned.status, warned.body.details?.flags], [409, [{ code: 'BANNED', match: 'y hệt bản gốc' }]]);

  assert.equal((await api.delete(`/admin/banned-terms/${added.body.data.id}`, admin)).status, 204);
  assert.equal((await api.delete(`/admin/banned-terms/${added.body.data.id}`, admin)).status, 404);
  assert.equal((await api.post('/listings', { token, body })).status, 201, 'bỏ từ thì đăng bình thường');
});

/** Giá bất thường: giá ảo dưới 10.000đ, hoặc dưới 1/10 giá thường gặp của chuyên mục (từ 20 tin có giá) */
test('admin listings warn about suspicious prices', async () => {
  const { api, tokens } = ctx;
  const { prisma } = await import('../../src/lib/prisma.js');
  const base = { ownerId: 'user-seller', categoryId: 'furniture', description: 'Mô tả sản phẩm dùng để kiểm thử API.',
    condition: 'USED_GOOD' as const, images: [], location: SAIGON };
  await prisma.listing.createMany({ data: Array.from({ length: 20 }, (_, i) => ({
    ...base, id: `typical-${i}`, title: `Sofa mẫu ${i}`, price: 5_000_000, status: 'AVAILABLE' as const })) });
  await prisma.listing.createMany({ data: [
    { ...base, id: 'price-lure', title: 'Sofa da giá sốc', price: 300_000, status: 'PENDING' },
    { ...base, id: 'price-fake', title: 'Sofa giá tượng trưng', price: 1_000, status: 'PENDING' },
    { ...base, id: 'price-ok', title: 'Sofa vải còn mới', price: 4_000_000, status: 'PENDING' },
  ] });
  const items = (await api.get('/admin/listings?status=PENDING&q=sofa', { token: tokens.admin })).body.data.items;
  const warning = (id: string) => items.find((item: { id: string }) => item.id === id).priceWarning;
  assert.deepEqual(warning('price-lure'), { reason: 'BELOW_TYPICAL', typical: '5000000' });
  assert.deepEqual(warning('price-fake'), { reason: 'TOO_LOW' });
  assert.equal(warning('price-ok'), null);
});

/** Job AI: tin vi phạm rõ ràng bị tự từ chối một lần và báo người đăng; gửi lại vẫn vi phạm thì chờ admin */
test('AI review job refuses clear violations once and notifies the seller', async () => {
  const { prisma } = await import('../../src/lib/prisma.js');
  const { reviewPendingListings } = await import('../../src/features/listings/services/ai-review.service.js');
  const create = (id: string, title: string, description: string) => prisma.listing.create({ data: {
    id, ownerId: 'user-seller', categoryId: 'furniture', title, description, price: 500_000, condition: 'USED_GOOD', status: 'PENDING',
    images: [], location: SAIGON, flagged: true,
  } });
  await create('auto-contact', 'Ghế gỗ', 'Gọi 0912 345 678 nhé.');
  await create('auto-banned', 'Bán súng hơi', 'Còn mới.');
  await create('auto-toy', 'Súng nước cho bé', 'Đồ chơi nhựa.');
  // AI giả: chỉ thấy hàng cấm ở tin súng hơi
  const provider = { generateJson: async (_system: unknown, parts: { text?: string }[]) => {
    const prohibited = !!parts.at(-1)?.text?.includes('súng hơi');
    return { value: { title: '', description: '', condition: 'UNKNOWN', prohibited, mismatch: false, reason: prohibited ? 'Tin bán súng.' : '' } };
  } } as unknown as Parameters<typeof reviewPendingListings>[0];
  await reviewPendingListings(provider, 50);

  const state = async (id: string) => prisma.listing.findUniqueOrThrow({ where: { id }, select: { status: true, reviewReason: true } });
  assert.equal((await state('auto-contact')).status, 'REJECTED');
  assert.match((await state('auto-contact')).reviewReason ?? '', /0912 345 678/);
  assert.equal((await state('auto-banned')).status, 'REJECTED');
  assert.equal((await state('auto-toy')).status, 'PENDING', 'AI không thấy hàng cấm thì admin xem');
  const notices = await prisma.notification.findMany({ where: { userId: 'user-seller', type: { in: ['LISTING_CHANGES_REQUESTED', 'LISTING_REJECTED'] } } });
  const linked = (id: string) => notices.find((n) => n.link === `/create-listing/edit/${id}`)?.type;
  assert.deepEqual([linked('auto-contact'), linked('auto-banned')], ['LISTING_CHANGES_REQUESTED', 'LISTING_REJECTED']);

  await prisma.listing.update({ where: { id: 'auto-contact' }, data: { status: 'PENDING', description: 'Gọi 0912 345 679 nhé.' } });
  await reviewPendingListings(provider, 50);
  assert.equal((await state('auto-contact')).status, 'PENDING', 'lần hai để admin quyết định');
});
