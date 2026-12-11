import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/auth_repository.dart';
import 'register_event.dart';
import 'register_state.dart';
import 'package:restore/core/blocs/safe_emit.dart';

class RegisterBloc extends Bloc<RegisterEvent, RegisterState>
    with SafeEmit<RegisterState> {
  final AuthRepository _authRepository;

  RegisterBloc(this._authRepository) : super(RegisterInitial()) {
    on<SubmitRegisterEvent>(_onSubmitRegister);
  }

  Future<void> _onSubmitRegister(
    SubmitRegisterEvent event,
    Emitter<RegisterState> emit,
  ) async {
    if (event.email.isEmpty ||
        event.password.isEmpty ||
        event.username.isEmpty ||
        event.fullName.isEmpty) {
      emit(RegisterFailure('', code: 'MISSING_FIELDS'));
      return;
    }

    emit(RegisterLoading());

    try {
      await _authRepository.register(
        email: event.email,
        password: event.password,
        username: event.username,
        fullName: event.fullName,
      );
      emit(RegisterSuccess());
    } on AuthException catch (e) {
      emit(RegisterFailure(e.message, code: e.code));
    } catch (e) {
      emit(RegisterFailure(e.toString().replaceAll('Exception: ', '')));
    }
  }
}
