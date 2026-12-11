import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/auth_repository.dart';
import 'verify_email_state.dart';
import 'package:restore/core/blocs/safe_emit.dart';

class VerifyEmailCubit extends Cubit<VerifyEmailState>
    with SafeEmit<VerifyEmailState> {
  final AuthRepository _authRepository;

  VerifyEmailCubit(this._authRepository) : super(VerifyEmailInitial());

  Future<void> verifyOtp(String email, String otp) async {
    if (otp.length != 6) {
      emit(const VerifyEmailFailure('', code: 'INVALID_OTP_FORMAT'));
      return;
    }

    emit(VerifyEmailLoading());
    try {
      await _authRepository.verifyRegistrationOtp(email, otp);
      emit(VerifyEmailSuccess());
    } on AuthException catch (e) {
      emit(VerifyEmailFailure(e.message, code: e.code));
    } catch (e) {
      emit(VerifyEmailFailure(e.toString().replaceAll('Exception: ', '')));
    }
  }
}
