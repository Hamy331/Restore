import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'token_storage.dart';

/// Web: tab khác đăng nhập / đăng xuất / đổi tài khoản thì tải lại tab này cho khớp phiên.
/// Trả hàm hủy theo dõi.
void Function() watchSessionChanges(
  TokenStorage storage,
  String? Function() currentUserId,
) {
  var listening = true;

  Future<void> syncUser() async {
    final user = await storage.readUser();
    if (listening && user?['id'] != currentUserId()) {
      web.window.location.reload();
    }
  }

  // Sự kiện storage chỉ chạy ở các tab khác khi phiên dùng chung thay đổi
  final listener = ((web.StorageEvent event) {
    if (event.key == TokenStorage.webUserStorageKey || event.key == null) {
      syncUser();
    }
  }).toJS;
  web.window.addEventListener('storage', listener);
  return () {
    listening = false;
    web.window.removeEventListener('storage', listener);
  };
}
