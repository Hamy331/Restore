import assert from 'node:assert/strict';
import test, { mock } from 'node:test';
import { v2 as cloudinary } from 'cloudinary';
import { prisma } from '../../../../src/lib/prisma.js';
import {
  confirmVideoUpload, createVideoUploadTicket, removeUnconfirmedVideos,
} from '../../../../src/features/media/services/feed-video.service.js';
import { directVideoUpload } from '../../../../src/services/storage.service.js';

const ENV_KEYS = ['STORAGE_DRIVER', 'STORAGE_DISK_ROOT', 'CLOUDINARY_URL', 'CLOUDINARY_ROOT_FOLDER'];
const CLOUD = { STORAGE_DRIVER: 'cloudinary', CLOUDINARY_URL: 'cloudinary://123:secret@demo' };
const PREFIX = '/api/v1/media/feed-videos/';
const NAME = 'seller_12345678-1234-1234-1234-123456789012.mp4';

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

/** Giả lập bảng FeedVideoUpload trong bộ nhớ */
function fakeUploads(rows: Record<string, { url: string; ownerId: string; bytes: number; durationSeconds: number }> = {}) {
  const table = prisma.feedVideoUpload as unknown as Record<string, unknown>;
  const saved = { findFirst: table.findFirst, upsert: table.upsert, findMany: table.findMany };
  table.findFirst = async ({ where }: { where: { url: { in: string[] } } }) => where.url.in.map((url) => rows[url]).find(Boolean) ?? null;
  table.upsert = async ({ where, create }: { where: { url: string }; create: typeof rows[string] }) => (rows[where.url] ??= create);
  table.findMany = async ({ where }: { where: { url: { in: string[] } } }) => where.url.in.filter((url) => rows[url]).map((url) => ({ url }));
  return { rows, restore: () => Object.assign(table, saved) };
}

/** Giả lập CDN: thông tin video đã tải lên và các lần xoá */
function fakeCdn(info: Record<string, unknown> | 'missing') {
  const removed: string[] = [];
  const resource = mock.method(cloudinary.api, 'resource', (async () => {
    if (info === 'missing') throw { error: { http_code: 404, message: 'Resource not found' } };
    return info;
  }) as never);
  const destroy = mock.method(cloudinary.uploader, 'destroy', (async (publicId: string) => {
    removed.push(publicId);
    return { result: 'ok' };
  }) as never);
  return { removed, resource, restore: () => { resource.mock.restore(); destroy.mock.restore(); } };
}

test('ticket: signed fields lock name, folder, private type and compression; disk has none', async () => {
  await withEnv(CLOUD, async () => {
    const now = new Date('2026-12-07T05:00:00Z');
    const ticket = createVideoUploadTicket('seller', '.MOV', now);
    assert.match(ticket.videoUrl, /^\/api\/v1\/media\/feed-videos\/seller_[0-9a-f-]{36}\.mov$/);
    assert.equal(ticket.uploadUrl, 'https://api.cloudinary.com/v1_1/demo/video/upload');
    const base = ticket.videoUrl.slice(PREFIX.length).replace(/\.mov$/, '');
    const { signature, api_key: apiKey, ...signed } = ticket.fields;
    assert.deepEqual(signed, {
      public_id: `media/feed-videos/${base}`, asset_folder: 'media/feed-videos', type: 'authenticated', overwrite: 'false',
      timestamp: String(now.getTime() / 1000),
      eager: 'c_limit,q_auto,vc_auto,w_720/mp4|c_limit,so_auto,w_720/jpg', eager_async: 'true',
    });
    assert.equal(apiKey, '123');
    assert.equal(signature, cloudinary.utils.api_sign_request(signed, 'secret'), 'không lộ khoá bí mật, chỉ gửi chữ ký');
    assert.ok(!JSON.stringify(ticket).includes('secret'));
    assert.deepEqual([ticket.maxBytes, ticket.maxSeconds], [100 * 1024 * 1024, 60]);
    for (const bad of ['avi', '', undefined, 'mp4/../x']) assert.throws(() => createVideoUploadTicket('seller', bad), { code: 'INVALID_VIDEO' });
    assert.equal(directVideoUpload('chat', 'v.mp4')!.fields.eager, undefined, 'khu khác không nén');
  });
  await withEnv({}, async () => {
    assert.throws(() => createVideoUploadTicket('seller', 'mp4'), { code: 'DIRECT_UPLOAD_UNAVAILABLE' });
  });
});

