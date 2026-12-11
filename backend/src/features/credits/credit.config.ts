const filled = (value: string | undefined) => !!value?.trim();

/**
 * Lỗi cấu hình thanh toán khi chạy production (NODE_ENV=production). Có lỗi thì server không khởi động,
 * để tránh bật giả lập hoặc chạy VNPAY thiếu thông tin (đơn không bao giờ được xác nhận).
 * Trả về danh sách lỗi (rỗng = ổn).
 */
export function paymentEnvironmentProblems(env: NodeJS.ProcessEnv = process.env): string[] {
  const problems: string[] = [];
  if (env.PAYMENT_MODE?.trim() !== 'live') problems.push('PAYMENT_MODE phải là "live" khi NODE_ENV=production');
  const missing = ['VNPAY_TMN_CODE', 'VNPAY_HASH_SECRET', 'VNPAY_RETURN_URL'].filter((name) => !filled(env[name]));
  if (missing.length) problems.push(`Thiếu cấu hình VNPAY: ${missing.join(', ')}`);
  const returnUrl = env.VNPAY_RETURN_URL?.trim();
  if (returnUrl && !returnUrl.startsWith('https://')) problems.push('VNPAY_RETURN_URL phải là địa chỉ https:// của backend');
  return problems;
}
