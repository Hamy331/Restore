import assert from 'node:assert/strict';
import { mkdtemp, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { Writable } from 'node:stream';
import test, { mock } from 'node:test';
import { v2 as cloudinary, type UploadApiOptions } from 'cloudinary';
import {
  compressedVideoUrls, contentTypeOf, deliveryUrl, getObject, putObject, readStored, removeObject, storageDriver, thumbWidth,
  validateStorageEnvironment,
} from '../../../src/services/storage.service.js';

const ENV_KEYS = ['STORAGE_DRIVER', 'STORAGE_DISK_ROOT', 'CLOUDINARY_URL', 'CLOUDINARY_ROOT_FOLDER'];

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

test('driver defaults to disk and rejects unknown values', async () => {
  await withEnv({}, async () => assert.equal(storageDriver(), 'disk'));
  await withEnv({ STORAGE_DRIVER: 's3' }, async () => assert.throws(storageDriver, /STORAGE_DRIVER/));
  await withEnv({ STORAGE_DRIVER: 'supabase' }, async () => assert.throws(storageDriver, /STORAGE_DRIVER/));
});

test('contentTypeOf maps image and video extensions', () => {
  assert.equal(contentTypeOf('a.jpg'), 'image/jpeg');
  assert.equal(contentTypeOf('a.png'), 'image/png');
  assert.equal(contentTypeOf('a.webp'), 'image/webp');
  assert.equal(contentTypeOf('a.mp4'), 'video/mp4');
});

test('thumbWidth picks the smallest allowed size that is wide enough', () => {
  assert.equal(thumbWidth('100'), 240);
  assert.equal(thumbWidth('240'), 240);
  assert.equal(thumbWidth('481'), 960);
  assert.equal(thumbWidth(['300', '900']), 480);
  for (const value of [undefined, '', '0', '-1', 'abc', '961', '1.5']) assert.equal(thumbWidth(value), null, String(value));
});

test('disk driver: put, get, remove; no CDN URL; missing file reads as null', async () => {
  const root = await mkdtemp(path.join(tmpdir(), 'storage-'));
  try {
    await withEnv({ STORAGE_DISK_ROOT: root }, async () => {
      await putObject('listings', 'a.png', Buffer.from('png'));
      assert.equal((await getObject('listings', 'a.png'))?.toString(), 'png');
      assert.equal(deliveryUrl('listings', 'a.png', 240), null);
      assert.deepEqual(await readStored('listings', 'a.png'), { bytes: Buffer.from('png'), contentType: 'image/png' });
      await assert.rejects(putObject('listings', 'a.png', Buffer.from('again')), { code: 'EEXIST' });
      await removeObject('listings', 'a.png');
      await removeObject('listings', 'a.png');
      assert.equal(await getObject('listings', 'a.png'), null);
      assert.equal(await readStored('listings', 'a.png'), null);
      await assert.rejects(async () => getObject('listings', '../secret'), /Invalid storage object name/);
    });
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

test('cloudinary driver: public areas get plain CDN URLs, gated areas get signed URLs', async () => {
  await withEnv({ STORAGE_DRIVER: 'cloudinary', CLOUDINARY_URL: 'cloudinary://123:secret@demo' }, async () => {
    validateStorageEnvironment();
    const avatar = deliveryUrl('avatars', 'u_1.jpg')!;
    assert.match(avatar, /^https:\/\/res\.cloudinary\.com\/demo\/image\/upload\/(v1\/)?media\/avatars\/u_1\.jpg$/);
    const thumb = deliveryUrl('feeds', 'u_2.png', 480)!;
    assert.match(thumb, /\/image\/upload\/c_limit,f_auto,q_auto,w_480\/(v1\/)?media\/feeds\/u_2\.png$/);
    const listing = deliveryUrl('listings', 'x.webp', 240)!;
    assert.match(listing, /\/image\/authenticated\/s--[A-Za-z0-9_-]{8}--\/c_limit,f_auto,q_auto,w_240\/(v1\/)?media\/listings\/x\.webp$/);
    const video = deliveryUrl('chat', 'v.mp4')!;
    assert.match(video, /\/video\/authenticated\/s--[A-Za-z0-9_-]{8}--\/(v1\/)?media\/chat\/v\.mp4$/);
  });
});

test('cloudinary driver: Feed videos get a 720p view and an auto-picked poster frame, others are not compressed', async () => {
  await withEnv({ STORAGE_DRIVER: 'cloudinary', CLOUDINARY_URL: 'cloudinary://123:secret@demo' }, async () => {
    const urls = compressedVideoUrls('feed-videos', 'u_1.mov')!;
    assert.match(urls.view, /\/video\/authenticated\/s--[A-Za-z0-9_-]{8}--\/c_limit,q_auto,vc_auto,w_720\/(v1\/)?media\/feed-videos\/u_1\.mp4$/);
    assert.match(urls.poster, /\/video\/authenticated\/s--[A-Za-z0-9_-]{8}--\/c_limit,so_auto,w_720\/(v1\/)?media\/feed-videos\/u_1\.jpg$/);
    // Bản gốc vẫn còn, không biến đổi
    assert.match(deliveryUrl('feed-videos', 'u_1.mov')!, /\/video\/authenticated\/s--[A-Za-z0-9_-]{8}--\/(v1\/)?media\/feed-videos\/u_1\.mov$/);
    assert.equal(compressedVideoUrls('chat', 'v.mp4'), null);
    assert.equal(compressedVideoUrls('feeds', 'a.jpg'), null);
  });
  await withEnv({}, async () => assert.equal(compressedVideoUrls('feed-videos', 'u_1.mp4'), null));
});

test('cloudinary upload: Feed videos ask for background compression matching the view URL', async () => {
  const sent: UploadApiOptions[] = [];
  const upload = mock.method(cloudinary.uploader, 'upload_stream', ((options: UploadApiOptions, done: (error?: Error, result?: object) => void) => {
    sent.push(options);
    return new Writable({ write: (_chunk, _encoding, next) => next(), final: (next) => { done(undefined, { public_id: options.public_id }); next(); } });
  }) as never);
  try {
    await withEnv({ STORAGE_DRIVER: 'cloudinary', CLOUDINARY_URL: 'cloudinary://123:secret@demo' }, async () => {
      await putObject('feed-videos', 'u_1.mp4', Buffer.from('video'));
      await putObject('chat', 'v.mp4', Buffer.from('video'));
      await putObject('feeds', 'a.jpg', Buffer.from('image'));
    });
  } finally {
    upload.mock.restore();
  }
  const [video, chat, image] = sent;
  assert.equal(video.resource_type, 'video');
  assert.equal(video.eager_async, true);
  assert.deepEqual(video.eager, [
    { width: 720, crop: 'limit', quality: 'auto', video_codec: 'auto', format: 'mp4' },
    { width: 720, crop: 'limit', start_offset: 'auto', format: 'jpg' },
  ]);
  // Biến đổi nén sẵn phải trùng URL xem để CDN dùng lại file đã nén
  assert.equal(cloudinary.utils.generate_transformation_string({ ...(video.eager as object[])[0] } as never), 'c_limit,q_auto,vc_auto,w_720');
  assert.equal(chat.eager, undefined);
  assert.equal(image.eager, undefined);
  assert.ok(image.transformation);
});
