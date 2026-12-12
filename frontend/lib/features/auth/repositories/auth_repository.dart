import 'package:dio/dio.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/data/models/user_model.dart';
import 'package:restore/services/token_storage.dart';


class AuthException implements Exception {
  const AuthException(this.message, {this.code, this.field});
  final String message;
  final String? code;
  final String? field;

  @override
  String toString() => message;
}

/// Đăng ký, đăng nhập và giữ phiên.
///
/// Phiên luôn được ghi nhớ: access + refresh token lưu trong [TokenStorage]
/// (Keychain / Keystore / localStorage có mã hóa). Refresh token sống 60 ngày
/// và xoay vòng mỗi lần làm mới, nên người dùng còn mở app thì phiên tự gia hạn.
abstract class AuthRepository {
  /// App dùng API thật. Test có thể truyền repository mẫu trực tiếp.
  factory AuthRepository() => ApiAuthRepository();

  /// Đăng nhập và lưu phiên
  Future<UserModel> login(String email, String password);

  /// Đổi ID token Firebase (đăng nhập Google) lấy phiên của app và lưu phiên.
  /// Chưa có tài khoản thì backend tạo mới.
  Future<UserModel> loginWithGoogle(String idToken);

  Future<void> register({
    required String email,
    required String password,
    required String username,
    required String fullName,
  });

  /// Xác minh email bằng OTP; thành công thì đăng nhập luôn và lưu phiên
  Future<UserModel> verifyRegistrationOtp(String email, String otp);

  Future<void> resendRegistrationOtp(String email);

  Future<void> forgotPassword(String email);

  /// Trả về resetToken dùng cho [resetPassword]
  Future<String> verifyForgotPasswordOtp(String email, String otp);

  /// Đặt mật khẩu mới; mọi phiên cũ bị thu hồi nên xóa phiên trên máy
  Future<void> resetPassword(String resetToken, String newPassword);

  /// Đổi mật khẩu khi đang đăng nhập. [currentPassword] null khi tài khoản chỉ
  /// đăng nhập Google đặt mật khẩu đầu tiên. Máy chủ thu hồi mọi phiên (thiết
  /// bị khác bị đăng xuất) và trả phiên mới cho máy này, được lưu luôn.
  /// Lỗi: WRONG_PASSWORD, SAME_PASSWORD, PASSWORD_REQUIRED, WEAK_PASSWORD
  /// ([AuthException.code]).
  Future<void> changePassword({
    String? currentPassword,
    required String newPassword,
  });

  /// Người dùng lưu sẵn trên máy từ lần đăng nhập trước, đọc ngay lúc mở app
  /// (không gọi mạng). `null` nếu chưa đăng nhập.
  Future<UserModel?> cachedUser();
  Future<void> cacheProfile(UserModel user);

  /// Hỏi máy chủ phiên đã lưu còn dùng được không và lấy thông tin người dùng mới nhất.
  /// Mất mạng thì trả về [cachedUser] (vẫn coi là đăng nhập); `null` nếu chưa
  /// đăng nhập hoặc máy chủ từ chối phiên.
  Future<UserModel?> restoreSession();

  /// Đăng xuất; phiên trên máy luôn bị xóa kể cả khi mất mạng
  Future<void> logout();
}

