/// Các bước nạp xu trên cùng một trang
enum TopupStep {
  /// Chọn gói
  choose,

  /// Xem lại, chọn cách trả, đồng ý điều khoản
  confirm,

  /// Đang chờ chuyển khoản VietQR
  pay,

  /// Thành công / đang chờ / thất bại
  result,
}
