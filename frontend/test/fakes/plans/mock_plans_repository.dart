// Dữ liệu giả cho test: tách từ lib/features/plans/repositories/plans_repository.dart
import 'package:restore/features/plans/models/plan_package.dart';
import 'package:restore/features/plans/repositories/plans_repository.dart';

/// Dữ liệu mẫu khi chạy không có backend
class MockPlansRepository implements PlansRepository {
  MockPlansRepository({
    List<PlanPackage>? packages,
    CurrentPlan? initialCurrent,
    int available = 5000000,
    int? businessDiscountPercent,
    DateTime Function()? now,
  }) : _available = available,
       _businessDiscountPercent =
           (businessDiscountPercent ??
                   initialCurrent?.businessDiscountPercent ??
                   0)
               .clamp(0, 100),
       _now = now ?? DateTime.now {
    _packages = List.unmodifiable(packages ?? _samplePackages);
    _current =
        initialCurrent ??
        CurrentPlan(
          package: _packages.firstWhere(
            (item) => item.tier == 'PERSONAL',
            orElse: () => _personal,
          ),
        );
  }

  /// Chỉ dùng ở chế độ dữ liệu mẫu. Bản thật đọc toàn bộ cấu hình từ API.
  static const _personal = PlanPackage(
    id: 'personal',
    tier: 'PERSONAL',
    name: 'Miễn phí',
    priceCredits: 0,
    priorityLevel: 0,
    draftLimit: 3,
  );
  static const _samplePackages = [
    _personal,
    PlanPackage(
      id: 'basic',
      tier: 'BASIC',
      name: 'Basic',
      priceCredits: 49000,
      yearlyPriceCredits: 490000,
      quotaMultiplierPercent: 150,
      priorityLevel: 1,
      draftLimit: 10,
      serviceDiscountPercent: 5,
    ),
    PlanPackage(
      id: 'growing',
      tier: 'GROWING',
      name: 'Growing',
      priceCredits: 99000,
      yearlyPriceCredits: 990000,
      quotaMultiplierPercent: 200,
      priorityLevel: 2,
      draftLimit: 20,
      displayDays: 66,
      serviceDiscountPercent: 7,
    ),
    PlanPackage(
      id: 'pro',
      tier: 'PRO',
      name: 'Pro',
      priceCredits: 179000,
      yearlyPriceCredits: 1790000,
      quotaMultiplierPercent: 300,
      priorityLevel: 3,
      draftLimit: 30,
      displayDays: 72,
      serviceDiscountPercent: 10,
    ),
  ];

  late final List<PlanPackage> _packages;
  late CurrentPlan _current;
  int _available;
  final int _businessDiscountPercent;
  final DateTime Function() _now;

  @override
  Future<List<PlanPackage>> packages() async => _packages;

  @override
  Future<CurrentPlan> current() async {
    final expired =
        !_current.package.isPersonal && !_current.isActiveAt(_now());
    return CurrentPlan(
      package: expired
          ? _packages.firstWhere(
              (item) => item.isPersonal,
              orElse: () => _personal,
            )
          : _current.package,
      endsAt: expired ? null : _current.endsAt,
      periodMonths: expired ? 1 : _current.periodMonths,
      businessDiscountPercent: _businessDiscountPercent,
      renewal: expired || _current.package.isPersonal ? null : _renewal(),
    );
  }

  bool _autoRenew = true;
  String? _nextPackageId;
  int? _nextPeriodMonths;

  PlanRenewal _renewal() {
    final next = _nextPackageId == null
        ? _current.package
        : _target(_nextPackageId!);
    final months = _nextPeriodMonths ?? _current.periodMonths;
    return PlanRenewal(
      autoRenew: _autoRenew,
      renewsAt: _current.endsAt!,
      packageId: next.id,
      planName: next.name,
      tier: next.tier,
      periodMonths: months,
      priceCredits:
          (next.creditsForPeriod(months) * (100 - _businessDiscountPercent) +
              99) ~/
          100,
      changed: _nextPackageId != null || _nextPeriodMonths != null,
    );
  }

