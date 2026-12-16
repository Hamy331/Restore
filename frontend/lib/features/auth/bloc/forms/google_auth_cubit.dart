import 'package:restore/data/models/user_model.dart';
import 'package:restore/services/google_sign_in_service.dart';

import '../../repositories/auth_repository.dart';
import 'auth_form_cubit.dart';

/// Đăng nhập / đăng ký bằng Google: lấy ID token Firebase rồi đổi lấy phiên
/// của backend ([AuthRepository.loginWithGoogle] lưu token như đăng nhập thường).
///
/// Dùng chung [AuthFormState] với các form khác. Lỗi phía máy (popup-blocked,
/// network, unavailable, failed) cũng nằm trong `error.code`, cạnh mã lỗi của
/// backend (ACCOUNT_DISABLED, INVALID_GOOGLE_TOKEN...).
class GoogleAuthCubit extends AuthFormCubit<UserModel> {
  GoogleAuthCubit(this._repository, this._google);

  final AuthRepository _repository;
  final GoogleSignInService _google;

  bool get supported => _google.supported;

  /// Gọi thẳng trong hàm bấm nút: [GoogleSignInService.signIn] chạy ngay,
  /// trước mọi `await`, để trình duyệt cho mở cửa sổ đăng nhập.
  Future<void> signIn() async {
    if (state.isLoading) return;
    final pending = _google.signIn();
    emit(const AuthFormState(status: AuthFormStatus.loading));
    await _complete(pending, keepLoadingWhenEmpty: true);
  }

  /// Trang vừa quay về từ Google (web di động): hoàn tất đăng nhập
  Future<void> resumeRedirect() async {
    final pending = _google.redirectResult();
    await _complete(pending, keepLoadingWhenEmpty: false);
  }

  Future<void> _complete(
    Future<String?> pending, {
    required bool keepLoadingWhenEmpty,
  }) async {
    final String? idToken;
    try {
      idToken = await pending;
    } on GoogleSignInException catch (error) {
      // Tự đóng cửa sổ Google: về trạng thái chờ, không báo lỗi
      emit(
        error.code == 'cancelled'
            ? const AuthFormState()
            : _failure(error.code),
      );
      return;
    } catch (_) {
      emit(_failure('failed'));
      return;
    }
    if (idToken == null) {
      // Đang chuyển sang trang Google: giữ trạng thái chờ đến khi trang rời đi
      if (!keepLoadingWhenEmpty) emit(const AuthFormState());
      return;
    }
    if (!state.isLoading) {
      emit(const AuthFormState(status: AuthFormStatus.loading));
    }
    try {
      final user = await _repository.loginWithGoogle(idToken);
      emit(AuthFormState(status: AuthFormStatus.success, result: user));
    } on AuthException catch (error) {
      emit(AuthFormState(status: AuthFormStatus.failure, error: error));
    } catch (_) {
      emit(_failure('failed'));
    }
  }

  AuthFormState<UserModel> _failure(String code) => AuthFormState(
    status: AuthFormStatus.failure,
    error: AuthException('', code: code),
  );
}
