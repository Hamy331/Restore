// Dữ liệu giả cho test: tách từ lib/features/professional/repositories/professional_repository.dart
import 'package:restore/features/professional/models/professional.dart';
import 'package:restore/features/professional/repositories/professional_repository.dart';

/// Dữ liệu mẫu để xem giao diện; cấu hình có thể thay riêng trong test.
class MockProfessionalRepository implements ProfessionalRepository {
  MockProfessionalRepository({
    ProfessionalSubscription? initial,
    ProfessionalConfig config = const ProfessionalConfig(
      monthlyPrice: 59000,
      minMonths: 1,
      maxMonths: 12,
      businessDiscountPercent: 7,
    ),
    int available = 500000,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       _config = initial?.config ?? config,
       _available = initial?.available ?? available {
    _subscription =
        initial ??
        ProfessionalSubscription(
          termsVersion: professionalTermsVersion,
          config: _config,
          available: _available,
        );
  }

  final DateTime Function() _now;
  final ProfessionalConfig _config;
  late ProfessionalSubscription _subscription;
  int _available;

  @override
  Future<ProfessionalSubscription> load() async {
    final now = _now();
    final paidUntil = _subscription.paidUntil;
    final active = paidUntil?.isAfter(now) ?? false;
    _subscription = ProfessionalSubscription(
      status: active
          ? ProfessionalStatus.active
          : paidUntil != null
          ? ProfessionalStatus.expired
          : ProfessionalStatus.none,
      active: active,
      endsAt: active ? paidUntil : null,
      paidUntil: paidUntil,
      termsVersion: professionalTermsVersion,
      config: _config,
      quote: await quote(_config.minMonths),
      available: _available,
    );
    return _subscription;
  }

  @override
  Future<ProfessionalQuote> quote(int months) async {
    if (!_config.allows(months)) {
      throw ProfessionalActionException(
        ProfessionalActionException.invalidMonths,
        details: {
          'minMonths': _config.minMonths,
          'maxMonths': _config.maxMonths,
        },
      );
    }
    final now = _now();
    final paidUntil = _subscription.paidUntil;
    final start = paidUntil != null && paidUntil.isAfter(now) ? paidUntil : now;
    return ProfessionalQuote(
      months: months,
      amount: _config.monthlyPrice * months,
      startsAt: start,
      endsAt: start.add(Duration(days: months * 30)),
      available: _available,
    );
  }

  @override
  Future<ProfessionalQuote> subscribe(int months, String termsVersion) async {
    if (termsVersion != professionalTermsVersion) {
      throw const ProfessionalActionException(
        ProfessionalActionException.termsNotAccepted,
      );
    }
    final receipt = await quote(months);
    if (!receipt.enough) {
      throw ProfessionalActionException(
        ProfessionalActionException.notEnoughCredits,
        details: {
          'required': receipt.amount,
          'available': _available,
          'missing': receipt.missing,
        },
      );
    }
    _subscription = _subscription.withPayment(receipt, _now());
    _available -= receipt.amount;
    return receipt;
  }
}
