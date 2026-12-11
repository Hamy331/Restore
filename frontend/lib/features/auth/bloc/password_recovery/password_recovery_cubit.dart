import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/features/auth/repositories/auth_repository.dart';
import 'password_recovery_state.dart';

class PasswordRecoveryCubit extends Cubit<PasswordRecoveryState> {
  PasswordRecoveryCubit({AuthRepository? repository})
    : _repository = repository ?? AuthRepository(),
      super(PasswordRecoveryState.ready);
  final AuthRepository _repository;
  Future<T> _submit<T>(Future<T> Function() action) async {
    emit(PasswordRecoveryState.submitting);
    try {
      return await action();
    } finally {
      if (!isClosed) emit(PasswordRecoveryState.ready);
    }
  }

  Future<void> sendCode(String email) =>
      _submit(() => _repository.forgotPassword(email));
  Future<void> resendCode(String email) => _repository.forgotPassword(email);
  Future<String> verify(String email, String otp) =>
      _submit(() => _repository.verifyForgotPasswordOtp(email, otp));
  Future<void> reset(String token, String password) =>
      _submit(() => _repository.resetPassword(token, password));
}
