import assert from 'node:assert/strict';
import test from 'node:test';
import { readFile, mkdtemp, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import path from 'node:path';
import http from 'node:http';
import express from 'express';
import { prisma } from '../../../../src/lib/prisma.js';
import { mediaRouter } from '../../../../src/features/media/routes/media.route.js';
import { assertFeedVideo, checkedVideoInfo, inspectVideo, isFeedVideoUrl, uploadFeedVideo, VIDEO_MAX_BYTES } from '../../../../src/features/media/services/feed-video.service.js';
import { videoRange } from '../../../../src/features/media/video-range.js';

const url = '/api/v1/media/feed-videos/seller_12345678-1234-1234-1234-123456789012.mp4';
test('actual media accepts exactly 60 seconds and rejects 61 seconds, invalid bytes and oversize files', async () => {
  const valid = await readFile(new URL('./fixtures/video-60s.mp4', import.meta.url));
  assert.equal((await inspectVideo(valid)).durationSeconds, 60);
  await assert.rejects(inspectVideo(await readFile(new URL('./fixtures/video-61s.mp4', import.meta.url))), { code: 'VIDEO_TOO_LONG' });
  await assert.rejects(inspectVideo(Buffer.from('not video')), { code: 'INVALID_VIDEO' });
  await assert.rejects(inspectVideo(Buffer.alloc(VIDEO_MAX_BYTES + 1)), { code: 'VIDEO_TOO_LARGE' });
});

test('metadata rejects audio, missing packets, unknown duration and longer secondary tracks', () => {
  const base = { format: { duration: '60', format_name: 'mov,mp4' }, streams: [{ codec_type: 'video', duration: '60', nb_read_packets: '60' }], packets: [{ pts_time: '0', duration_time: '60' }] };
  assert.equal(checkedVideoInfo(base).durationSeconds, 60);
  for (const info of [
    { ...base, streams: [{ codec_type: 'audio', duration: '1', nb_read_packets: '1' }] },
    { ...base, streams: [{ codec_type: 'video', duration: '60', nb_read_packets: '0' }] },
    { ...base, format: { duration: 'N/A', format_name: 'mov' } },
    { ...base, packets: [] },
  ]) assert.throws(() => checkedVideoInfo(info), { code: 'INVALID_VIDEO' });
  assert.throws(() => checkedVideoInfo({ ...base, streams: [...base.streams, { codec_type: 'audio', duration: '61' }] }), { code: 'VIDEO_TOO_LONG' });
  assert.throws(() => checkedVideoInfo({ ...base, packets: [{ pts_time: '0', duration_time: '60.04' }] }), { code: 'VIDEO_TOO_LONG' });
});

test('actual packet timestamps reject a 61-second MP4 with forged 60-second headers', async () => {
  const bytes = await readFile(new URL('./fixtures/video-61s.mp4', import.meta.url));
  let movieScale = 0;
  for (const atom of ['mvhd', 'mdhd']) {
    const offset = bytes.indexOf(Buffer.from(atom));
    assert.ok(offset > 0);
    assert.equal(bytes[offset + 4], 0);
    const scale = bytes.readUInt32BE(offset + 16);
    if (atom === 'mvhd') movieScale = scale;
    bytes.writeUInt32BE(60 * scale, offset + 20);
  }
  const track = bytes.indexOf(Buffer.from('tkhd'));
  assert.ok(track > 0);
  bytes.writeUInt32BE(60 * movieScale, track + 24);
  await assert.rejects(inspectVideo(bytes), { code: 'VIDEO_TOO_LONG' });
});

test('packet timing handles nonzero start times and discarded audio priming', () => {
  const info = { format: { duration: '60', format_name: 'mov,mp4' }, streams: [{ codec_type: 'video', duration: '60', nb_read_packets: '60' }],
    packets: [{ pts_time: '10', duration_time: '60' }, { pts_time: '-2', duration_time: '0.02', flags: 'KD' }] };
  assert.equal(checkedVideoInfo(info).durationSeconds, 60);
});

test('a Feed post may only attach a verified video uploaded by the poster (any account)', async () => {
  let upload: { ownerId: string; bytes: number; durationSeconds: number } | null = { ownerId: 'other', bytes: 100, durationSeconds: 60 };
  const db = { feedVideoUpload: { findUnique: async () => upload } };
  await assert.rejects(assertFeedVideo(db as never, 'seller', url), { code: 'INVALID_VIDEO' });
  upload = { ownerId: 'seller', bytes: 100, durationSeconds: 60 };
  await assertFeedVideo(db as never, 'seller', url);
  upload = { ownerId: 'seller', bytes: 100, durationSeconds: 61 };
  await assert.rejects(assertFeedVideo(db as never, 'seller', url), { code: 'INVALID_VIDEO' });
  upload = null;
  await assert.rejects(assertFeedVideo(db as never, 'seller', url), { code: 'INVALID_VIDEO' });
  await assertFeedVideo(db as never, 'seller', null);
  assert.equal(isFeedVideoUrl(url), true);
  for (const value of [[url], 'https://other.example/video.mp4', '/api/v1/media/feed-videos/../secret', url + '?x=1',
    '/api/v1/media/listing-videos/seller_12345678-1234-1234-1234-123456789012.mp4']) assert.equal(isFeedVideoUrl(value), false);
});

test('disk video supports bounded, suffix and open-ended byte ranges', () => {
  assert.deepEqual(videoRange('bytes=2-4', 10), { start: 2, end: 4 });
  assert.deepEqual(videoRange('bytes=8-', 10), { start: 8, end: 9 });
  assert.deepEqual(videoRange('bytes=-3', 10), { start: 7, end: 9 });
  for (const value of ['bytes=10-', 'bytes=5-2', 'bytes=-0', 'bytes=0-1,3-4', 'invalid']) assert.equal(videoRange(value, 10), null);
});

test('verified upload is stored with ownership metadata and served with HTTP byte ranges', async () => {
  const root = await mkdtemp(path.join(tmpdir(), 'feed-video-http-'));
  const storage = { driver: process.env.STORAGE_DRIVER, root: process.env.STORAGE_DISK_ROOT };
  const saved = { create: prisma.feedVideoUpload.create };
  let metadata: any;
  prisma.feedVideoUpload.create = (async ({ data }: any) => { metadata = data; return data; }) as never;
  process.env.STORAGE_DRIVER = 'disk';
  process.env.STORAGE_DISK_ROOT = root;
  const app = express(); app.use('/api/v1/media', mediaRouter);
  const server = http.createServer(app);
  try {
    const bytes = await readFile(new URL('./fixtures/video-60s.mp4', import.meta.url));
    const upload = await uploadFeedVideo('seller', bytes);
    assert.equal(metadata.ownerId, 'seller');
    assert.equal(metadata.url, upload.videoUrl);
    assert.equal(metadata.durationSeconds, 60);
    await new Promise<void>(resolve => server.listen(0, '127.0.0.1', resolve));
    const base = `http://127.0.0.1:${(server.address() as { port: number }).port}`;
    assert.equal((await fetch(`${base}/api/v1/media/videos`, { method: 'POST', body: bytes })).status, 401);
    const partial = await fetch(base + upload.videoUrl, { headers: { Range: 'bytes=4-11' } });
    assert.equal(partial.status, 206);
    assert.equal(partial.headers.get('content-type')?.split(';')[0], 'video/mp4');
    assert.equal(partial.headers.get('content-range'), `bytes 4-11/${bytes.length}`);
    assert.deepEqual(Buffer.from(await partial.arrayBuffer()), bytes.subarray(4, 12));
    const invalid = await fetch(base + upload.videoUrl, { headers: { Range: 'bytes=5-2' } });
    assert.equal(invalid.status, 416);
    assert.equal(invalid.headers.get('content-range'), `bytes */${bytes.length}`);
    const whole = await fetch(base + upload.videoUrl);
    assert.equal(whole.status, 200);
    assert.deepEqual(Buffer.from(await whole.arrayBuffer()), bytes);
  } finally {
    server.closeAllConnections();
    if (server.listening) await new Promise<void>(resolve => server.close(() => resolve()));
    prisma.feedVideoUpload.create = saved.create;
    if (storage.driver === undefined) delete process.env.STORAGE_DRIVER; else process.env.STORAGE_DRIVER = storage.driver;
    if (storage.root === undefined) delete process.env.STORAGE_DISK_ROOT; else process.env.STORAGE_DISK_ROOT = storage.root;
    await rm(root, { recursive: true, force: true });
  }
});
