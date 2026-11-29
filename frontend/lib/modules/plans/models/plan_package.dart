import 'package:equatable/equatable.dart';
import 'package:restore/data/models/enums/subscription_plan.dart';

/// Gói Business từ API; giá tháng và năm đều trả bằng xu.
class PlanPackage extends Equatable {
  const PlanPackage({
    required this.id,
    required this.tier,
    required this.name,
    required this.priceCredits,
    required this.priorityLevel,
    this.yearlyPriceCredits = 0,
    this.quotaMultiplierPercent = 100,
    this.freeDaysPercent = 100,
    this.extraListingDiscountPercent = 0,
    this.spotlightDiscountPercent = 0,
    this.extendDiscountPercent = 0,
    this.periodMonths = 1,
    this.dailyListingLimit = 0,
    this.activeListingLimit = 0,
    this.draftLimit = 0,
    this.monthlyPromotionQuota = 0,
    this.boostDiscountPercent = 0,
  });

  final String id;

  /// PERSONAL, BASIC, GROWING hoặc PRO.
  final String tier;
  final String name;
  final int priceCredits;
  final int yearlyPriceCredits;
  final int quotaMultiplierPercent;
  final int freeDaysPercent;
  final int extraListingDiscountPercent;
  final int spotlightDiscountPercent;
  final int extendDiscountPercent;
  final int periodMonths;
  final int priorityLevel;
  final int dailyListingLimit;
  final int activeListingLimit;
  final int draftLimit;
  final int monthlyPromotionQuota;
  final int boostDiscountPercent;

  /// Gói tương ứng trong app.
  SubscriptionPlan get plan => SubscriptionPlan.fromTier(tier);

  bool get isPersonal => plan == SubscriptionPlan.personal;

  int creditsForPeriod(int months) =>
      months == 12 ? yearlyPriceCredits : priceCredits;

  factory PlanPackage.fromJson(Map<String, dynamic> json) {
    int read(String key) => (json[key] as num?)?.toInt() ?? 0;
    return PlanPackage(
      id: '${json['id']}',
      tier: '${json['tier']}',
      name: '${json['name'] ?? ''}',
      priceCredits: read('priceCredits'),
      yearlyPriceCredits: read('yearlyPriceCredits'),
      quotaMultiplierPercent:
          (json['quotaMultiplierPercent'] as num?)?.toInt() ?? 100,
      freeDaysPercent: (json['freeDaysPercent'] as num?)?.toInt() ?? 100,
      extraListingDiscountPercent: read('extraListingDiscountPercent'),
      spotlightDiscountPercent: read('spotlightDiscountPercent'),
      extendDiscountPercent: read('extendDiscountPercent'),
      periodMonths: (json['periodMonths'] as num?)?.toInt() ?? 1,
      priorityLevel: read('priorityLevel'),
      dailyListingLimit: read('dailyListingLimit'),
      activeListingLimit: read('activeListingLimit'),
      draftLimit: read('draftLimit'),
      monthlyPromotionQuota: read('monthlyPromotionQuota'),
      boostDiscountPercent: read('boostDiscountPercent'),
    );
  }

  @override
  List<Object?> get props => [
    id,
    tier,
    name,
    priceCredits,
    yearlyPriceCredits,
    quotaMultiplierPercent,
    freeDaysPercent,
    extraListingDiscountPercent,
    spotlightDiscountPercent,
    extendDiscountPercent,
    periodMonths,
    priorityLevel,
    dailyListingLimit,
    activeListingLimit,
    draftLimit,
    monthlyPromotionQuota,
    boostDiscountPercent,
  ];
}

/// Gói đang dùng trên mọi ngành (API `GET /stores/me`).
class CurrentPlan extends Equatable {
  const CurrentPlan({
    required this.package,
    this.endsAt,
    this.periodMonths = 1,
    this.businessDiscountPercent = 0,
  });

  final PlanPackage package;
  final DateTime? endsAt;

  final int periodMonths;
  final int businessDiscountPercent;

  /// Gói trả phí còn hạn
  bool isActiveAt(DateTime now) =>
      !package.isPersonal && endsAt != null && endsAt!.isAfter(now);

  factory CurrentPlan.fromJson(Map<String, dynamic> json) {
    return CurrentPlan(
      package: PlanPackage.fromJson(
        Map<String, dynamic>.from(json['package'] as Map),
      ),
      endsAt: DateTime.tryParse('${json['endsAt']}')?.toLocal(),
      periodMonths: (json['periodMonths'] as num?)?.toInt() ?? 1,
      businessDiscountPercent:
          (json['businessDiscountPercent'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
    package,
    endsAt,
    periodMonths,
    businessDiscountPercent,
  ];
}

/// Cách đổi sang gói mới: mua mới, gia hạn đúng gói, hoặc nâng gói giữa kỳ
enum PlanChangeMode {
  newPlan,
  renew,
  upgrade;

  static PlanChangeMode fromApi(Object? value) => switch (value) {
    'RENEW' => renew,
    'UPGRADE' => upgrade,
    _ => newPlan,
  };
}

/// Báo giá (API `GET /stores/quote`): [credit] là phần còn lại của gói cũ
/// được trừ khi nâng gói, [amount] là số xu phải trả.
class PlanQuote extends Equatable {
  const PlanQuote({
    required this.packageId,
    required this.mode,
    required this.price,
    required this.credit,
    required this.amount,
    required this.endsAt,
    required this.available,
    this.periodMonths = 1,
    this.discountPercent = 0,
  });

  final String packageId;
  final PlanChangeMode mode;
  final int price;
  final int credit;
  final int amount;
  final DateTime endsAt;
  final int available;
  final int periodMonths;
  final int discountPercent;

  bool get enough => available >= amount;

  factory PlanQuote.fromJson(Map<String, dynamic> json) {
    int read(String key) => (json[key] as num?)?.toInt() ?? 0;
    return PlanQuote(
      packageId: '${json['packageId']}',
      mode: PlanChangeMode.fromApi(json['mode']),
      price: read('price'),
      credit: read('credit'),
      amount: read('amount'),
      endsAt:
          DateTime.tryParse('${json['endsAt']}')?.toLocal() ?? DateTime.now(),
      available: read('available'),
      periodMonths: (json['periodMonths'] as num?)?.toInt() ?? 1,
      discountPercent: read('discountPercent'),
    );
  }

  @override
  List<Object?> get props => [
    packageId,
    mode,
    price,
    credit,
    amount,
    endsAt,
    available,
    periodMonths,
    discountPercent,
  ];
}

/// Backend từ chối mua gói (409 / 400): [code] như `NOT_ENOUGH_CREDITS`,
/// `STORE_DOWNGRADE_NOT_ALLOWED`.
class PlanActionException implements Exception {
  const PlanActionException(this.code, {this.message, this.details = const {}});

  final String code;
  final String? message;
  final Map<String, dynamic> details;

  static const notEnoughCredits = 'NOT_ENOUGH_CREDITS';
  static const downgradeNotAllowed = 'STORE_DOWNGRADE_NOT_ALLOWED';

  @override
  String toString() => 'PlanActionException($code)';
}
