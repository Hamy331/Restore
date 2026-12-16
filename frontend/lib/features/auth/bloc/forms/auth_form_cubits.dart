import 'package:restore/data/models/user_model.dart';

import '../../repositories/auth_repository.dart';
import 'auth_form_cubit.dart';

// Mỗi form auth có một cubit nhỏ: gọi đúng một hàm của AuthRepository qua
// AuthFormCubit.run. View đọc AuthFormState để hiện nút chờ, lỗi, hoặc chuyển
// trang khi thành công. Đăng nhập Google ở google_auth_cubit.dart.

/// Trang /login và hộp đăng nhập desktop. Thành công: `result` là người dùng,
/// view báo `AuthBloc` bằng `LoggedIn`.
class LoginCubit extends AuthFormCubit<UserModel> {
  LoginCubit([AuthRepository? repository])
    : _repository = repository ?? AuthRepository();
  final AuthRepository _repository;

  Future<void> submit(String email, String password) =>
      run(() => _repository.login(email, password));
}

/// Trang /register: thành công thì sang trang nhập mã xác minh email
class RegisterCubit extends AuthFormCubit<void> {
  RegisterCubit([AuthRepository? repository])
    : _repository = repository ?? AuthRepository();
  final AuthRepository _repository;

  Future<void> submit({
    required String email,
    required String password,
    required String username,
    required String fullName,
  }) => run(
    () => _repository.register(
      email: email,
      password: password,
      username: username,
      fullName: fullName,
    ),
  );
}

/// Trang /verify-email: mã đúng thì đăng nhập luôn (phiên đã được lưu)
class VerifyEmailCubit extends AuthFormCubit<UserModel> {
  VerifyEmailCubit([AuthRepository? repository])
    : _repository = repository ?? AuthRepository();
  final AuthRepository _repository;

  Future<void> verify(String email, String otp) =>
      run(() => _repository.verifyRegistrationOtp(email, otp));

  /// Gửi lại mã; lỗi ném ra cho `OtpForm` hiện
  Future<void> resend(String email) => _repository.resendRegistrationOtp(email);
}

/// Quên mật khẩu, bước 1 (/forgot-password): gửi mã tới email
class ForgotPasswordCubit extends AuthFormCubit<void> {
  ForgotPasswordCubit([AuthRepository? repository])
    : _repository = repository ?? AuthRepository();
  final AuthRepository _repository;

  Future<void> sendCode(String email) =>
      run(() => _repository.forgotPassword(email));
}

/// Quên mật khẩu, bước 2 (/forgot-password/otp): `result` là resetToken
class VerifyResetCodeCubit extends AuthFormCubit<String> {
  VerifyResetCodeCubit([AuthRepository? repository])
    : _repository = repository ?? AuthRepository();
  final AuthRepository _repository;

  Future<void> verify(String email, String otp) =>
      run(() => _repository.verifyForgotPasswordOtp(email, otp));

  /// Gửi lại mã; lỗi ném ra cho `OtpForm` hiện
  Future<void> resend(String email) => _repository.forgotPassword(email);
}

/// Quên mật khẩu, bước 3 (/reset-password): đặt mật khẩu mới bằng resetToken
class ResetPasswordCubit extends AuthFormCubit<void> {
  ResetPasswordCubit([AuthRepository? repository])
    : _repository = repository ?? AuthRepository();
  final AuthRepository _repository;

  Future<void> reset(String resetToken, String password) =>
      run(() => _repository.resetPassword(resetToken, password));
}
