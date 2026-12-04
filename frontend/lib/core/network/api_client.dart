import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:restore/core/constants/app_constants.dart';
import '../../services/token_storage.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  late final Dio dio;
  final TokenStorage tokenStorage = TokenStorage();

  /// Client riêng cho /auth/refresh (không qua interceptor của [dio])
  @visibleForTesting
  final Dio refreshDio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));
  Future<_RefreshResult>? _refreshFuture;
  final _sessionExpired = StreamController<void>.broadcast();

  /// Phát khi refresh token hết hạn hoặc bị thu hồi (đã xóa token trên máy).
  /// AuthBloc nghe để chuyển về trạng thái chưa đăng nhập.
  Stream<void> get sessionExpired => _sessionExpired.stream;

  final _phoneVerificationRequired = StreamController<void>.broadcast();

  /// Phát khi máy chủ từ chối thao tác vì tài khoản chưa xác minh số điện
  /// thoại (403 `PHONE_NOT_VERIFIED`: đăng tin, nhắn tin, trả giá). App nghe để
  /// mời người dùng xác minh; lỗi vẫn trả về nơi gọi như bình thường.
  Stream<void> get phoneVerificationRequired =>
      _phoneVerificationRequired.stream;

  factory ApiClient() => _instance;

  ApiClient._internal() {
    final options = BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(milliseconds: ApiConstants.connectTimeout),
      receiveTimeout: const Duration(milliseconds: ApiConstants.receiveTimeout),
      headers: const {'Accept': 'application/json'},
    );
    dio = Dio(options);

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await tokenStorage.readAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (isPhoneNotVerified(error)) _phoneVerificationRequired.add(null);
          final request = error.requestOptions;
          final canRefresh =
              error.response?.statusCode == 401 &&
              request.extra['authRetried'] != true &&
              (!request.path.startsWith('/auth/') ||
                  request.path == '/auth/me') &&
              request.headers['Authorization'] != null;
          if (!canRefresh) return handler.next(error);

          if (!await refreshSession()) return handler.next(error);

          request.extra['authRetried'] = true;
          request.headers['Authorization'] =
              'Bearer ${await tokenStorage.readAccessToken()}';
          try {
            handler.resolve(await dio.fetch<dynamic>(request));
          } on DioException catch (retryError) {
            handler.next(retryError);
          }
        },
      ),
    );
  }

  /// Lỗi 403 `PHONE_NOT_VERIFIED`: tài khoản chưa xác minh số điện thoại
  static bool isPhoneNotVerified(Object error) {
    if (error is! DioException || error.response?.statusCode != 403) {
      return false;
    }
    final body = error.response?.data;
    return body is Map && body['code'] == 'PHONE_NOT_VERIFIED';
  }

  /// Đổi refresh token lấy cặp token mới.
  ///
  /// - Máy chủ từ chối (hết hạn, bị thu hồi): xóa phiên, báo [sessionExpired]
  ///   một lần (các request song song dùng chung lượt refresh này).
  /// - Mất mạng / máy chủ lỗi / gọi quá nhiều (429): giữ phiên để thử lại
  ///   sau, [_RefreshResult.offline].
  /// - Tab khác (web dùng chung bộ nhớ) vừa đổi token trước: máy chủ từ chối
  ///   token cũ nhưng phiên vẫn còn, dùng token mới thay vì đăng xuất.
  Future<_RefreshResult> _refreshTokens() async {
    final refreshToken = await tokenStorage.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await tokenStorage.clear();
      return _RefreshResult.rejected;
    }

    try {
      // Refresh token xoay vòng: mỗi lần làm mới, phiên được gia hạn thêm 60 ngày
      final response = await refreshDio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final data = response.data?['data'] as Map<String, dynamic>?;
      final access = data?['accessToken'] as String?;
      final refresh = data?['refreshToken'] as String?;
      if (access == null || refresh == null) throw const FormatException();
      await tokenStorage.writeTokens(
        accessToken: access,
        refreshToken: refresh,
      );
      return _RefreshResult.refreshed;
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == null || status < 400 || status == 429 || status >= 500) {
        return _RefreshResult.offline;
      }
      final current = await tokenStorage.readRefreshToken();
      if (current != null && current.isNotEmpty && current != refreshToken) {
        return _RefreshResult.refreshed;
      }
      return _expire();
    } on FormatException {
      return _expire();
    }
  }

  Future<_RefreshResult> _expire() async {
    await tokenStorage.clear();
    _sessionExpired.add(null);
    return _RefreshResult.rejected;
  }

  /// Làm mới phiên ngay (dùng khi mở app mà chỉ còn refresh token)
  Future<bool> refreshSession() async {
    final pending = _refreshFuture ??= _refreshTokens();
    try {
      return await pending == _RefreshResult.refreshed;
    } finally {
      if (identical(pending, _refreshFuture)) _refreshFuture = null;
    }
  }
}

enum _RefreshResult { refreshed, rejected, offline }
