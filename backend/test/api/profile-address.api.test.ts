import assert from 'node:assert/strict';
import { test } from 'node:test';
import { useApi } from './support/context.js';

const { ctx } = useApi('profile-address');

/** Địa chỉ trong hồ sơ: chỉ chủ tài khoản thấy, phường phải thuộc tỉnh đã chọn */
test('profile address: save, validate, clear', async () => {
  const { api, tokens } = ctx;
  const me = { token: tokens.seller };

  const initial = await api.get('/users/me', me);
  assert.equal(initial.status, 200);
  assert.equal(initial.body.data.address, null, 'chưa có địa chỉ');

  const saved = await api.patch('/users/me', {
    ...me, body: { address: { provinceCode: '79', wardCode: '25747', streetAddress: '  12   Lê Lợi ' } },
  });
  assert.equal(saved.status, 200, JSON.stringify(saved.body));
  assert.deepEqual(saved.body.data.address, {
    provinceCode: '79', provinceName: 'Thành phố Hồ Chí Minh',
    wardCode: '25747', wardName: 'Phường Thủ Dầu Một', streetAddress: '12 Lê Lợi',
  });

  const reloaded = await api.get('/users/me', me);
  assert.equal(reloaded.body.data.address.streetAddress, '12 Lê Lợi');

  // Người khác xem hồ sơ công khai không thấy địa chỉ
  const seen = await api.get(`/users/${reloaded.body.data.id}`, { token: tokens.buyer });
  assert.equal(seen.status, 200);
  assert.equal(seen.body.data.address, undefined);

  const wrongWard = await api.patch('/users/me', { ...me, body: { address: { provinceCode: '79', wardCode: '00004' } } });
  assert.deepEqual([wrongWard.status, wrongWard.body.code, wrongWard.body.field], [422, 'INVALID_ADDRESS', 'address.wardCode']);
  const noProvince = await api.patch('/users/me', { ...me, body: { address: { wardCode: '25747' } } });
  assert.deepEqual([noProvince.status, noProvince.body.field], [422, 'address.provinceCode']);
  const tooLong = await api.patch('/users/me', {
    ...me, body: { address: { provinceCode: '79', wardCode: '25747', streetAddress: 'x'.repeat(201) } },
  });
  assert.deepEqual([tooLong.status, tooLong.body.field], [422, 'address.streetAddress']);

  const cleared = await api.patch('/users/me', { ...me, body: { address: null } });
  assert.equal(cleared.status, 200);
  assert.equal(cleared.body.data.address, null);
});
