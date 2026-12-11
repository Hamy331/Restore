import 'package:equatable/equatable.dart';

/// Trạng thái người bán Professional: chưa từng đăng ký, còn hạn, hết hạn.
/// Không có dùng thử: đồng ý hợp đồng và trả trước bằng xu là có hiệu lực ngay.
enum ProfessionalStatus {
  none,
  active,
  expired;

  static ProfessionalStatus fromApi(Object? value) => switch (value) {
    'ACTIVE' => active,
    'EXPIRED' => expired,
    _ => none,
  };
}

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

/// Trạng thái rút gọn từ `/users/me` và `/partners/me`: { status, active, endsAt }
class ProfessionalAccess extends Equatable {
  const ProfessionalAccess({
    this.status = ProfessionalStatus.none,
    this.active = false,
    this.endsAt,
  });

  final ProfessionalStatus status;
  final bool active;
  final DateTime? endsAt;

  bool activeAt(DateTime now) =>
      active && endsAt != null && endsAt!.isAfter(now);

  /// Nhãn theo mốc thời gian đã biết: còn hạn trên server nhưng đã qua [endsAt] thì coi như hết hạn
  ProfessionalStatus statusAt(DateTime now) =>
      status == ProfessionalStatus.active && !activeAt(now)
      ? ProfessionalStatus.expired
      : status;

  factory ProfessionalAccess.fromJson(Map<String, dynamic> json) =>
      ProfessionalAccess(
        status: ProfessionalStatus.fromApi(json['status']),
        active: json['active'] == true,
        endsAt: _date(json['endsAt']),
      );

  @override
  List<Object?> get props => [status, active, endsAt];
}

/// Cấu hình từ server; giá tháng tính bằng xu (1 xu = 1 đ).
class ProfessionalConfig extends Equatable {
  const ProfessionalConfig({
    required this.monthlyPrice,
    required this.minMonths,
    required this.maxMonths,
    required this.businessDiscountPercent,
  });

  final int monthlyPrice;
  final int minMonths;
  final int maxMonths;
  final int businessDiscountPercent;

  bool allows(int months) => months >= minMonths && months <= maxMonths;

  factory ProfessionalConfig.fromJson(Map<String, dynamic> json) {
    int read(String key) => (json[key] as num?)?.toInt() ?? 0;
    final config = ProfessionalConfig(
      monthlyPrice: read('monthlyPrice'),
      minMonths: read('minMonths'),
      maxMonths: read('maxMonths'),
      businessDiscountPercent: read('businessDiscountPercent'),
    );
    if (config.minMonths < 1 ||
        config.maxMonths < config.minMonths ||
        config.monthlyPrice < 0) {
      throw const FormatException('Invalid Professional configuration');
    }
    return config;
  }

  @override
  List<Object?> get props => [
    monthlyPrice,
    minMonths,
    maxMonths,
    businessDiscountPercent,
  ];
}

/// Báo giá hoặc biên nhận trả trước; amount là xu đã làm tròn ở server.
class ProfessionalQuote extends Equatable {
  const ProfessionalQuote({
    required this.months,
    required this.amount,
    required this.startsAt,
    required this.endsAt,
    required this.available,
  });

  final int months;
  final int amount;
  final DateTime startsAt;
  final DateTime endsAt;
  final int available;

  bool get enough => available >= amount;
  int get missing => (amount - available).clamp(0, amount);

  factory ProfessionalQuote.fromJson(
    Map<String, dynamic> json, {
    int? available,
  }) {
    final startsAt = _date(json['startsAt']);
    final endsAt = _date(json['endsAt']);
    if (startsAt == null || endsAt == null) {
      throw const FormatException('Missing Professional period');
    }
    return ProfessionalQuote(
      months: (json['months'] as num).toInt(),
      amount: (json['amount'] as num).toInt(),
      startsAt: startsAt,
      endsAt: endsAt,
      available: (json['available'] as num?)?.toInt() ?? available ?? 0,
    );
  }

  @override
  List<Object?> get props => [months, amount, startsAt, endsAt, available];
}

/// Trang Người bán Professional (`GET /stores/professional`), độc lập với gói Business.
class ProfessionalSubscription extends ProfessionalAccess {
  const ProfessionalSubscription({
    super.status,
    super.active,
    super.endsAt,
    this.paidUntil,
    this.termsVersion = '',
    this.config,
    this.quote,
    this.available = 0,
  });

  final DateTime? paidUntil;

  /// Phiên bản hợp đồng Professional hiện hành, gửi kèm khi đồng ý
  final String termsVersion;
  final ProfessionalConfig? config;
  final ProfessionalQuote? quote;
  final int available;

  factory ProfessionalSubscription.fromJson(Map<String, dynamic> json) {
    final access = ProfessionalAccess.fromJson(json);
    final available = (json['available'] as num?)?.toInt() ?? 0;
    return ProfessionalSubscription(
      status: access.status,
      active: access.active,
      endsAt: access.endsAt,
      paidUntil: _date(json['paidUntil']),
      termsVersion: json['termsVersion'] as String? ?? '',
      config: json['config'] is Map
          ? ProfessionalConfig.fromJson(
              Map<String, dynamic>.from(json['config'] as Map),
            )
          : null,
      quote: json['quote'] is Map
          ? ProfessionalQuote.fromJson(
              Map<String, dynamic>.from(json['quote'] as Map),
              available: available,
            )
          : null,
      available: available,
    );
  }

  /// Phản ánh biên nhận ngay cả khi lượt tải lại sau thanh toán bị mất mạng.
  ProfessionalSubscription withPayment(
    ProfessionalQuote receipt,
    DateTime now,
  ) => ProfessionalSubscription(
    status: ProfessionalStatus.active,
    active: receipt.endsAt.isAfter(now),
    endsAt: receipt.endsAt,
    paidUntil: receipt.endsAt,
    termsVersion: termsVersion,
    config: config,
    available: (available - receipt.amount).clamp(0, available),
  );

  @override
  List<Object?> get props => [
    ...super.props,
    paidUntil,
    termsVersion,
    config,
    quote,
    available,
  ];
}

class ProfessionalActionException implements Exception {
  const ProfessionalActionException(
    this.code, {
    this.message,
    this.details = const {},
  });

  final String code;
  final String? message;
  final Map<String, dynamic> details;

  static const notEnoughCredits = 'NOT_ENOUGH_CREDITS';
  static const termsNotAccepted = 'TERMS_NOT_ACCEPTED';
  static const invalidMonths = 'INVALID_PROFESSIONAL_MONTHS';

  @override
  String toString() => 'ProfessionalActionException($code)';
}