  @override
  Future<PlanRenewal> setRenewal({
    required bool autoRenew,
    String? packageId,
    int? periodMonths,
  }) async {
    if (!_current.isActiveAt(_now()) || _current.package.isPersonal) {
      throw const PlanActionException('STORE_PLAN_NOT_ACTIVE');
    }
    _autoRenew = autoRenew;
    if (!autoRenew) {
      _nextPackageId = _nextPeriodMonths = null;
      return _renewal();
    }
    final target = packageId == null ? _current.package : _target(packageId);
    if (target.priorityLevel > _current.package.priorityLevel) {
      throw const PlanActionException('STORE_UPGRADE_NOW');
    }
    final months = periodMonths ?? _current.periodMonths;
    _nextPackageId = target.id == _current.package.id ? null : target.id;
    _nextPeriodMonths = months == _current.periodMonths ? null : months;
    return _renewal();
  }

  static Duration _period(int months) =>
      Duration(days: months == 12 ? 365 : 30);

  PlanPackage _target(String id) => _packages.firstWhere(
    (item) => item.id == id && !item.isPersonal,
    orElse: () => throw const PlanActionException('STORE_PACKAGE_NOT_FOUND'),
  );

  PlanQuote _quote(String packageId, int periodMonths, DateTime now) {
    if (periodMonths != 1 && periodMonths != 12) {
      throw const PlanActionException('INVALID_PLAN_PERIOD');
    }
    final target = _target(packageId);
    final listedPrice = target.creditsForPeriod(periodMonths);
    if (listedPrice <= 0) {
      throw const PlanActionException('PLAN_PERIOD_UNAVAILABLE');
    }
    final price = (listedPrice * (100 - _businessDiscountPercent) + 99) ~/ 100;
    final active = _current.isActiveAt(now);
    final same = active && _current.package.id == target.id;
    if (active &&
        !same &&
        target.priorityLevel <= _current.package.priorityLevel) {
      throw PlanActionException(
        PlanActionException.downgradeNotAllowed,
        details: {'endsAt': _current.endsAt!.toIso8601String()},
      );
    }
    var credit = 0;
    if (active && !same) {
      final remaining = _current.endsAt!.difference(now).inMilliseconds;
      final length = _period(_current.periodMonths).inMilliseconds;
      final previousPrice = _current.package.creditsForPeriod(
        _current.periodMonths,
      );
      credit = previousPrice * remaining.clamp(0, length) ~/ length;
      if (credit > price) credit = price;
    }
    return PlanQuote(
      packageId: packageId,
      mode: !active
          ? PlanChangeMode.newPlan
          : same
          ? PlanChangeMode.renew
          : PlanChangeMode.upgrade,
      price: price,
      credit: credit,
      amount: price - credit,
      periodMonths: periodMonths,
      discountPercent: _businessDiscountPercent,
      endsAt: (same ? _current.endsAt! : now).add(_period(periodMonths)),
      available: _available,
    );
  }

  @override
  Future<PlanQuote> quote(String packageId, {int periodMonths = 1}) async =>
      _quote(packageId, periodMonths, _now());

  @override
  Future<void> subscribe(
    String packageId, {
    int periodMonths = 1,
    bool autoRenew = true,
  }) async {
    final quote = _quote(packageId, periodMonths, _now());
    if (!quote.enough) {
      throw PlanActionException(
        PlanActionException.notEnoughCredits,
        details: {
          'required': quote.amount,
          'available': _available,
          'missing': quote.amount - _available,
        },
      );
    }
    _available -= quote.amount;
    _autoRenew = autoRenew;
    _nextPackageId = _nextPeriodMonths = null;
    _current = CurrentPlan(
      package: _target(packageId),
      endsAt: quote.endsAt,
      periodMonths: periodMonths,
      businessDiscountPercent: _businessDiscountPercent,
    );
  }

  /// Mock: coi như đã nhận chuyển khoản, kích hoạt gói ngay
  @override
  Future<String?> subscribeVnpay(
    String packageId, {
    int periodMonths = 1,
    bool autoRenew = true,
  }) async {
    _available += _quote(packageId, periodMonths, _now()).amount;
    await subscribe(
      packageId,
      periodMonths: periodMonths,
      autoRenew: autoRenew,
    );
    return null;
  }
}
