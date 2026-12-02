import { queryPendingZaloPay } from '../modules/credits/index.js';

/**
 * Mỗi phút (chạy một lần ngay khi khởi động): hỏi ZaloPay các đơn nạp ZaloPay còn chờ trả mà
 * chưa có callback, như tài liệu ZaloPay khuyến nghị. Không cấu hình ZaloPay thì không làm gì.
 */
export function startZaloPayQueryJob(intervalMs = 60_000) {
  let running = false;
  const run = async () => {
    // Lần trước chưa xong (ZaloPay chậm) thì bỏ lượt này, không chạy chồng
    if (running) return;
    running = true;
    try {
      await queryPendingZaloPay();
    } catch (error) {
      console.error('[jobs] queryPendingZaloPay failed', (error as { code?: string }).code ?? error);
    } finally {
      running = false;
    }
  };
  void run();
  const timer = setInterval(run, intervalMs);
  timer.unref();
  return timer;
}
