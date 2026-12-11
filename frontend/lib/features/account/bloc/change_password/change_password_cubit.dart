import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/features/auth/repositories/auth_repository.dart';
import 'change_password_state.dart';

class ChangePasswordCubit extends Cubit<ChangePasswordState> {
  ChangePasswordCubit({AuthRepository? repository})
    : _repository = repository ?? AuthRepository(),
      super(ChangePasswordState.ready);
  final AuthRepository _repository;
  Future<void> changePassword({
    String? currentPassword,
    required String newPassword,
  }) async {
    emit(ChangePasswordState.saving);
    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
    } finally {
      if (!isClosed) emit(ChangePasswordState.ready);
    }
  }
}
