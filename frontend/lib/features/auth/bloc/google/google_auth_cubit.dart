import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/blocs/safe_emit.dart';
import 'package:restore/data/models/user_model.dart';
import 'package:restore/services/google_sign_in_service.dart';

import '../../repositories/auth_repository.dart';

enum GoogleAuthStatus { idle, loading, success, failure }

class GoogleAuthState extends Equatable {
  const GoogleAuthState({
    this.status = GoogleAuthStatus.idle,
    this.user,
    this.errorCode,
    this.serverMessage,
  });

  final GoogleAuthStatus status;
  final UserModel? user;

  /// Mã lỗi phía máy (popup-blocked, network, unavailable, failed) hoặc mã lỗi
  /// của backend (ACCOUNT_DISABLED, INVALID_GOOGLE_TOKEN...)
  final String? errorCode;

  /// Câu báo backend trả về (tiếng Việt), dùng khi app không có câu riêng
  final String? serverMessage;

  bool get isLoading => status == GoogleAuthStatus.loading;

  @override
  List<Object?> get props => [status, user, errorCode, serverMessage];
}

/// Đăng nhập / đăng ký bằng Google: lấy ID token Firebase rồi đổi lấy phiên
/// của backend ([AuthRepository.loginWithGoogle] lưu token như đăng nhập thường).
class GoogleAuthCubit extends Cubit<GoogleAuthState>
    with SafeEmit<GoogleAuthState> {
  GoogleAuthCubit(this._repository, this._google)
    : super(const GoogleAuthState());

  final AuthRepository _repository;
  final GoogleSignInService _google;

  bool get supported => _google.supported;

  /// Gọi thẳng trong hàm bấm nút: [GoogleSignInService.signIn] chạy ngay,
  /// trước mọi `await`, để trình duyệt cho mở cửa sổ đăng nhập.
  Future<void> signIn() async {
    if (state.isLoading) return;
    final pending = _google.signIn();
    emit(const GoogleAuthState(status: GoogleAuthStatus.loading));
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
      if (error.code == 'cancelled') {
        emit(const GoogleAuthState());
      } else {
        emit(_failure(error.code));
      }
      return;
    } catch (_) {
      emit(_failure('failed'));
      return;
    }
    if (idToken == null) {
      // Đang chuyển sang trang Google: giữ trạng thái chờ đến khi trang rời đi
      if (!keepLoadingWhenEmpty) emit(const GoogleAuthState());
      return;
    }
    if (!state.isLoading) {
      emit(const GoogleAuthState(status: GoogleAuthStatus.loading));
    }
    try {
      final user = await _repository.loginWithGoogle(idToken);
      emit(GoogleAuthState(status: GoogleAuthStatus.success, user: user));
    } on AuthException catch (error) {
      emit(_failure(error.code ?? 'failed', serverMessage: error.message));
    } catch (_) {
      emit(_failure('failed'));
    }
  }

  GoogleAuthState _failure(String code, {String? serverMessage}) =>
      GoogleAuthState(
        status: GoogleAuthStatus.failure,
        errorCode: code,
        serverMessage: serverMessage,
      );
}
