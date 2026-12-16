import { notifyEndedPromotions, remindStorePlans, renewStorePlans } from '../features/commerce/index.js';
import { expireStaleTopups } from '../features/credits/index.js';

/**
 * Mỗi 5 phút (chạy một lần ngay khi khởi động), cho nhóm thông báo Ví Xu, đẩy tin, gói:
 * đóng đơn nạp quá 15 phút chưa trả (2.2),
 * báo hết thời gian đẩy tin / Spotlight (2.6), tự gia hạn gói cửa hàng vừa hết hạn, nhắc gói sắp hết / đã hết hạn (2.9).
 * Mỗi việc chạy riêng: một việc lỗi không chặn việc khác.
 */
export function startWalletReminderJob(intervalMs = 5 * 60_000) {
  const tasks = [expireStaleTopups, notifyEndedPromotions, renewStorePlans, remindStorePlans];
  const run = async () => {
    for (const task of tasks) {
      try {
        await task();
      } catch (error) {
        console.error(`[jobs] ${task.name} failed`, (error as { code?: string }).code ?? error);
      }
    }
  };
  void run();
  const timer = setInterval(run, intervalMs);
  timer.unref();
  return timer;
}
