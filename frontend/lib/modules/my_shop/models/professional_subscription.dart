import 'package:equatable/equatable.dart';

enum ProfessionalStatus {
  none,
  trial,
  paid,
  expired;

  static ProfessionalStatus fromApi(Object? value) => switch (value) {
    'TRIAL' => trial,
    'PAID' => paid,
    'EXPIRED' => expired,
    _ => none,
  };
}

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

/// Trạng thái rút gọn từ `/users/me` và hồ sơ shop; không suy quyền từ gói Business.
class ProfessionalAccess extends Equatable {
  const ProfessionalAccess({
    this.status = ProfessionalStatus.none,
    this.active = false,
    this.endsAt,
    this.trialEndsAt,
    this.paidUntil,
  });

  final ProfessionalStatus status;
  final bool active;
  final DateTime? endsAt;
  final DateTime? trialEndsAt;
  final DateTime? paidUntil;

  bool activeAt(DateTime now) =>
      active && endsAt != null && endsAt!.isAfter(now);

  /// Cập nhật nhãn theo mốc thời gian đã biết, vẫn giữ cờ quyền của server.
  ProfessionalStatus statusAt(DateTime now) {
    if (!activeAt(now)) {
      return status == ProfessionalStatus.trial ||
              status == ProfessionalStatus.paid
          ? ProfessionalStatus.expired
          : status;
    }
    if (status == ProfessionalStatus.trial &&
        trialEndsAt != null &&
        !trialEndsAt!.isAfter(now)) {
      return paidUntil?.isAfter(now) == true
          ? ProfessionalStatus.paid
          : ProfessionalStatus.expired;
    }
    return status;
  }

  /// Khi đã trả trước trong thời gian thử, hạn trả phí không kéo dài số ngày thử.
  int trialDaysLeftAt(DateTime now) {
    final end = trialEndsAt ?? endsAt;
    if (end == null || !end.isAfter(now)) return 0;
    final duration = end.difference(now).inMilliseconds;
    return (duration + Duration.millisecondsPerDay - 1) ~/
        Duration.millisecondsPerDay;
  }

  factory ProfessionalAccess.fromJson(Map<String, dynamic> json) =>
      ProfessionalAccess(
        status: ProfessionalStatus.fromApi(json['status']),
        active: json['active'] == true,
        endsAt: _date(json['endsAt']),
        trialEndsAt: _date(json['trialEndsAt']),
        paidUntil: _date(json['paidUntil']),
      );

  @override
  List<Object?> get props => [status, active, endsAt, trialEndsAt, paidUntil];
}

/// Cấu hình từ server; giá tháng là đồng, không phải xu.
class ProfessionalConfig extends Equatable {
  const ProfessionalConfig({
    required this.monthlyPrice,
    required this.minMonths,
    required this.maxMonths,
    required this.trialDays,
    required this.businessDiscountPercent,
  });

  final int monthlyPrice;
  final int minMonths;
  final int maxMonths;
  final int trialDays;
  final int businessDiscountPercent;

  bool allows(int months) => months >= minMonths && months <= maxMonths;

  factory ProfessionalConfig.fromJson(Map<String, dynamic> json) {
    int read(String key) => (json[key] as num?)?.toInt() ?? 0;
    final config = ProfessionalConfig(
      monthlyPrice: read('monthlyPrice'),
      minMonths: read('minMonths'),
      maxMonths: read('maxMonths'),
      trialDays: read('trialDays'),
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
    trialDays,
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

/// Dữ liệu đầy đủ của trang Shop Professional, độc lập với gói Business.
class ProfessionalSubscription extends ProfessionalAccess {
  const ProfessionalSubscription({
    super.status,
    super.active,
    super.endsAt,
    super.trialEndsAt,
    super.paidUntil,
    this.trialUsed = false,
    this.shopApproved = false,
    this.config,
    this.quote,
    this.available = 0,
  });

  final bool trialUsed;
  final bool shopApproved;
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
      trialEndsAt: access.trialEndsAt,
      paidUntil: access.paidUntil,
      trialUsed: json['trialUsed'] == true,
      shopApproved: json['shopApproved'] == true,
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
  ) {
    final trial = trialEndsAt != null && trialEndsAt!.isAfter(now);
    final ends = trial && trialEndsAt!.isAfter(receipt.endsAt)
        ? trialEndsAt!
        : receipt.endsAt;
    return ProfessionalSubscription(
      status: trial ? ProfessionalStatus.trial : ProfessionalStatus.paid,
      active: shopApproved && ends.isAfter(now),
      endsAt: ends,
      trialEndsAt: trialEndsAt,
      paidUntil: receipt.endsAt,
      trialUsed: trialUsed,
      shopApproved: shopApproved,
      config: config,
      available: (available - receipt.amount).clamp(0, available),
    );
  }

  @override
  List<Object?> get props => [
    ...super.props,
    trialUsed,
    shopApproved,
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
  static const shopNotApproved = 'SHOP_NOT_APPROVED';
  static const invalidMonths = 'INVALID_PROFESSIONAL_MONTHS';

  @override
  String toString() => 'ProfessionalActionException($code)';
}
