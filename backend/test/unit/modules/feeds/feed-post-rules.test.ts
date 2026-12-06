import assert from 'node:assert/strict';
import test from 'node:test';
import { input } from '../../../../src/modules/feeds/feed.validator.js';
import { feedPostLimit, vnDayStart } from '../../../../src/modules/partners/feed-limits.js';

const image = '/api/v1/media/feeds/seller_12345678-1234-1234-1234-123456789012.jpg';
const video = '/api/v1/media/feed-videos/seller_12345678-1234-1234-1234-123456789012.mp4';

test('Feed posts per day: personal 1, Professional / Đối tác 3', () => {
  assert.deepEqual([feedPostLimit(false), feedPostLimit(true)], [1, 3]);
});

test('the daily count resets at midnight Vietnam time', () => {
  assert.equal(vnDayStart(new Date('2026-12-07T16:59:59Z')).toISOString(), '2026-12-06T17:00:00.000Z');
  assert.equal(vnDayStart(new Date('2026-12-07T17:00:00Z')).toISOString(), '2026-12-07T17:00:00.000Z');
});

test('a post has an image or an uploaded video, not both; comments take no video', () => {
  assert.equal(input({ text: '', videoUrl: video }).videoUrl, video);
  assert.equal(input({ text: 'Ảnh', imageUrl: image }).videoUrl, null);
  assert.throws(() => input({ text: '', imageUrl: image, videoUrl: video }), { code: 'IMAGE_AND_VIDEO' });
  assert.throws(() => input({ text: '', videoUrl: 'https://other.example/v.mp4' }), { code: 'INVALID_VIDEO' });
  assert.throws(() => input({ text: 'Bình luận', videoUrl: video }, true), { code: 'INVALID_FIELDS' });
});
