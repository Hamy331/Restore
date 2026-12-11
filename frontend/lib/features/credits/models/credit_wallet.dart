import 'package:equatable/equatable.dart';

/// Số dư ví xu (`GET /credits/wallet`)
class CreditWallet extends Equatable {
  /// Xu dùng được
  final int available;

  /// Xu đang giữ cho tin chờ duyệt
  final int held;

  const CreditWallet({this.available = 0, this.held = 0});

  factory CreditWallet.fromJson(Map<String, dynamic> json) => CreditWallet(
    available: (json['available'] as num?)?.toInt() ?? 0,
    held: (json['held'] as num?)?.toInt() ?? 0,
  );

  @override
  List<Object?> get props => [available, held];
}
