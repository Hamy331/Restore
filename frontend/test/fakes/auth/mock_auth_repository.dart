// Dữ liệu giả cho test: tách từ lib/features/auth/repositories/auth_repository.dart
import 'package:restore/data/models/user_model.dart';
import 'auth_mock_data.dart';
import 'package:restore/features/auth/repositories/auth_repository.dart';
import 'package:restore/services/token_storage.dart';

/// Đăng nhập bằng tài khoản mẫu, không cần backend.
///
/// Tài khoản: xem [AuthMockData.accounts] (mật khẩu chung [AuthMockData.password]),
/// mọi OTP là [AuthMockData.otp]. Phiên vẫn lưu trong [TokenStorage] nên
/// ghi nhớ đăng nhập giống bản thật.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository({
    TokenStorage? tokenStorage,
    this.latency = const Duration(milliseconds: 400),
  }) : _tokens = tokenStorage ?? TokenStorage();

  final TokenStorage _tokens;
  final Duration latency;

  @override
  Future<void> cacheProfile(UserModel user) => _tokens.writeUser(user.toJson());

  /// Tài khoản đăng ký mới trong phiên chạy app: email → user
  static final Map<String, Map<String, dynamic>> _registered = {};

  static Map<String, dynamic>? _account(String email) {
    final key = email.trim().toLowerCase();
    return _registered[key] ??
        AuthMockData.accounts.where((user) => user['email'] == key).firstOrNull;
  }

  Future<UserModel> _signIn(Map<String, dynamic> account) async {
    await _tokens.writeTokens(
      accessToken: '${AuthMockData.tokenPrefix}${account['email']}',
      refreshToken: '${AuthMockData.tokenPrefix}${account['email']}',
    );
    await _tokens.writeUser(account);
    return UserModel.fromJson(account);
  }

  @override
  Future<UserModel?> cachedUser() => _readCachedUser(_tokens);

  @override
  Future<UserModel> login(String email, String password) async {
    await Future<void>.delayed(latency);
    final account = _account(email);
    if (account == null || password != AuthMockData.password) {
      throw const AuthException(
        'Email hoặc mật khẩu không chính xác.',
        code: 'INVALID_CREDENTIALS',
      );
    }
    if (account['status'] == 'UNVERIFIED') {
      throw const AuthException(
        'Vui lòng xác minh email trước khi đăng nhập.',
        code: 'EMAIL_NOT_VERIFIED',
      );
    }
    return _signIn(account);
  }

  /// Mọi token Google đăng nhập vào tài khoản mẫu đầu tiên
  @override
  Future<UserModel> loginWithGoogle(String idToken) async {
    await Future<void>.delayed(latency);
    return _signIn(AuthMockData.accounts.first);
  }

  @override
  Future<void> register({
    required String email,
    required String password,
    required String username,
    required String fullName,
  }) async {
    await Future<void>.delayed(latency);
    final key = email.trim().toLowerCase();
    if (_account(key) != null) {
      throw const AuthException(
        'Email đã được sử dụng.',
        code: 'EMAIL_EXISTS',
        field: 'email',
      );
    }
    _registered[key] = {
      'id': 'user_${_registered.length + 1}',
      'email': key,
      'fullName': fullName.trim(),
      'username': username.trim(),
      'role': 'USER',
      'status': 'UNVERIFIED',
    };
  }

  @override
  Future<UserModel> verifyRegistrationOtp(String email, String otp) async {
    await Future<void>.delayed(latency);
    final account = _account(email);
    if (account == null) {
      throw const AuthException('Không tìm thấy tài khoản.');
    }
    _checkOtp(otp);
    final verified = {...account, 'status': 'ACTIVE'};
    _registered[account['email'] as String] = verified;
    return _signIn(verified);
  }

  @override
  Future<void> resendRegistrationOtp(String email) =>
      Future<void>.delayed(latency);

  @override
  Future<void> forgotPassword(String email) => Future<void>.delayed(latency);

  @override
  Future<String> verifyForgotPasswordOtp(String email, String otp) async {
    await Future<void>.delayed(latency);
    _checkOtp(otp);
    return 'mock-reset-token';
  }

  @override
  Future<void> resetPassword(String resetToken, String newPassword) async {
    await Future<void>.delayed(latency);
    await _tokens.clear();
  }

  /// Tài khoản mẫu dùng chung [AuthMockData.password] nên không đổi thật,
  /// chỉ kiểm tra như máy chủ
  @override
  Future<void> changePassword({
    String? currentPassword,
    required String newPassword,
  }) async {
    await Future<void>.delayed(latency);
    if (currentPassword == null) return;
    if (currentPassword != AuthMockData.password) {
      throw const AuthException(
        'Mật khẩu hiện tại không đúng.',
        code: 'WRONG_PASSWORD',
        field: 'currentPassword',
      );
    }
    if (newPassword == currentPassword) {
      throw const AuthException(
        'Mật khẩu mới phải khác mật khẩu hiện tại.',
        code: 'SAME_PASSWORD',
        field: 'newPassword',
      );
    }
  }

  @override
  Future<UserModel?> restoreSession() async {
    final token = await _tokens.readRefreshToken();
    if (token == null || !token.startsWith(AuthMockData.tokenPrefix)) {
      return null;
    }
    final account = _account(token.substring(AuthMockData.tokenPrefix.length));
    if (account == null) {
      await _tokens.clear();
      return null;
    }
    await _tokens.writeUser(account);
    return UserModel.fromJson(account);
  }

  @override
  Future<void> logout() => _tokens.clear();

  void _checkOtp(String otp) {
    if (otp.trim() != AuthMockData.otp) {
      throw const AuthException('Mã OTP không chính xác.', code: 'INVALID_OTP');
    }
  }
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
