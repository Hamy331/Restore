import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/features/auth/utils/auth_route_guard.dart';
import 'package:restore/features/credits/views/credit_topup/credit_topup_view.dart';

/// Trang nạp xu cần mở cho deep link VNPAY đưa về:
/// `roundstore://topup/result?orderId=<id>&result=success|failed|unknown&code=`.
/// Không phải link của VNPAY hoặc thiếu mã đơn thì null.
String? paymentReturnLocation(Uri uri) {
  if (uri.scheme != 'roundstore' || uri.host != 'topup') return null;
  final orderId = uri.queryParameters['orderId'];
  if (orderId == null || orderId.isEmpty) return null;
  return CreditTopupView.location(orderId: orderId);
}

/// Nghe deep link trả về từ trang thanh toán VNPAY (chỉ Android / iOS).
///
/// Trang nạp đang mở (đang chờ VNPAY) thì để trang đó tự hỏi lại trạng thái khi
/// app quay lại foreground; còn không (app bị tắt trong lúc trả) thì mở trang
/// kết quả của đơn, sau khi app đã qua màn khởi động.
class PaymentReturnLinks {
  PaymentReturnLinks(this._router);

  final GoRouter _router;
  StreamSubscription<Uri>? _links;
  String? _waiting;

  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// `client` gửi khi tạo đơn VNPAY: `app` thì VNPAY đưa về trang mở lại app
  /// qua deep link; `web` (web, desktop: không nhận được deep link) thì về
  /// thẳng trang nạp xu của bản web.
  static String get client => supported ? 'app' : 'web';

  void start() {
    if (!supported) return;
    // uriLinkStream phát cả link đã mở app lúc khởi động
    _links = AppLinks().uriLinkStream.listen(_open, onError: (_) {});
  }

  String get _currentPath =>
      _router.routerDelegate.currentConfiguration.uri.path;

  void _open(Uri uri) {
    final location = paymentReturnLocation(uri);
    if (location == null || _currentPath == CreditTopupView.path) return;
    if (_currentPath == splashPath || _currentPath.isEmpty) {
      // Đang khởi động: chờ vào trang đầu tiên rồi mới mở
      _waiting = location;
      _router.routerDelegate.addListener(_openWaiting);
      return;
    }
    _router.push(location);
  }

  void _openWaiting() {
    final location = _waiting;
    if (location == null || _currentPath == splashPath) return;
    _router.routerDelegate.removeListener(_openWaiting);
    _waiting = null;
    if (_currentPath != CreditTopupView.path) _router.push(location);
  }

  void dispose() {
    _links?.cancel();
    if (_waiting != null) _router.routerDelegate.removeListener(_openWaiting);
  }
}
