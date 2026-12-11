/// Lối tắt dưới hàng danh mục. Là chức năng của app nên khai báo cố định,
/// không lấy từ API.
enum HomeQuickAction {
  /// Tin quanh vị trí hiện tại (trang riêng)
  nearby,

  /// Thẻ đặt trước: báo khi có tin khớp món người dùng đang tìm
  wantedAlert,

  /// Mục Đối Tác RoundStore
  partners,

  /// Đối tác và người dùng mình đang theo dõi
  following,
}
