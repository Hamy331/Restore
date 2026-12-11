import 'package:equatable/equatable.dart';

import '../../models/credit_wallet.dart';

enum CreditWalletStatus { loading, ready, failure }

class CreditWalletState extends Equatable {
  final CreditWalletStatus status;
  final CreditWallet wallet;

  const CreditWalletState({
    this.status = CreditWalletStatus.loading,
    this.wallet = const CreditWallet(),
  });

  CreditWalletState copyWith({CreditWalletStatus? status}) =>
      CreditWalletState(status: status ?? this.status, wallet: wallet);

  @override
  List<Object?> get props => [status, wallet];
}
