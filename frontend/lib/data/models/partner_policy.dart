import 'package:equatable/equatable.dart';

/// Chính sách cam kết của Đối tác RoundStore: bảo hành tối thiểu 3 tháng,
/// đổi trả 7 / 15 / 30 ngày khi hàng lỗi hoặc sai mô tả. Hiện trên chi tiết
/// tin: "🛡 Bảo hành 3 tháng · Đổi trả 7 ngày".
class PartnerPolicy extends Equatable {
  final int warrantyMonths;
  final int returnDays;

  const PartnerPolicy({required this.warrantyMonths, required this.returnDays});

  /// Mức tối thiểu và các lựa chọn, khớp PARTNER_POLICY ở backend
  static const warrantyMinMonths = 3;
  static const warrantyMaxMonths = 36;
  static const returnDayOptions = [7, 15, 30];

  static PartnerPolicy? fromJson(Object? json) {
    if (json is! Map) return null;
    final warranty = (json['warrantyMonths'] as num?)?.toInt();
    final days = (json['returnDays'] as num?)?.toInt();
    if (warranty == null || days == null) return null;
    return PartnerPolicy(warrantyMonths: warranty, returnDays: days);
  }

  Map<String, dynamic> toJson() => {
    'warrantyMonths': warrantyMonths,
    'returnDays': returnDays,
  };

  /// "Bảo hành 3 tháng · Đổi trả 7 ngày"
  String get label =>
      'Bảo hành $warrantyMonths tháng · Đổi trả $returnDays ngày';

  @override
  List<Object?> get props => [warrantyMonths, returnDays];
}
