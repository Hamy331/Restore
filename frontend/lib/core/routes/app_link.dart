import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Mở [location] (link của thông báo, nút trong app) bằng [router].
///
/// Trang thuộc các tab chính (`StatefulShellRoute`: Trang chủ, Bảng tin,
/// Tin nhắn, Tài khoản) thì `go` để chuyển sang tab đó: `push` sẽ dựng thêm
/// một khung tab thứ hai trùng GlobalKey navigator của nhánh và văng lỗi
/// (màn đỏ). Trang khác thì `push` để Back quay lại trang đang đứng.
///
/// Trả về true khi đã `push` và người dùng quay lại trang đang đứng; false khi
/// đã `go` sang tab khác (trang đang đứng có thể đã bị đóng).
Future<bool> openAppLink(GoRouter router, String location) async {
  final matches = router.configuration.findMatch(Uri.parse(location));
  if (_inTabShell(matches.matches)) {
    router.go(location);
    return false;
  }
  await router.push<void>(location);
  return true;
}

/// [openAppLink] với router lấy từ [context]
Future<bool> openAppLinkOf(BuildContext context, String location) =>
    openAppLink(GoRouter.of(context), location);

bool _inTabShell(List<RouteMatchBase> matches) => matches.any(
  (match) =>
      match is ShellRouteMatch &&
      (match.route is StatefulShellRoute || _inTabShell(match.matches)),
);
