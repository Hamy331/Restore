import assert from 'node:assert/strict';
import test from 'node:test';
import { input } from '../../../../src/features/feeds/feed.validator.js';
import { feedPostLimit, vnDayStart } from '../../../../src/features/partners/feed-limits.js';

const image = '/api/v1/media/feeds/seller_12345678-1234-1234-1234-123456789012.jpg';
const video = '/api/v1/media/feed-videos/seller_12345678-1234-1234-1234-123456789012.mp4';

test('Feed posts per day: personal 1, Professional / Đối tác 3', () => {
  assert.deepEqual([feedPostLimit(false), feedPostLimit(true)], [1, 3]);
});

test('the daily count resets at midnight Vietnam time', () => {
  assert.equal(vnDayStart(new Date('2026-12-07T16:59:59Z')).toISOString(), '2026-12-06T17:00:00.000Z');
  assert.equal(vnDayStart(new Date('2026-12-07T17:00:00Z')).toISOString(), '2026-12-07T17:00:00.000Z');
});

test('a post takes up to 10 photos and videos in order; old apps still send one imageUrl or videoUrl', () => {
  const photo = (n: number) => `/api/v1/media/feeds/seller_12345678-1234-1234-1234-1234567890${String(n).padStart(2, '0')}.jpg`;
  const media = [{ type: 'IMAGE', url: image }, { type: 'VIDEO', url: video }, { type: 'IMAGE', url: photo(1) }];
  assert.deepEqual(input({ text: '', media }).media, media);
  assert.deepEqual(input({ text: '', videoUrl: video }).media, [{ type: 'VIDEO', url: video }]);
  assert.deepEqual(input({ text: 'Ảnh', imageUrl: image }).media, [{ type: 'IMAGE', url: image }]);
  assert.deepEqual(input({ text: 'Chỉ chữ' }).media, []);

  const ten = Array.from({ length: 10 }, (_, n) => ({ type: 'IMAGE', url: photo(n) }));
  assert.equal(input({ media: ten }).media.length, 10);
  assert.throws(() => input({ media: [...ten, { type: 'IMAGE', url: photo(10) }] }), { code: 'TOO_MANY_MEDIA' });
  assert.throws(() => input({ media: [{ type: 'IMAGE', url: image }, { type: 'IMAGE', url: image }] }), { code: 'DUPLICATE_MEDIA' });
  assert.throws(() => input({ media: [{ type: 'AUDIO', url: image }] }), { code: 'INVALID_MEDIA' });
  assert.throws(() => input({ media: [{ type: 'IMAGE', url: video }] }), { code: 'INVALID_IMAGE' });
  assert.throws(() => input({ media: [{ type: 'VIDEO', url: 'https://other.example/v.mp4' }] }), { code: 'INVALID_VIDEO' });
  assert.throws(() => input({ media: [{ type: 'IMAGE', url: image, extra: 1 }] }), { code: 'INVALID_MEDIA' });
  assert.throws(() => input({ media: 'x' }), { code: 'INVALID_MEDIA' });
  assert.throws(() => input({ media, imageUrl: image }), { code: 'INVALID_FIELDS' });
  assert.throws(() => input({ text: '', imageUrl: image, videoUrl: video }), { code: 'IMAGE_AND_VIDEO' });
  assert.throws(() => input({ text: '', media: [] }), { code: 'EMPTY_POST' });
});

test('comments take one image and no video', () => {
  assert.equal(input({ text: '', imageUrl: image }, true).imageUrl, image);
  assert.throws(() => input({ text: 'Bình luận', videoUrl: video }, true), { code: 'INVALID_FIELDS' });
  assert.throws(() => input({ text: 'Bình luận', media: [] }, true), { code: 'INVALID_FIELDS' });
});
