import 'package:dio/dio.dart';
import 'package:restore/core/config/app_environment.dart';
import 'package:restore/core/network/api_client.dart';

import '../models/professional.dart';

/// Hợp đồng Professional hiện hành khi dùng dữ liệu mẫu (khớp PROFESSIONAL_TERMS_VERSION ở backend)
const professionalTermsVersion = '2026-12-professional';

abstract class ProfessionalRepository {
  factory ProfessionalRepository() => AppEnvironment.useMockData
      ? MockProfessionalRepository()
      : ApiProfessionalRepository();

  Future<ProfessionalSubscription> load();
  Future<ProfessionalQuote> quote(int months);

  /// Đồng ý hợp đồng [termsVersion] và trả trước [months] tháng bằng xu
  Future<ProfessionalQuote> subscribe(int months, String termsVersion);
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
  Future<ProfessionalQuote> subscribe(int months, String termsVersion) =>
      _guard(() async {
        return ProfessionalQuote.fromJson(
          _data(
            await _dio.post<Map<String, dynamic>>(
              '/stores/professional/subscribe',
              data: {'months': months, 'termsVersion': termsVersion},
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
      businessDiscountPercent: 3,
    ),
    int available = 500,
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
      amount: (_config.monthlyPrice * months + 999) ~/ 1000,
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
