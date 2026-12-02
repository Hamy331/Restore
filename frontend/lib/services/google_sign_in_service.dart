import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lỗi khi đăng nhập Google; [code] đã gom nhóm để hiện câu báo phù hợp.
class GoogleSignInException implements Exception {
  const GoogleSignInException(this.code);

  /// cancelled (người dùng đóng cửa sổ), popup-blocked, network,
  /// unavailable (chưa bật / chưa cấu hình), failed
  final String code;

  @override
  String toString() => 'GoogleSignInException($code)';
}

/// Đăng nhập Google qua Firebase Authentication và trả ID token để backend
/// đổi lấy phiên của app. Phiên Firebase bị đăng xuất ngay sau khi lấy token.
abstract class GoogleSignInService {
  /// Nền tảng này đăng nhập Google được không (web, Android)
  bool get supported;

  /// Mở chọn tài khoản Google. Trên web phải gọi thẳng trong hàm xử lý bấm
  /// nút (không `await` gì trước đó) để trình duyệt không chặn cửa sổ.
  ///
  /// Trả ID token; trả `null` khi trình duyệt di động đang chuyển sang trang
  /// Google (kết quả lấy bằng [redirectResult] khi trang mở lại).
  Future<String?> signIn();

  /// ID token sau khi trang quay về từ Google (web di động); `null` nếu không
  /// có lần đăng nhập nào đang chờ.
  Future<String?> redirectResult();
}

class FirebaseGoogleSignInService implements GoogleSignInService {
  FirebaseGoogleSignInService({FirebaseAuth? auth, bool? useRedirect})
    : _authOverride = auth,
      _useRedirect = useRedirect ?? _isMobileBrowser;

  final FirebaseAuth? _authOverride;
  final bool _useRedirect;
  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  /// Đánh dấu đã chuyển sang Google, để chỉ hỏi kết quả khi thật sự có
  /// (getRedirectResult phải tải iframe của authDomain, khá chậm)
  static const _pendingKey = 'google_sign_in_redirect_at';
  static const _pendingTtl = Duration(minutes: 10);

  /// Trình duyệt trên điện thoại chặn / mở cửa sổ con kém: chuyển trang thay vì popup
  static bool get _isMobileBrowser =>
      kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  GoogleAuthProvider get _provider =>
      GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'});

  @override
  bool get supported =>
      kIsWeb || defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<String?> signIn() {
    if (!supported || (_authOverride == null && Firebase.apps.isEmpty)) {
      return Future.error(const GoogleSignInException('unavailable'));
    }
    // Gọi Firebase ngay trong lượt bấm (đồng bộ), chỉ chờ kết quả sau đó
    if (!kIsWeb) return _tokenOf(_auth.signInWithProvider(_provider));
    if (!_useRedirect) return _tokenOf(_auth.signInWithPopup(_provider));
    return _redirect();
  }

  /// Chuyển trang không cần lượt bấm còn hiệu lực, nên ghi dấu trước rồi mới
  /// chuyển (trang bị rời đi ngay sau đó, ghi sau có thể không kịp)
  Future<String?> _redirect() async {
    await _markPending();
    try {
      await _auth.signInWithRedirect(_provider);
      return null;
    } catch (error) {
      await _clearPending();
      throw _mapError(error);
    }
  }

  @override
  Future<String?> redirectResult() async {
    if (!kIsWeb || !await _takePending()) return null;
    if (!await _waitForFirebase()) {
      throw const GoogleSignInException('unavailable');
    }
    return _tokenOf(_auth.getRedirectResult(), allowEmpty: true);
  }

  Future<String?> _tokenOf(
    Future<UserCredential> pending, {
    bool allowEmpty = false,
  }) async {
    UserCredential credential;
    try {
      credential = await pending;
    } catch (error) {
      throw _mapError(error);
    }
    final user = credential.user;
    if (user == null) {
      if (allowEmpty) return null;
      throw const GoogleSignInException('failed');
    }
    try {
      final token = await user.getIdToken(true);
      if (token == null) throw const GoogleSignInException('failed');
      return token;
    } catch (error) {
      throw _mapError(error);
    } finally {
      // Phiên của app là JWT của backend, không giữ phiên Firebase
      unawaited(_auth.signOut().catchError((_) {}));
    }
  }

  /// Firebase khởi tạo song song lúc mở app (main.dart): chờ tối đa 10 giây
  Future<bool> _waitForFirebase() async {
    if (_authOverride != null) return true;
    for (var i = 0; i < 50 && Firebase.apps.isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    return Firebase.apps.isNotEmpty;
  }

  Future<void> _markPending() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_pendingKey, DateTime.now().millisecondsSinceEpoch);
  }

  Future<void> _clearPending() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pendingKey);
  }

  /// Có lần chuyển trang chưa quá [_pendingTtl] không; đọc xong thì xoá dấu
  Future<bool> _takePending() async {
    final prefs = await SharedPreferences.getInstance();
    final at = prefs.getInt(_pendingKey);
    if (at == null) return false;
    await prefs.remove(_pendingKey);
    final age = DateTime.now().difference(
      DateTime.fromMillisecondsSinceEpoch(at),
    );
    return !age.isNegative && age < _pendingTtl;
  }

  GoogleSignInException _mapError(Object error) {
    if (error is GoogleSignInException) return error;
    if (error is! FirebaseAuthException) {
      return const GoogleSignInException('failed');
    }
    return GoogleSignInException(switch (error.code) {
      'popup-closed-by-user' ||
      'cancelled-popup-request' ||
      'user-cancelled' ||
      'web-context-canceled' ||
      'web-context-cancelled' ||
      'canceled' => 'cancelled',
      'popup-blocked' => 'popup-blocked',
      'network-request-failed' || 'timeout' => 'network',
      'operation-not-allowed' ||
      'unauthorized-domain' ||
      'invalid-api-key' ||
      'app-not-authorized' ||
      'web-storage-unsupported' => 'unavailable',
      _ => 'failed',
    });
  }
}
