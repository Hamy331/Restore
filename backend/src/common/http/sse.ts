import type { Response } from 'express';
import { AppError } from '../errors/app-error.js';

/** Bộ đệm gửi chưa đi quá ngần này byte (app đọc không kịp hoặc treo) thì cắt kết nối */
const MAX_BUFFERED_BYTES = 128_000;

/** Gửi một sự kiện SSE; app hủy hoặc kết nối đã đóng thì bỏ qua */
export type SseSend = (event: unknown) => void;

/**
 * Trả kết quả bằng Server-Sent Events (SSE): giữ kết nối HTTP mở và gửi từng sự kiện dạng `data: <json>\n\n`.
 *
 * - [run] làm việc chính. Nó nhận `send` để báo tiến trình (VD trạng thái "đang tìm tin") và `signal` bị hủy
 *   khi app ngắt kết nối hoặc bộ đệm đầy; giá trị [run] trả về là sự kiện cuối cùng (VD { type: 'done', reply }).
 * - Header SSE chỉ gửi cùng sự kiện đầu tiên. Lỗi xảy ra trước đó (401, 404, 429, 503...) được ném tiếp
 *   để error middleware trả JSON bình thường; lỗi sau đó thành sự kiện { type: 'error', code, message }.
 * - [fallback]: lỗi không lường trước được đổi thành lỗi này để không lộ chi tiết nội bộ cho app.
 */
export async function streamSse(res: Response, run: (send: SseSend, signal: AbortSignal) => Promise<unknown>, fallback: AppError) {
  const abort = new AbortController();
  // App đóng kết nối giữa chừng: hủy công việc đang chạy (gọi Gemini, tìm tin...)
  const close = () => { if (!res.writableEnded) abort.abort(); };
  res.on('close', close);

  const send: SseSend = (event) => {
    if (res.destroyed || abort.signal.aborted) return;
    if (!res.headersSent) {
      // X-Accel-Buffering: no để Nginx không gom dữ liệu lại, app nhận từng sự kiện ngay
      res.set({ 'Content-Type': 'text/event-stream; charset=utf-8', 'Cache-Control': 'no-cache, no-transform', 'X-Accel-Buffering': 'no' });
      res.flushHeaders();
    }
    res.write(`data: ${JSON.stringify(event)}\n\n`); // ghi dữ liệu vào luồng HTTP, app nhận từng sự kiện ngay
    if (res.writableLength > MAX_BUFFERED_BYTES) { abort.abort(); res.destroy(); }
  };

  try {
    send(await run(send, abort.signal));
  } catch (error) {
    if (!res.headersSent && !res.destroyed) throw error;
    const safe = error instanceof AppError ? error : fallback;
    send({ type: 'error', code: safe.code, message: safe.message });
  } finally {
    res.off('close', close);
    if (res.headersSent && !res.destroyed) res.end();
  }
}
