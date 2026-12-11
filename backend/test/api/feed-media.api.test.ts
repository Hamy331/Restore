import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { useApi } from './support/context.js';
import { PNG } from './support/fixtures.js';

const { ctx } = useApi('feed-media');
const VIDEO = readFileSync(new URL('../unit/features/media/fixtures/video-60s.mp4', import.meta.url));

/** Bài Bảng tin có nhiều ảnh / video theo thứ tự; app cũ gửi imageUrl vẫn được; video phải của chính người đăng */
test('feed posts: several photos and videos in one post', async () => {
  const { api, tokens } = ctx;
  const upload = async (token: string) =>
    (await api.post('/media/images', { token, raw: PNG, contentType: 'image/png' })).body.data.imageUrl as string;
  const uploadVideo = async (token: string) => {
    const res = await api.post('/media/videos', { token, raw: VIDEO, contentType: 'video/mp4' });
    assert.equal(res.status, 201, JSON.stringify(res.body));
    return res.body.data.videoUrl as string;
  };

  const [first, second] = [await upload(tokens.admin), await upload(tokens.admin)];
  const video = await uploadVideo(tokens.admin);
  const media = [{ type: 'IMAGE', url: first }, { type: 'VIDEO', url: video }, { type: 'IMAGE', url: second }];
  const created = await api.post('/feeds', { token: tokens.admin, body: { text: 'Dọn kho cuối năm', media } });
  assert.equal(created.status, 201, JSON.stringify(created.body));
  assert.deepEqual(created.body.data.media, media);
  // App cũ chỉ hiện một: ảnh đầu tiên và video đầu tiên
  assert.deepEqual([created.body.data.imageUrl, created.body.data.videoUrl], [first, video]);
  const shown = await api.get(`/feeds/${created.body.data.id}`, { token: tokens.buyer });
  assert.deepEqual(shown.body.data.media, media);
  // Lưu trên disk (dev / test): phát file gốc, không nén nên không có ảnh bìa (app tự lấy khung hình đầu)
  const videoPath = video.replace('/api/v1', '');
  assert.equal((await api.get(videoPath, { token: tokens.buyer })).status, 200);
  assert.equal((await api.get(`${videoPath}/poster`, { token: tokens.buyer })).status, 404);

  const legacy = await api.post('/feeds', { token: tokens.admin, body: { text: 'App cũ', imageUrl: second } });
  assert.equal(legacy.status, 201, JSON.stringify(legacy.body));
  assert.deepEqual(legacy.body.data.media, [{ type: 'IMAGE', url: second }]);

  const eleven = Array.from({ length: 11 }, () => ({ type: 'IMAGE', url: first }));
  const tooMany = await api.post('/feeds', { token: tokens.admin, body: { media: eleven } });
  assert.deepEqual([tooMany.status, tooMany.body.code], [422, 'TOO_MANY_MEDIA']);

  // Video của người khác thì không đăng được, không tạo bài
  const before = (await api.get('/feeds?limit=50', { token: tokens.buyer })).body.data.items.length;
  const stolen = await api.post('/feeds', {
    token: tokens.buyer,
    body: { media: [{ type: 'IMAGE', url: await upload(tokens.buyer) }, { type: 'VIDEO', url: video }] },
  });
  assert.deepEqual([stolen.status, stolen.body.code], [400, 'INVALID_VIDEO']);
  assert.equal((await api.get('/feeds?limit=50', { token: tokens.buyer })).body.data.items.length, before);
});

test('direct video upload: disk storage sends the app back to the server upload', async () => {
  const { api, tokens } = ctx;
  assert.equal((await api.post('/media/videos/direct', { body: { extension: 'mp4' } })).status, 401);
  const ticket = await api.post('/media/videos/direct', { token: tokens.buyer, body: { extension: 'mp4' } });
  assert.deepEqual([ticket.status, ticket.body.code], [409, 'DIRECT_UPLOAD_UNAVAILABLE']);
  const wrongType = await api.post('/media/videos/direct', { token: tokens.buyer, body: { extension: 'avi' } });
  assert.deepEqual([wrongType.status, wrongType.body.code], [415, 'INVALID_VIDEO']);
  const foreign = await api.post('/media/videos/direct/confirm', {
    token: tokens.buyer, body: { videoUrl: '/api/v1/media/feed-videos/someone_12345678-1234-1234-1234-123456789012.mp4' },
  });
  assert.deepEqual([foreign.status, foreign.body.code], [400, 'INVALID_VIDEO']);
});
