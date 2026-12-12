import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/features/professional/models/professional.dart';
import 'package:restore/features/professional/repositories/professional_repository.dart';
import '../../fakes/professional/mock_professional_repository.dart';

final _now = DateTime.utc(2026, 11, 29, 7);
const _config = ProfessionalConfig(
  monthlyPrice: 12345,
  minMonths: 2,
  maxMonths: 8,

  businessDiscountPercent: 4,
);

Map<String, dynamic> _quoteJson(int months) => {
  'months': months,
  'amount': 77,
  'startsAt': '2026-12-10T07:00:00Z',
  'endsAt': '2027-02-08T07:00:00Z',
};

Map<String, dynamic> _subscriptionJson() => {
  'status': 'ACTIVE',
  'active': true,

  'paidUntil': '2027-02-08T07:00:00Z',
  'endsAt': '2027-02-08T07:00:00Z',
  'available': 91,
  'config': {
    'monthlyPrice': 12345,
    'minMonths': 2,
    'maxMonths': 8,

    'businessDiscountPercent': 4,
  },
  'quote': _quoteJson(2),
};

ApiProfessionalRepository _api(
  void Function(RequestOptions, RequestInterceptorHandler) handle,
) {
  final client = ApiClient();
  final interceptor = InterceptorsWrapper(onRequest: handle);
  client.dio.interceptors.insert(0, interceptor);
  addTearDown(() => client.dio.interceptors.remove(interceptor));
  return ApiProfessionalRepository(apiClient: client);
}

void main() {
  test('paid access expires at its end time', () {
    final data = ProfessionalSubscription.fromJson(_subscriptionJson());
    expect(data.activeAt(_now), isTrue);
    expect(data.statusAt(data.endsAt!), ProfessionalStatus.expired);
  });

  test('load đọc cấu hình và giữ báo giá, số dư server trả', () async {
    final repository = _api((request, handler) {
      expect(request.path, '/stores/professional');
      expect(request.method, 'GET');
      handler.resolve(
        Response(
          requestOptions: request,
          data: <String, dynamic>{'data': _subscriptionJson()},
        ),
      );
    });
    final data = await repository.load();
    expect(data.config, _config);
    expect(data.quote?.months, 2);
    expect(data.quote?.amount, 77);
    expect(data.quote?.available, 91);
    expect(data.quote?.enough, isTrue);
  });

  test(
    'báo giá chuyển số tháng, mua chỉ gửi months và đọc biên nhận',
    () async {
      final requests = <RequestOptions>[];
      final repository = _api((request, handler) {
        requests.add(request);
        handler.resolve(
          Response(
            requestOptions: request,
            data: <String, dynamic>{
              'data': {
                ..._quoteJson(5),
                if (request.method == 'GET') 'available': 21,
              },
            },
          ),
        );
      });
      final quote = await repository.quote(5);
      final receipt = await repository.subscribe(5, professionalTermsVersion);
      expect(requests.first.path, '/stores/professional/quote');
      expect(requests.first.queryParameters, {'months': 5});
      expect(requests.last.path, '/stores/professional/subscribe');
      expect(requests.last.method, 'POST');
      expect(requests.last.data, {
        'months': 5,
        'termsVersion': professionalTermsVersion,
      });
      expect(quote.amount, 77);
      expect(quote.missing, 56);
      expect(receipt.months, 5);
      expect(receipt.endsAt, DateTime.utc(2027, 2, 8, 7));
    },
  );

  for (final entry in {
    ProfessionalActionException.notEnoughCredits: 409,
    ProfessionalActionException.termsNotAccepted: 409,
    ProfessionalActionException.invalidMonths: 400,
  }.entries) {
    test('giữ mã và chi tiết lỗi ${entry.key}', () async {
      final repository = _api((request, handler) {
        handler.reject(
          DioException(
            requestOptions: request,
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: request,
              statusCode: entry.value,
              data: {
                'code': entry.key,
                'error': 'Yêu cầu chưa hợp lệ.',
                'details': {'missing': 12, 'minMonths': 4, 'maxMonths': 8},
              },
            ),
          ),
        );
      });
      await expectLater(
        repository.subscribe(2, professionalTermsVersion),
        throwsA(
          isA<ProfessionalActionException>()
              .having((error) => error.code, 'code', entry.key)
              .having((error) => error.details['missing'], 'missing', 12)
              .having(
                (error) => error.message,
                'message',
                'Yêu cầu chưa hợp lệ.',
              ),
        ),
      );
    });
  }

  test('thiếu cấu hình không tự dùng giá hoặc số tháng viết cứng', () async {
    final repository = _api((request, handler) {
      handler.resolve(
        Response(
          requestOptions: request,
          data: <String, dynamic>{
            'data': {'status': 'NONE', 'available': 99},
          },
        ),
      );
    });
    await expectLater(repository.load(), throwsFormatException);
  });

  test('purchase starts immediately and renewal extends paid access', () async {
    final repo = MockProfessionalRepository(
      config: _config,
      available: 100000,
      now: () => _now,
    );
    await expectLater(
      repo.subscribe(2, ''),
      throwsA(isA<ProfessionalActionException>()),
    );
    final first = await repo.subscribe(2, professionalTermsVersion);
    expect(first.startsAt, _now);
    expect(first.amount, 24690);
    final next = await repo.subscribe(2, professionalTermsVersion);
    expect(next.startsAt, first.endsAt);
    final current = await repo.load();
    expect(current.status, ProfessionalStatus.active);
    expect(current.available, 50620);
  });
}
