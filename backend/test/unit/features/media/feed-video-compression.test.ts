import assert from 'node:assert/strict';
import test, { mock } from 'node:test';
import {
  feedVideoPosterUrl, readFeedVideo, readFeedVideoPoster, resetCompressedReadyCache,
} from '../../../../src/features/media/services/feed-video.service.js';

const ENV_KEYS = ['STORAGE_DRIVER', 'STORAGE_DISK_ROOT', 'CLOUDINARY_URL', 'CLOUDINARY_ROOT_FOLDER'];
const CLOUD = { STORAGE_DRIVER: 'cloudinary', CLOUDINARY_URL: 'cloudinary://123:secret@demo' };
const name = 'seller_12345678-1234-1234-1234-123456789012.mov';
const url = `/api/v1/media/feed-videos/${name}`;

/** Chạy [work] với biến môi trường tạm, trả lại như cũ sau đó */
async function withEnv(env: Record<string, string>, work: () => Promise<void>) {
  const saved = Object.fromEntries(ENV_KEYS.map((key) => [key, process.env[key]]));
  for (const key of ENV_KEYS) delete process.env[key];
  Object.assign(process.env, env);
  try {
    await work();
  } finally {
    for (const key of ENV_KEYS) {
      if (saved[key] === undefined) delete process.env[key];
      else process.env[key] = saved[key];
    }
  }
}

/** Giả lập CDN trả [status] cho lượt kiểm bản nén; không gọi mạng thật */
function fakeCdn(status: number | 'down') {
  return mock.method(globalThis, 'fetch', async () => {
    if (status === 'down') throw new TypeError('fetch failed');
    return new Response(null, { status });
  });
}

test('cloudinary: plays the compressed copy once it exists and remembers that', async () => {
  resetCompressedReadyCache();
  const cdn = fakeCdn(200);
  try {
    await withEnv(CLOUD, async () => {
      const first = await readFeedVideo(name);
      assert.equal(first.final, true);
      assert.match((first.file as { url: string }).url, /\/c_limit,q_auto,vc_auto,w_720\/(v1\/)?media\/feed-videos\/seller_[^/]+\.mp4$/);
      const [checked, init] = cdn.mock.calls[0].arguments as [string, RequestInit];
      assert.equal(checked, (first.file as { url: string }).url);
      assert.equal(init.method, 'HEAD');
      await readFeedVideo(name);
      assert.equal(cdn.mock.callCount(), 1, 'đã biết có bản nén thì không kiểm lại');
    });
  } finally {
    cdn.mock.restore();
  }
});

test('cloudinary: falls back to the original while compression is still running or the CDN is down', async () => {
  for (const status of [423, 404, 'down'] as const) {
    resetCompressedReadyCache();
    const cdn = fakeCdn(status);
    try {
      await withEnv(CLOUD, async () => {
        const result = await readFeedVideo(name);
        assert.equal(result.final, false, String(status));
        assert.match((result.file as { url: string }).url, /\/video\/authenticated\/s--[A-Za-z0-9_-]{8}--\/(v1\/)?media\/feed-videos\/seller_[^/]+\.mov$/);
        await readFeedVideo(name);
        assert.equal(cdn.mock.callCount(), 2, 'chưa có bản nén thì lần sau kiểm lại');
      });
    } finally {
      cdn.mock.restore();
    }
  }
});

test('poster: Cloudinary gives an auto-picked JPG frame, disk has none', async () => {
  await withEnv(CLOUD, async () => {
    assert.equal(feedVideoPosterUrl(url), `${url}/poster`);
    assert.match(readFeedVideoPoster(name)!, /\/c_limit,so_auto,w_720\/(v1\/)?media\/feed-videos\/seller_[^/]+\.jpg$/);
    assert.equal(feedVideoPosterUrl('/api/v1/media/feeds/a.jpg'), null);
    assert.throws(() => readFeedVideoPoster('../x.mp4'), { code: 'MEDIA_NOT_FOUND' });
  });
  await withEnv({}, async () => {
    assert.equal(feedVideoPosterUrl(url), null);
    assert.equal(readFeedVideoPoster(name), null);
  });
});
