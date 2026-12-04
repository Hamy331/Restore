import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { test } from 'node:test';
import { useApi } from './support/context.js';
import { listingBody, PNG } from './support/fixtures.js';

const { ctx } = useApi('phone-verification');

const code = (res: { status: number; body: { code?: string } }) => [res.status, res.body.code];
const blocked = [403, 'PHONE_NOT_VERIFIED'];

/** Chưa xác minh số điện thoại thì không đăng tin, nhắn tin, gửi ảnh, trả giá hay chấp nhận giá */
test('an unverified phone blocks posting, chatting and offers', async () => {
  const { api, tokens } = ctx;
  const { prisma } = await import('../../src/lib/prisma.js');
  const buyer = { token: tokens.buyer }, seller = { token: tokens.seller };

  // Khi cả hai đã xác minh: mở hội thoại, người mua trả giá
  const started = await api.post('/conversations', { ...buyer, body: { listingId: 'listing-1' } });
  assert.equal(started.status, 201, JSON.stringify(started.body));
  const id = started.body.data.id;
  const offerBody = (offerPrice: number) => ({ clientId: randomUUID(), text: `Giá bạn đề nghị: ${offerPrice}`, offerPrice, listingId: 'listing-1' });
  const offer = await api.post(`/conversations/${id}/messages`, { ...buyer, body: offerBody(100000) });
  assert.equal(offer.status, 201, JSON.stringify(offer.body));
  const offerId = offer.body.data.listingPreview?.offerId;
  assert.ok(offerId, JSON.stringify(offer.body));

  await prisma.user.updateMany({ where: { id: { in: ['user-buyer', 'user-seller'] } }, data: { phoneVerifiedAt: null } });

  assert.deepEqual(code(await api.post('/listings', { ...buyer, body: listingBody() })), blocked);
  const draft = await api.post('/listings/drafts', { ...buyer, body: { title: 'Nháp chưa xác minh' } });
  assert.equal(draft.status, 201, JSON.stringify(draft.body));
  assert.deepEqual(code(await api.post(`/listings/drafts/${draft.body.data.id}/publish`, buyer)), blocked);
  assert.deepEqual(code(await api.post('/conversations', { ...buyer, body: { listingId: 'listing-2' } })), blocked);
  assert.deepEqual(code(await api.post(`/conversations/${id}/messages`, { ...buyer, body: { clientId: randomUUID(), text: 'Còn hàng không?' } })), blocked);
  assert.deepEqual(code(await api.post(`/conversations/${id}/messages`, { ...buyer, body: offerBody(90000) })), blocked);
  assert.deepEqual(
    code(await api.post(`/conversations/${id}/media?clientId=${randomUUID()}`, { ...buyer, raw: PNG, contentType: 'application/octet-stream' })),
    blocked,
  );
  assert.deepEqual(code(await api.post(`/conversations/${id}/offers/${offerId}`, { ...seller, body: { action: 'accept' } })), blocked);

  // Người dùng vẫn trả lời được admin (VD admin hỏi về tin bị báo cáo)
  const withAdmin = await api.post('/conversations', { token: tokens.admin, body: { recipientId: 'user-buyer' } });
  assert.equal(withAdmin.status, 201, JSON.stringify(withAdmin.body));
  const reply = await api.post(`/conversations/${withAdmin.body.data.id}/messages`, { ...buyer, body: { clientId: randomUUID(), text: 'Dạ em sửa ngay' } });
  assert.equal(reply.status, 201, JSON.stringify(reply.body));

  // Xem tin vẫn mở cho mọi người
  assert.equal((await api.get('/listings/listing-1', buyer)).status, 200);

  // Xác minh xong thì giao dịch lại bình thường
  await prisma.user.updateMany({ where: { id: { in: ['user-buyer', 'user-seller'] } }, data: { phoneVerifiedAt: new Date() } });
  const sent = await api.post(`/conversations/${id}/messages`, { ...buyer, body: { clientId: randomUUID(), text: 'Còn hàng không?' } });
  assert.equal(sent.status, 201, JSON.stringify(sent.body));
  const accepted = await api.post(`/conversations/${id}/offers/${offerId}`, { ...seller, body: { action: 'accept' } });
  assert.notDeepEqual(code(accepted), blocked);
});

/** REQUIRE_VERIFIED_PHONE=false tắt yêu cầu (VD khi dịch vụ SMS tạm hỏng) */
test('the requirement can be switched off', async () => {
  const { api, tokens } = ctx;
  const { prisma } = await import('../../src/lib/prisma.js');
  await prisma.user.update({ where: { id: 'user-buyer' }, data: { phoneVerifiedAt: null } });
  process.env.REQUIRE_VERIFIED_PHONE = 'false';
  try {
    const res = await api.post('/conversations', { token: tokens.buyer, body: { listingId: 'listing-3' } });
    assert.equal(res.status, 201, JSON.stringify(res.body));
  } finally {
    delete process.env.REQUIRE_VERIFIED_PHONE;
  }
});
