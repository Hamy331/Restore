import assert from 'node:assert/strict';
import { test } from 'node:test';
import { EventEmitter } from 'node:events';
import { apiLogger } from '../../../../src/middlewares/logger.middleware.js';
import { redact } from '../../../../src/common/security/redaction.js';
import { errorHandler } from '../../../../src/middlewares/error.middleware.js';

test('request logs omit query secrets and redact private details in errors', t => {
  const logs: string[] = [];
  t.mock.method(console, 'log', (message: string) => logs.push(message));
  const response = Object.assign(new EventEmitter(), { statusCode: 400, json: (body: unknown) => body });
  apiLogger({ method: 'POST', originalUrl: '/api/v1/ai?api_key=private-key' } as never, response as never, () => {});
  response.json({ error: 'Bad token: private-token and me@example.com' });
  response.emit('finish');
  assert.ok(logs[0].includes('/api/v1/ai'));
  for (const secret of ['private-key', 'private-token', 'me@example.com', '?api_key']) assert.ok(!logs[0].includes(secret));
});

test('secrets are masked however the sentence is written; ordinary sentences stay the same', () => {
  for (const text of ['mã OTP là 123456', 'OTP 123456', 'mã OTP mình nhận được là 123 456', 'mật khẩu là abc12345', 'Mật khẩu của tôi là abc12345', 'mat khau cua toi la abc12345',
    'mật khẩu là abc12345'.normalize('NFD'), 'số tài khoản là 0011223344', 'stk Vietcombank 0011 2233 44', 'cccd là 012345678901', 'token là abc12345', 'mật khẩu: abc12345', '{"otp":"123456"}']) {
    const safe = redact(text);
    assert.match(safe, /\[REDACTED\]/, text); assert.doesNotMatch(safe, /abc12345|\d{2}/, text); assert.equal(redact(safe), safe, text);
  }
  for (const text of ['Mật khẩu là gì?', 'mã OTP là gì', 'RoundStore không bao giờ hỏi mã OTP, mật khẩu hay gửi link thanh toán qua chat.', 'Giữ bí mật mật khẩu.', 'Có 15 phút để thanh toán',
    'Quên mật khẩu thì làm sao?', 'Số tài khoản ngân hàng của người khác', 'Laptop là hàng cũ, giá 5.000.000 đ']) assert.equal(redact(text), text);
});

test('unhandled errors never dump request bodies, exception messages or causes', t => {
  const logs: unknown[] = [];
  t.mock.method(console, 'error', (...args: unknown[]) => logs.push(args));
  const error = new Error('password=very-secret', { cause: { body: 'Bearer private-secret' } });
  const res = { status: (_code: number) => res, json: (_body: unknown) => res };
  errorHandler(error, {} as never, res as never, () => {});
  const serialized = JSON.stringify(logs);
  assert.ok(!serialized.includes('very-secret')); assert.ok(!serialized.includes('private-secret'));
});
