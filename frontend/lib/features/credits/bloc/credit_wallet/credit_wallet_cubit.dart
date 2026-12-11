import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/credit_repository.dart';
import 'credit_wallet_state.dart';

/// Số dư trên trang ví xu.
class CreditWalletCubit extends Cubit<CreditWalletState> {
  CreditWalletCubit({required CreditRepository repository})
    : _repository = repository,
      super(const CreditWalletState());

  final CreditRepository _repository;

  /// Giữ số dư đang hiển thị trong lúc làm mới.
  Future<void> load() async {
    if (state.status != CreditWalletStatus.ready) {
      emit(state.copyWith(status: CreditWalletStatus.loading));
    }
    try {
      final wallet = await _repository.getWallet();
      if (isClosed) return;
      emit(CreditWalletState(status: CreditWalletStatus.ready, wallet: wallet));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(status: CreditWalletStatus.failure));
    }
  }
}
