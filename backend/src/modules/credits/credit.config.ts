const filled = (value: string | undefined) => !!value?.trim();

/**
 * Lỗi cấu hình thanh toán khi chạy production (NODE_ENV=production). Có lỗi thì server không khởi động,
 * để tránh bật giả lập hoặc dùng cấu hình SePay thiếu thông tin.
 * Trả về danh sách lỗi (rỗng = ổn).
 */
export function paymentEnvironmentProblems(env: NodeJS.ProcessEnv = process.env): string[] {
  const problems: string[] = [];
  if (env.PAYMENT_MODE?.trim() !== 'live') problems.push('PAYMENT_MODE phải là "live" khi NODE_ENV=production');
  // VietQR: có tài khoản nhận thì phải có cách xác thực webhook SePay, không thì đơn không bao giờ được xác nhận
  const vietQr = ['VIETQR_BANK_BIN', 'VIETQR_ACCOUNT_NO', 'VIETQR_ACCOUNT_NAME'].filter((name) => filled(env[name]));
  if (vietQr.length > 0 && vietQr.length < 3) problems.push('VIETQR_BANK_BIN, VIETQR_ACCOUNT_NO, VIETQR_ACCOUNT_NAME phải điền đủ cả ba');
  if (vietQr.length === 3 && !filled(env.SEPAY_WEBHOOK_SECRET) && !filled(env.SEPAY_WEBHOOK_API_KEY)) {
    problems.push('Có VietQR nhưng thiếu SEPAY_WEBHOOK_SECRET (khuyến nghị) hoặc SEPAY_WEBHOOK_API_KEY');
  }
  // Job đối soát cần API key để tìm giao dịch mà webhook bị lỡ (server sập, deploy lỗi...)
  if (vietQr.length === 3 && !filled(env.SEPAY_API_TOKEN)) {
    problems.push('Có VietQR nhưng thiếu SEPAY_API_TOKEN (API key Live, cho job đối soát giao dịch)');
  }
  const secret = env.SEPAY_WEBHOOK_SECRET?.trim();
  if (secret && secret.length < 32) problems.push('SEPAY_WEBHOOK_SECRET quá ngắn (tối thiểu 32 ký tự)');
  return problems;
}