test('confirm: a valid upload is recorded once with the CDN duration and size', async () => {
  const uploads = fakeUploads();
  const cdn = fakeCdn({ bytes: 9_825_271, duration: 18.56, format: 'mp4' });
  try {
    await withEnv(CLOUD, async () => {
      const result = await confirmVideoUpload('seller', PREFIX + NAME);
      assert.deepEqual(result, { videoUrl: PREFIX + NAME, durationSeconds: 18.56, bytes: 9_825_271 });
      assert.deepEqual(uploads.rows[PREFIX + NAME], { url: PREFIX + NAME, ownerId: 'seller', bytes: 9_825_271, durationSeconds: 18.56 });
      assert.deepEqual(await confirmVideoUpload('seller', PREFIX + NAME), result);
      assert.equal(cdn.resource.mock.callCount(), 1, 'đã ghi nhận thì không hỏi CDN lại');
      // Không có media_metadata thì CDN không trả thời lượng
      assert.deepEqual(cdn.resource.mock.calls[0].arguments.slice(0, 2), [
        `media/feed-videos/${NAME.replace('.mp4', '')}`, { resource_type: 'video', type: 'authenticated', media_metadata: true },
      ]);
      assert.deepEqual(cdn.removed, []);
    });
  } finally {
    uploads.restore();
    cdn.restore();
  }
});

test('confirm: the link follows the format the CDN measured, not the file extension on the phone', async () => {
  const uploads = fakeUploads();
  const cdn = fakeCdn({ bytes: 5000, duration: 12, format: 'mov' });
  try {
    await withEnv(CLOUD, async () => {
      const result = await confirmVideoUpload('seller', PREFIX + NAME);
      assert.equal(result.videoUrl, PREFIX + NAME.replace('.mp4', '.mov'));
      assert.deepEqual(Object.keys(uploads.rows), [result.videoUrl]);
      // App gửi lại link cũ (đuôi mp4) vẫn nhận được link đã ghi nhận
      assert.equal((await confirmVideoUpload('seller', PREFIX + NAME)).videoUrl, result.videoUrl);
      assert.deepEqual(cdn.removed, []);
    });
  } finally {
    uploads.restore();
    cdn.restore();
  }
});

test('confirm: wrong owner, missing file and broken limits are rejected; bad files are removed', async () => {
  await withEnv(CLOUD, async () => {
    const uploads = fakeUploads();
    try {
      for (const url of [PREFIX + NAME.replace('seller', 'other'), '/api/v1/media/feeds/x.jpg', undefined]) {
        await assert.rejects(confirmVideoUpload('seller', url), { code: 'INVALID_VIDEO' });
      }
      const missing = fakeCdn('missing');
      await assert.rejects(confirmVideoUpload('seller', PREFIX + NAME), { code: 'VIDEO_NOT_UPLOADED' });
      missing.restore();
      for (const [info, code] of [
        [{ bytes: 100 * 1024 * 1024 + 1, duration: 10, format: 'mp4' }, 'VIDEO_TOO_LARGE'],
        [{ bytes: 1000, duration: 60.2, format: 'mp4' }, 'VIDEO_TOO_LONG'],
        [{ bytes: 1000, format: 'mp4' }, 'INVALID_VIDEO'],
        [{ bytes: 1000, duration: 10, format: 'mkv' }, 'INVALID_VIDEO'],
      ] as const) {
        const cdn = fakeCdn(info);
        await assert.rejects(confirmVideoUpload('seller', PREFIX + NAME), { code }, code);
        assert.deepEqual(cdn.removed, [`media/feed-videos/${NAME.replace('.mp4', '')}`], code);
        cdn.restore();
      }
      const exact = fakeCdn({ bytes: 1000, duration: 60.04, format: 'mp4' });
      await confirmVideoUpload('seller', PREFIX + NAME);
      exact.restore();
      assert.equal(Object.keys(uploads.rows).length, 1);
    } finally {
      uploads.restore();
    }
  });
});

test('cleanup: removes recent CDN videos nobody confirmed, keeps confirmed ones', async () => {
  const confirmed = 'seller_11111111-1111-1111-1111-111111111111.mp4';
  const abandoned = 'seller_22222222-2222-2222-2222-222222222222.mov';
  const uploads = fakeUploads({ [PREFIX + confirmed]: { url: PREFIX + confirmed, ownerId: 'seller', bytes: 1, durationSeconds: 1 } });
  const cdn = fakeCdn('missing');
  let expression = '';
  const chain = {
    sort_by: () => chain, max_results: () => chain,
    execute: async () => ({ resources: [confirmed, abandoned].map((name) => ({ public_id: `media/feed-videos/${name.split('.')[0]}`, format: name.split('.')[1] })) }),
  };
  const search = mock.method(cloudinary.search, 'expression', ((value: string) => { expression = value; return chain; }) as never);
  try {
    await withEnv(CLOUD, async () => {
      assert.equal(await removeUnconfirmedVideos(new Date('2026-12-07T12:00:00Z')), 1);
    });
    assert.deepEqual(cdn.removed, [`media/feed-videos/${abandoned.split('.')[0]}`]);
    assert.equal(expression, 'asset_folder="media/feed-videos" AND resource_type:video AND uploaded_at>"2026-12-05T12:00:00.000Z" AND uploaded_at<"2026-12-07T10:00:00.000Z"');
    await withEnv({}, async () => assert.equal(await removeUnconfirmedVideos(), 0));
  } finally {
    search.mock.restore();
    uploads.restore();
    cdn.restore();
  }
});
