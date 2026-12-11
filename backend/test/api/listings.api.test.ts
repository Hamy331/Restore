import assert from 'node:assert/strict';
import { test } from 'node:test';
import { useApi } from './support/context.js';
import { PNG, listingBody, pendingVersion } from './support/fixtures.js';

const { ctx, expect } = useApi('listings');

test('listings: public feed', async () => {
  const { api, tokens } = ctx;
  expect('feed newest', await api.get('/listings?filter=newest&page=1&limit=2'));
  expect('feed page 2', await api.get('/listings?page=2&limit=2'));
  expect('feed legacy pageSize', await api.get('/listings?pageSize=1'));
  expect('feed nearby', await api.get('/listings?filter=nearby&latitude=10.78&longitude=106.70'));
  expect('feed nearby without location', await api.get('/listings?filter=nearby'));
  expect('feed exchange filter removed', await api.get('/listings?filter=exchange'));
  expect('feed search', await api.get('/listings?q=gh%E1%BA%BF&categoryId=furniture&minPrice=1000&maxPrice=2000000'));
  expect('feed invalid limit', await api.get('/listings?limit=500'));
  expect('feed as buyer', await api.get('/listings', { token: tokens.buyer }));
  expect('recommended', await api.get('/listings/recommended?limit=5'));
  expect('detail', await api.get('/listings/listing-1'));
  expect('detail missing', await api.get('/listings/nope'));
});

test('listings: favorites', async () => {
  const { api, tokens } = ctx;
  expect('favorite as guest', await api.post('/listings/listing-1/favorite'));
  expect('favorite as admin', await api.post('/listings/listing-1/favorite', { token: tokens.admin }));
  expect('favorite add', await api.post('/listings/listing-1/favorite', { token: tokens.buyer }));
  expect('favorite add again (PUT)', await api.put('/listings/listing-1/favorite', { token: tokens.buyer }));
  expect('favorite missing listing', await api.post('/listings/nope/favorite', { token: tokens.buyer }));
  expect('favorite check', await api.get('/listings/listing-1/favorite', { token: tokens.buyer }));
  expect('favorites list', await api.get('/listings/favorites', { token: tokens.buyer }));
  expect('feed shows favorite', await api.get('/listings?limit=10', { token: tokens.buyer }));
  expect('favorite remove', await api.delete('/listings/listing-1/favorite', { token: tokens.buyer }));
  expect('favorite check after remove', await api.get('/listings/listing-1/favorite', { token: tokens.buyer }));
});

