import 'package:flutter/material.dart';

/// Trang chỉ chừa chỗ cho bàn phím khi ô nhập đang gõ nằm trong chính nó.
///
/// Bàn phím mở cho trang khác đè lên (VD bấm ô tìm kiếm ở trang chủ thì trang
/// Tìm kiếm trượt vào và tự đặt con trỏ) thì Scaffold của trang phía dưới vẫn
/// co lại theo bàn phím từng khung hình trong lúc chuyển trang, nội dung và
/// bong bóng AI nhảy lên rồi giãn lại khi quay về. Ở đây khoảng bàn phím
/// (viewInsets dưới) bị bỏ đi khi không có ô nào bên trong đang được chọn.
class AppFocusedKeyboardInsets extends StatefulWidget {
  const AppFocusedKeyboardInsets({super.key, required this.child});

  final Widget child;

  @override
  State<AppFocusedKeyboardInsets> createState() =>
      _AppFocusedKeyboardInsetsState();
}

class _AppFocusedKeyboardInsetsState extends State<AppFocusedKeyboardInsets> {
  bool _hasFocus = false;

  void _onFocusChange(bool hasFocus) {
    if (hasFocus != _hasFocus) setState(() => _hasFocus = hasFocus);
  }

  @override
  Widget build(BuildContext context) {
    // Luôn bọc MediaQuery (kể cả khi giữ nguyên) để cây widget không đổi,
    // trạng thái của trang không bị dựng lại
    return MediaQuery.removeViewInsets(
      context: context,
      removeBottom: !_hasFocus,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: _onFocusChange,
        child: widget.child,
      ),
    );
  }
}
