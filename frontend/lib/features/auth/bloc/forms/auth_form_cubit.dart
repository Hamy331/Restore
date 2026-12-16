import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/blocs/safe_emit.dart';

import '../../repositories/auth_repository.dart';

enum AuthFormStatus { idle, loading, success, failure }

/// Trạng thái chung của mọi form auth (đăng nhập, đăng ký, nhập OTP, quên /
/// đặt lại mật khẩu, Google): chờ → đang gửi → thành công hoặc lỗi.
///
/// [result] là kết quả khi thành công (người dùng vừa đăng nhập, resetToken...).
/// [error] là lỗi từ [AuthRepository]; view đổi ra câu báo bằng `authErrorText`.
class AuthFormState<T> extends Equatable {
  const AuthFormState({
    this.status = AuthFormStatus.idle,
    this.result,
    this.error,
  });

  final AuthFormStatus status;
  final T? result;
  final AuthException? error;

  bool get isLoading => status == AuthFormStatus.loading;
  bool get isSuccess => status == AuthFormStatus.success;

  @override
  List<Object?> get props => [status, result, error?.code, error?.message];
}

/// Khuôn chung cho cubit của form auth: lớp con chỉ cần gọi [run] với hàm
/// của [AuthRepository] tương ứng (xem auth_form_cubits.dart).
class AuthFormCubit<T> extends Cubit<AuthFormState<T>>
    with SafeEmit<AuthFormState<T>> {
  AuthFormCubit() : super(AuthFormState<T>());

  /// Gửi form: bỏ qua khi đang gửi, phát loading → success / failure.
  /// Repository đã đổi mọi lỗi mạng / máy chủ thành [AuthException].
  @protected
  Future<void> run(Future<T> Function() action) async {
    if (state.isLoading) return;
    emit(AuthFormState<T>(status: AuthFormStatus.loading));
    try {
      final result = await action();
      emit(AuthFormState<T>(status: AuthFormStatus.success, result: result));
    } on AuthException catch (error) {
      emit(AuthFormState<T>(status: AuthFormStatus.failure, error: error));
    } catch (_) {
      // Lỗi ngoài dự kiến: vẫn thoát trạng thái chờ, view hiện câu báo chung
      emit(
        AuthFormState<T>(
          status: AuthFormStatus.failure,
          error: const AuthException(''),
        ),
      );
    }
  }
}