test('listings: create, images, moderation, status', async () => {
  const { api, tokens } = ctx;
  expect('create invalid', await api.post('/listings', { token: tokens.buyer, body: { title: 'x' } }));
  expect('create as guest', await api.post('/listings', { body: listingBody() }));
  const created = expect('create', await api.post('/listings', { token: tokens.buyer, body: listingBody() }));
  const id = created.body.data.id;
  expect('mine detail', await api.get(`/listings/mine/${id}`, { token: tokens.buyer }));
  expect('mine detail of other user', await api.get(`/listings/mine/${id}`, { token: tokens.seller }));
  expect('upload invalid image', await api.post(`/listings/${id}/images`, { token: tokens.buyer, raw: 'not an image', contentType: 'image/png' }));
  const image = expect('upload image', await api.post(`/listings/${id}/images`, { token: tokens.buyer, raw: PNG, contentType: 'image/png' }));
  const second = await api.post(`/listings/${id}/images`, { token: tokens.buyer, raw: PNG, contentType: 'image/png' });
  const urls = [second.body.data.url, image.body.data.url];
  expect('reorder images', await api.put(`/listings/${id}/images`, { token: tokens.buyer, body: { images: urls } }));
  const filename = String(image.body.data.url).split('/').pop();
  const media = await api.get(`/listings/media/${filename}`, { token: tokens.buyer });
  expect('media as owner', { ...media, body: { bytes: media.status === 200 ? PNG.length : media.body } });
  expect('media as guest before approval', await api.get(`/listings/media/${filename}`));
  expect('update listing', await api.put(`/listings/${id}`, { token: tokens.buyer, body: listingBody('Tin đã sửa qua API') }));

  expect('admin pending as user', await api.get('/admin/listings?status=PENDING', { token: tokens.buyer }));
  const updatedAt = await pendingVersion(api, tokens.admin, id);
  expect('decision invalid', await api.post(`/admin/listings/${id}/decision`, { token: tokens.admin, body: { action: 'MAYBE', reason: '', updatedAt } }));
  expect('decision approve', await api.post(`/admin/listings/${id}/decision`, { token: tokens.admin, body: { action: 'APPROVE', reason: '', updatedAt } }));
  expect('detail after approve', await api.get(`/listings/${id}`));

  expect('status invalid', await api.patch(`/listings/${id}/status`, { token: tokens.buyer, body: { status: 'PENDING' } }));
  expect('status hide', await api.patch(`/listings/${id}/status`, { token: tokens.buyer, body: { status: 'HIDDEN' } }));
  // Tin chỉ trao đổi cũ còn giá 0: phải nhập giá rồi mới hiện lại
  const { prisma } = await import('../../src/lib/prisma.js');
  const { price } = await prisma.listing.update({ where: { id }, data: { price: 0 }, select: { price: true } });
  expect('status show without price', await api.patch(`/listings/${id}/status`, { token: tokens.buyer, body: { status: 'AVAILABLE' } }));
  await prisma.listing.update({ where: { id }, data: { price: 1_500_000 } });
  assert.equal(price.toString(), '0');
  expect('status show', await api.patch(`/listings/${id}/status`, { token: tokens.buyer, body: { status: 'AVAILABLE' } }));
  expect('status sold', await api.patch(`/listings/${id}/status`, { token: tokens.buyer, body: { status: 'SOLD' } }));
  expect('mine', await api.get('/listings/mine', { token: tokens.buyer }));
  expect('mine filtered', await api.get('/listings/mine?status=SOLD&page=1&pageSize=5', { token: tokens.buyer }));
});

test('listings: drafts', async () => {
  const { api, tokens } = ctx;
  const draft = expect('draft create', await api.post('/listings/drafts', { token: tokens.buyer, body: { title: 'Nháp' } }));
  const id = draft.body.data.id;
  expect('draft update', await api.put(`/listings/drafts/${id}`, { token: tokens.buyer, body: listingBody('Nháp đã đủ thông tin') }));
  expect('draft publish without image', await api.post(`/listings/drafts/${id}/publish`, { token: tokens.buyer }));
  await api.post(`/listings/${id}/images`, { token: tokens.buyer, raw: PNG, contentType: 'image/png' });
  expect('draft publish', await api.post(`/listings/drafts/${id}/publish`, { token: tokens.buyer }));
  expect('draft delete after publish', await api.delete(`/listings/drafts/${id}`, { token: tokens.buyer }));
  const other = await api.post('/listings/drafts', { token: tokens.buyer, body: {} });
  expect('draft delete', await api.delete(`/listings/drafts/${other.body.data.id}`, { token: tokens.buyer }));
});

test('listings: my drafts, last edited first', async () => {
  const { api, tokens } = ctx;
  const first = (await api.post('/listings/drafts', { token: tokens.buyer, body: { title: 'Nháp một' } })).body.data.id;
  const second = (await api.post('/listings/drafts', { token: tokens.buyer, body: { title: 'Nháp hai' } })).body.data.id;
  await api.put(`/listings/drafts/${first}`, { token: tokens.buyer, body: { title: 'Nháp một đã sửa' } });
  const drafts = await api.get('/listings/mine?status=DRAFT', { token: tokens.buyer });
  assert.equal(drafts.status, 200);
  assert.deepEqual(drafts.body.data.map((item: { id: string }) => item.id).slice(0, 2), [first, second]);
  assert.equal(drafts.body.data[0].title, 'Nháp một đã sửa');
  for (const id of [first, second]) await api.delete(`/listings/drafts/${id}`, { token: tokens.buyer });
});

