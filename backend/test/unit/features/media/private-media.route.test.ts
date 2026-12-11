import http from 'node:http';
import test from 'node:test';
import assert from 'node:assert/strict';
import express from 'express';
import { mediaRouter } from '../../../../src/features/media/routes/media.route.js';
import { isMediaUrl, mediaPurpose, PRIVATE_AREAS } from '../../../../src/features/media/services/media.service.js';

const name = 'u1_00000001-0000-4000-8000-000000000000.jpg';

test('support images are a private upload area', () => {
  assert.equal(mediaPurpose('support'), 'support');
  assert.ok(PRIVATE_AREAS.includes('support'));
  assert.ok(isMediaUrl(`/api/v1/media/support/${name}`, 'support'));
  assert.equal(isMediaUrl(`/api/v1/media/feeds/${name}`, 'support'), false);
});

test('private areas need a signed-in viewer and are never served publicly', async () => {
  const app = express();
  app.use(mediaRouter);
  const server = http.createServer(app);
  await new Promise<void>((resolve) => server.listen(0, '127.0.0.1', resolve));
  const baseUrl = `http://127.0.0.1:${(server.address() as { port: number }).port}`;
  try {
    for (const area of ['support', 'verifications']) {
      assert.equal((await fetch(`${baseUrl}/${area}/${name}`)).status, 401, area);
    }
  } finally {
    server.closeAllConnections();
    await new Promise<void>((resolve) => server.close(() => resolve()));
  }
});
