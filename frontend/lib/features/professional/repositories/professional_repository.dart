import 'package:dio/dio.dart';
import 'package:restore/core/network/api_client.dart';

import '../models/professional.dart';

/// Hợp đồng Professional hiện hành khi dùng dữ liệu mẫu (khớp PROFESSIONAL_TERMS_VERSION ở backend)
const professionalTermsVersion = '2026-12-professional';

abstract class ProfessionalRepository {
  factory ProfessionalRepository() => ApiProfessionalRepository();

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
