import '../bloc/auth/auth_state.dart';

/// Trang chờ lúc khôi phục phiên đã lưu
const splashPath = '/splash';

const publicAuthPaths = {
  '/login',
  '/register',
  '/verify-email',
  '/email-verified',
  '/forgot-password',
  '/forgot-password/otp',
  '/reset-password',
  '/password-reset-success',
};

/// Đã đăng nhập thì không vào lại các trang này
const guestOnlyAuthPaths = {
  '/login',
  '/register',
  '/verify-email',
  '/email-verified',
};

bool isPublicAuthPath(String path) => publicAuthPaths.contains(path);

/// Khách chưa đăng nhập vẫn xem được: trang auth, trang chủ, tìm kiếm, chi tiết tin, trang người bán, chính sách, điều khoản
bool isPublicRoute(String path) {
  if (isPublicAuthPath(path) ||
      path == '/home' ||
      path == '/search' ||
      path == '/policies' ||
      path == '/legal') {
    return true;
  }

  return RegExp(r'^/listings/[^/]+$').hasMatch(path) ||
      RegExp(r'^/seller/[^/]+$').hasMatch(path) ||
      RegExp(r'^/seller/[^/]+/reviews$').hasMatch(path);
}

/// Toàn bộ điều hướng theo trạng thái đăng nhập (router gọi lại mỗi khi AuthBloc đổi state).
///
/// - Đang khôi phục phiên: giữ ở /splash, nhớ trang đang định vào trong `?from=`.
/// - Mở app từ đầu: vào /home sau khi kiểm tra phiên, cả khi chưa đăng nhập.
/// - Chưa đăng nhập mà vào trang cần tài khoản: sang /login?from=..., đăng nhập
///   xong quay lại đúng trang đó.
/// - Vừa tự đăng xuất: trang công khai thì ở lại, trang cần tài khoản thì về /home.
/// - Đã đăng nhập mà ở trang dành cho khách: về `from` hoặc /home.
String? authRouteRedirect(AuthState authState, Uri uri) {
  final path = uri.path;
  final from = _safeFrom(uri.queryParameters['from']);

  if (authState is AuthChecking) {
    if (path == splashPath) return null;
    return _withFrom(splashPath, uri.toString());
  }

  if (authState is AuthAuthenticated) {
    if (path == splashPath || guestOnlyAuthPaths.contains(path)) {
      return from ?? '/home';
    }
    return null;
  }

  // Chưa đăng nhập
  if (path == splashPath) {
    return from != null && isPublicRoute(Uri.parse(from).path) ? from : '/home';
  }
  if (!isPublicRoute(path)) {
    // Tự bấm đăng xuất ở trang cần tài khoản: về trang chủ, không bắt đăng nhập lại
    if (authState is AuthUnauthenticated && authState.loggedOut) return '/home';
    return _withFrom('/login', uri.toString());
  }
  return null;
}

/// Khách đang xem một trang công khai mà bấm vào chỗ cần tài khoản (hoặc
/// trang gọi tới /login): trả về đường dẫn cần mở sau khi đăng nhập, có thể
/// chính là trang đang xem. Trên desktop router dùng nó để mở hộp đăng nhập
/// ngay tại trang thay vì chuyển sang trang /login. null: điều hướng bình thường.
String? loginDialogTarget(AuthState authState, Uri current, Uri next) {
  if (authState is! AuthUnauthenticated) return null;
  if (current.path == next.path) return null;
  if (!isPublicRoute(current.path) || isPublicAuthPath(current.path)) {
    return null;
  }
  if (next.path == '/login') {
    return _safeFrom(next.queryParameters['from']) ?? current.toString();
  }
  return isPublicRoute(next.path) ? null : next.toString();
}

/// Nút quay lại ở trang /login khi không còn trang nào phía dưới để pop:
/// về trang đang xem trước đó nếu xem được khi chưa đăng nhập, trang cần tài
/// khoản hoặc mở thẳng /login (không có from) thì về /home
String loginBackPath(Uri loginUri) {
  final from = _safeFrom(loginUri.queryParameters['from']);
  if (from == null) return '/home';
  return isPublicRoute(Uri.parse(from).path) ? from : '/home';
}

/// Desktop không có trang đăng nhập riêng: khi điều hướng tới /login thì hiện
/// [page] (trang đang xem trước đó nếu xem được khi chưa đăng nhập, còn lại
/// /home) rồi mở hộp đăng nhập; đăng nhập xong mở [target]
({String page, String target}) desktopLoginFallback(Uri loginUri) {
  final from = _safeFrom(loginUri.queryParameters['from']);
  if (from == null) return (page: '/home', target: '/home');
  final page = isPublicRoute(Uri.parse(from).path) ? from : '/home';
  return (page: page, target: from);
}

/// Trang đăng nhập, đăng nhập xong quay lại [from]
String loginPath({String? from}) =>
    from == null ? '/login' : _withFrom('/login', from);

String _withFrom(String path, String from) =>
    Uri(path: path, queryParameters: {'from': from}).toString();

/// Chỉ nhận đường dẫn trong app, bỏ trang auth / splash để không lặp
String? _safeFrom(String? from) {
  if (from == null || !from.startsWith('/') || from.startsWith('//')) {
    return null;
  }
  final path = Uri.parse(from).path;
  if (path == splashPath || guestOnlyAuthPaths.contains(path)) return null;
  return from;
}