test('listings: draft limit by package', async () => {
  const { api, tokens } = ctx;
  const start = await api.get('/listings/drafts/quota', { token: tokens.buyer });
  assert.equal(start.status, 200);
  assert.equal(start.body.data.limit, 3);
  assert.equal(start.body.data.tier, 'PERSONAL');
  const ids: string[] = [];
  for (let i = start.body.data.used; i < start.body.data.limit; i++) {
    const draft = await api.post('/listings/drafts', { token: tokens.buyer, body: { title: `Nháp ${i}` } });
    assert.equal(draft.status, 201);
    ids.push(draft.body.data.id);
  }
  expect('draft over limit', await api.post('/listings/drafts', { token: tokens.buyer, body: { title: 'Nháp thừa' } }));
  expect('draft quota full', await api.get('/listings/drafts/quota', { token: tokens.buyer }));
  // Xóa một nháp thì lưu được nháp mới
  await api.delete(`/listings/drafts/${ids.pop()}`, { token: tokens.buyer });
  const again = await api.post('/listings/drafts', { token: tokens.buyer, body: { title: 'Nháp mới' } });
  assert.equal(again.status, 201);
  ids.push(again.body.data.id);
  for (const id of ids) await api.delete(`/listings/drafts/${id}`, { token: tokens.buyer });
});

/** Đổi biến môi trường trong lúc chạy [run], xong trả lại như cũ */
async function withEnv(values: Record<string, string>, run: () => Promise<void>) {
  const saved = Object.fromEntries(Object.keys(values).map((key) => [key, process.env[key]]));
  Object.assign(process.env, values);
  try {
    await run();
  } finally {
    for (const [key, value] of Object.entries(saved)) {
      if (value === undefined) delete process.env[key];
      else process.env[key] = value;
    }
  }
}

test('listings: private media on Cloudinary (302 for the app, signed URL as JSON for admin web)', async () => {
  const { api, tokens } = ctx;
  const created = await api.post('/listings', { token: tokens.buyer, body: listingBody('Tin chờ duyệt có ảnh trên CDN') });
  const id = created.body.data.id;
  const upload = await api.post(`/listings/${id}/images`, { token: tokens.buyer, raw: PNG, contentType: 'image/png' });
  const filename = String(upload.body.data.url).split('/').pop()!;
  const path = `/listings/media/${filename}`;
  const signed = new RegExp(`^https://res\.cloudinary\.com/demo/image/authenticated/s--[^/]+--/(v1/)?media/listings/${filename.replace(/\.\w+$/, '')}\.png$`);

  await withEnv({ STORAGE_DRIVER: 'cloudinary', CLOUDINARY_URL: 'cloudinary://123:secret@demo' }, async () => {
    // App (không gửi ?as=url) vẫn nhận 302 sang CDN như cũ
    const redirect = await api.get(path, { token: tokens.buyer, redirect: 'manual' });
    assert.equal(redirect.status, 302);
    assert.match(redirect.headers.get('location') ?? '', signed);

    // Admin duyệt tin: JSON { url } có chữ ký, không cache
    const admin = await api.get(`${path}?as=url`, { token: tokens.admin });
    assert.equal(admin.status, 200);
    assert.equal(admin.body.success, true);
    assert.match(admin.body.data.url, signed);
    assert.equal(admin.headers.get('cache-control'), 'private, no-store');

    // Không có quyền thì vẫn 404, cờ as=url không mở được ảnh chưa duyệt
    assert.equal((await api.get(`${path}?as=url`)).status, 404);
    assert.equal((await api.get(`${path}?as=url`, { token: tokens.seller })).status, 404);

    // Ảnh bảng tin (khu công khai) cũng trả URL thay cho 302 khi xin ?as=url
    const feed = await api.get('/media/feeds/user-buyer_00000000-0000-4000-8000-000000000000.png?as=url');
    assert.equal(feed.status, 200);
    assert.match(feed.body.data.url, /^https:\/\/res\.cloudinary\.com\/demo\/image\/upload\/(v1\/)?media\/feeds\//);
  });

  // Lưu trên đĩa: ?as=url vẫn gửi byte ảnh (admin hiện qua blob)
  const disk = await api.get(`${path}?as=url`, { token: tokens.admin });
  assert.equal(disk.status, 200);
  assert.equal(disk.headers.get('content-type'), 'image/png', JSON.stringify(disk.body));
});
