import 'package:dio/dio.dart';
import 'package:restore/core/config/app_environment.dart';
import 'package:restore/core/network/api_client.dart';

import '../models/professional_subscription.dart';

abstract class ProfessionalRepository {
  factory ProfessionalRepository() => AppEnvironment.useMockData
      ? MockProfessionalRepository()
      : ApiProfessionalRepository();

  Future<ProfessionalSubscription> load();
  Future<ProfessionalQuote> quote(int months);
  Future<ProfessionalQuote> subscribe(int months);
}

class ApiProfessionalRepository implements ProfessionalRepository {
  ApiProfessionalRepository({ApiClient? apiClient})
    : _dio = (apiClient ?? ApiClient()).dio;

  final Dio _dio;

  Map<String, dynamic> _data(Response<Map<String, dynamic>> response) {
    final data = response.data?['data'];
    if (data is! Map) throw const FormatException('Missing Professional data');
    return Map<String, dynamic>.from(data);
  }

  Future<T> _guard<T>(Future<T> Function() work) async {
    try {
      return await work();
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      final body = error.response?.data;
      if ((status != 400 && status != 409) || body is! Map) rethrow;
      final details = body['details'];
      throw ProfessionalActionException(
        '${body['code']}',
        message: body['error'] as String?,
        details: details is Map ? Map<String, dynamic>.from(details) : const {},
      );
    }
  }

  @override
  Future<ProfessionalSubscription> load() => _guard(() async {
    final subscription = ProfessionalSubscription.fromJson(
      _data(await _dio.get<Map<String, dynamic>>('/stores/professional')),
    );
    if (subscription.config == null || subscription.quote == null) {
      throw const FormatException(
        'Missing Professional configuration or quote',
      );
    }
    return subscription;
  });

  @override
  Future<ProfessionalQuote> quote(int months) => _guard(() async {
    return ProfessionalQuote.fromJson(
      _data(
        await _dio.get<Map<String, dynamic>>(
          '/stores/professional/quote',
          queryParameters: {'months': months},
        ),
      ),
    );
  });

  @override
  Future<ProfessionalQuote> subscribe(int months) => _guard(() async {
    return ProfessionalQuote.fromJson(
      _data(
        await _dio.post<Map<String, dynamic>>(
          '/stores/professional/subscribe',
          data: {'months': months},
        ),
      ),
    );
  });
}

/// Dữ liệu mẫu để xem giao diện; cấu hình có thể thay riêng trong test.
class MockProfessionalRepository implements ProfessionalRepository {
  MockProfessionalRepository({
    ProfessionalSubscription? initial,
    ProfessionalConfig config = const ProfessionalConfig(
      monthlyPrice: 99000,
      minMonths: 3,
      maxMonths: 36,
      trialDays: 30,
      businessDiscountPercent: 3,
    ),
    int available = 500,
    bool shopApproved = true,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       _config = initial?.config ?? config,
       _available = initial?.available ?? available {
    final today = _now();
    _subscription =
        initial ??
        ProfessionalSubscription(
          status: ProfessionalStatus.trial,
          active: shopApproved,
          endsAt: today.add(const Duration(days: 12)),
          trialEndsAt: today.add(const Duration(days: 12)),
          trialUsed: true,
          shopApproved: shopApproved,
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
    final trial = _subscription.trialEndsAt?.isAfter(now) ?? false;
    final paid = _subscription.paidUntil?.isAfter(now) ?? false;
    final ends = [
      if (trial) _subscription.trialEndsAt!,
      if (paid) _subscription.paidUntil!,
    ]..sort();
    _subscription = ProfessionalSubscription(
      status: trial
          ? ProfessionalStatus.trial
          : paid
          ? ProfessionalStatus.paid
          : _subscription.trialUsed || _subscription.paidUntil != null
          ? ProfessionalStatus.expired
          : ProfessionalStatus.none,
      active: (trial || paid) && _subscription.shopApproved,
      endsAt: ends.isEmpty ? null : ends.last,
      trialEndsAt: _subscription.trialEndsAt,
      paidUntil: _subscription.paidUntil,
      trialUsed: _subscription.trialUsed,
      shopApproved: _subscription.shopApproved,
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
    final starts = [
      _now(),
      if (_subscription.trialEndsAt != null) _subscription.trialEndsAt!,
      if (_subscription.paidUntil != null) _subscription.paidUntil!,
    ]..sort();
    return ProfessionalQuote(
      months: months,
      amount: (_config.monthlyPrice * months + 999) ~/ 1000,
      startsAt: starts.last,
      endsAt: starts.last.add(Duration(days: months * 30)),
      available: _available,
    );
  }

  @override
  Future<ProfessionalQuote> subscribe(int months) async {
    if (!_subscription.shopApproved) {
      throw const ProfessionalActionException(
        ProfessionalActionException.shopNotApproved,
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