/// Gọi API /auth của backend
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();
  final ApiClient _apiClient;

  TokenStorage get _tokens => _apiClient.tokenStorage;

  @override
  Future<void> cacheProfile(UserModel user) => _tokens.writeUser(user.toJson());

  @override
  Future<UserModel> login(String email, String password) =>
      _guard('Không thể đăng nhập.', () async {
        final data = await _post('/auth/login', {
          'email': email.trim(),
          'password': password,
        });
        await _storeTokens(data);
        return _user(data['user']);
      });

  @override
  Future<UserModel> loginWithGoogle(String idToken) =>
      _guard('Không thể đăng nhập bằng Google.', () async {
        final data = await _post('/auth/google', {'idToken': idToken});
        await _storeTokens(data);
        return _user(data['user']);
      });

  @override
  Future<void> register({
    required String email,
    required String password,
    required String username,
    required String fullName,
  }) => _guard('Không thể đăng ký.', () async {
    await _post('/auth/register', {
      'email': email.trim(),
      'password': password,
      'username': username.trim(),
      'fullName': fullName.trim(),
    });
  });

  @override
  Future<UserModel> verifyRegistrationOtp(String email, String otp) =>
      _guard('Không thể xác minh OTP.', () async {
        final data = await _post('/auth/verify-registration-otp', {
          'email': email.trim(),
          'otp': otp.trim(),
        });
        await _storeTokens(data);
        return _user(data['user']);
      });

  @override
  Future<void> resendRegistrationOtp(String email) =>
      _guard('Không thể gửi lại OTP.', () async {
        await _post('/auth/resend-registration-otp', {'email': email.trim()});
      });

  @override
  Future<void> forgotPassword(String email) =>
      _guard('Không thể gửi OTP.', () async {
        await _post('/auth/forgot-password', {'email': email.trim()});
      });

  @override
  Future<String> verifyForgotPasswordOtp(String email, String otp) =>
      _guard('Không thể xác minh OTP.', () async {
        final data = await _post('/auth/verify-otp', {
          'email': email.trim(),
          'otp': otp.trim(),
        });
        final resetToken = data['resetToken'];
        if (resetToken is! String || resetToken.isEmpty) {
          throw const FormatException();
        }
        return resetToken;
      });

  @override
  Future<void> resetPassword(String resetToken, String newPassword) =>
      _guard('Không thể đặt lại mật khẩu.', () async {
        await _post('/auth/reset-password', {
          'resetToken': resetToken,
          'newPassword': newPassword,
        });
        await _tokens.clear();
      });

  @override
  Future<void> changePassword({
    String? currentPassword,
    required String newPassword,
  }) => _guard('Không thể đổi mật khẩu.', () async {
    final data = await _post('/auth/change-password', {
      'currentPassword': ?currentPassword,
      'newPassword': newPassword,
    });
    final access = data['accessToken'];
    final refresh = data['refreshToken'];
    if (access is! String || refresh is! String) throw const FormatException();
    await _tokens.writeTokens(accessToken: access, refreshToken: refresh);
  });

  @override
  Future<UserModel?> cachedUser() => _readCachedUser(_tokens);

  @override
  Future<UserModel?> restoreSession() async {
    final access = await _tokens.readAccessToken();
    final refresh = await _tokens.readRefreshToken();
    if (_isEmpty(access) && _isEmpty(refresh)) return null;
    // Chỉ còn refresh token (VD access token bị xóa): làm mới trước khi gọi /auth/me
    if (_isEmpty(access) && !await _apiClient.refreshSession()) {
      // Mất mạng thì phiên vẫn còn (bị từ chối thì token đã bị xóa)
      return _isEmpty(await _tokens.readRefreshToken()) ? null : cachedUser();
    }
    try {
      // 401 vì access token hết hạn: interceptor tự refresh rồi gọi lại
      final response = await _apiClient.dio.get<Map<String, dynamic>>(
        '/auth/me',
      );
      final user = _user(_data(response));
      await _tokens.writeUser(user.toJson());
      return user;
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      // 401 mà refresh token vẫn còn: lượt làm mới bị lỗi mạng / gọi quá
      // nhiều, chưa phải phiên hết hạn (bị từ chối thì token đã bị xóa)
      if (status == 401 && !_isEmpty(await _tokens.readRefreshToken())) {
        return cachedUser();
      }
      if (status == 401 || status == 403) {
        await _tokens.clear();
        return null;
      }
      // Mất mạng / máy chủ lỗi: giữ phiên, dùng người dùng đã lưu
      return cachedUser();
    } on FormatException {
      await _tokens.clear();
      return null;
    }
  }

  @override
  Future<void> logout() async {
    final refreshToken = await _tokens.readRefreshToken();
    try {
      if (!_isEmpty(refreshToken)) {
        await _apiClient.dio.post<Map<String, dynamic>>(
          '/auth/logout',
          data: {'refreshToken': refreshToken},
        );
      }
    } on DioException {
      // Đăng xuất trên máy luôn phải xong, kể cả khi không gọi được API
    } finally {
      await _tokens.clear();
    }
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      path,
      data: body,
    );
    final data = response.data?['data'];
    return data is Map ? Map<String, dynamic>.from(data) : const {};
  }

  Map<String, dynamic> _data(Response<Map<String, dynamic>> response) {
    final data = response.data?['data'];
    if (data is! Map) throw const FormatException('Missing response data');
    return Map<String, dynamic>.from(data);
  }

  UserModel _user(Object? json) {
    if (json is! Map) throw const FormatException('Missing user');
    return UserModel.fromJson(Map<String, dynamic>.from(json));
  }

  Future<void> _storeTokens(Map<String, dynamic> data) async {
    final access = data['accessToken'];
    final refresh = data['refreshToken'];
    if (access is! String || refresh is! String) throw const FormatException();
    await _tokens.writeTokens(accessToken: access, refreshToken: refresh);
    await _tokens.writeUser(_user(data['user']).toJson());
  }

  /// Đổi lỗi Dio / phản hồi sai dạng thành [AuthException] có thông báo cho người dùng
  Future<T> _guard<T>(String fallback, Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      final body = error.response?.data;
      if (body is Map) {
        throw AuthException(
          body['error'] is String ? body['error'] as String : fallback,
          code: body['code'] as String?,
          field: body['field'] as String?,
        );
      }
      throw const AuthException(
        'Không thể kết nối máy chủ. Vui lòng kiểm tra mạng và thử lại.',
        code: 'NETWORK_ERROR',
      );
    } on FormatException {
      throw const AuthException('Phản hồi từ máy chủ không hợp lệ.');
    }
  }

  static bool _isEmpty(String? value) => value == null || value.isEmpty;
}

/// Người dùng đã lưu, chỉ khi máy còn giữ phiên (còn refresh hoặc access token)
Future<UserModel?> _readCachedUser(TokenStorage tokens) async {
  final refresh = await tokens.readRefreshToken();
  final access = await tokens.readAccessToken();
  if ((refresh == null || refresh.isEmpty) &&
      (access == null || access.isEmpty)) {
    return null;
  }
  final json = await tokens.readUser();
  if (json == null) return null;
  try {
    return UserModel.fromJson(json);
  } catch (_) {
    return null;
  }
}
