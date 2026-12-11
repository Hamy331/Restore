/// Các bước nạp xu trên cùng một trang
enum TopupStep {
  /// Chọn gói
  choose,

  /// Xem lại, chọn cách trả, đồng ý điều khoản
  confirm,

  /// Đã mở trang VNPAY, đang chờ VNPAY xác nhận
  pay,

  /// Thành công / đang chờ / thất bại
  result,
}
