import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/modules/my_shop/models/professional_subscription.dart';
import 'package:restore/modules/my_shop/repositories/professional_repository.dart';

final _now = DateTime.utc(2026, 11, 29, 7);
const _config = ProfessionalConfig(
  monthlyPrice: 12345,
  minMonths: 2,
  maxMonths: 8,
  trialDays: 21,
  businessDiscountPercent: 4,
);

Map<String, dynamic> _quoteJson(int months) => {
  'months': months,
  'amount': 77,
  'startsAt': '2026-12-10T07:00:00Z',
  'endsAt': '2027-02-08T07:00:00Z',
};

Map<String, dynamic> _subscriptionJson() => {
  'status': 'TRIAL',
  'active': true,
  'shopApproved': true,
  'trialUsed': true,
  'trialEndsAt': '2026-12-10T07:00:00Z',
  'paidUntil': '2027-02-08T07:00:00Z',
  'endsAt': '2027-02-08T07:00:00Z',
  'available': 91,
  'config': {
    'monthlyPrice': 12345,
    'minMonths': 2,
    'maxMonths': 8,
    'trialDays': 21,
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
  test(
    'nhãn chuyển sang trả phí tại hạn thử và hết hạn đúng mốc, không tự cấp quyền',
    () {
      final trialEnd = _now.add(const Duration(days: 1));
      final paidEnd = trialEnd.add(const Duration(days: 60));
      final access = ProfessionalAccess(
        status: ProfessionalStatus.trial,
        active: true,
        trialEndsAt: trialEnd,
        paidUntil: paidEnd,
        endsAt: paidEnd,
      );
      expect(
        access.statusAt(trialEnd.subtract(const Duration(milliseconds: 1))),
        ProfessionalStatus.trial,
      );
      expect(access.statusAt(trialEnd), ProfessionalStatus.paid);
      expect(access.statusAt(paidEnd), ProfessionalStatus.expired);
      final revoked = ProfessionalAccess(
        status: ProfessionalStatus.trial,
        trialEndsAt: trialEnd,
        paidUntil: paidEnd,
        endsAt: paidEnd,
      );
      expect(revoked.activeAt(_now), isFalse);
      expect(revoked.statusAt(_now), ProfessionalStatus.expired);
    },
  );

  test('trạng thái thử vẫn dùng hạn thử khi đã trả trước tới ngày xa hơn', () {
    final data = ProfessionalSubscription.fromJson(_subscriptionJson());
    expect(data.status, ProfessionalStatus.trial);
    expect(data.activeAt(_now), isTrue);
    expect(data.trialDaysLeftAt(_now), 11);
    expect(data.activeAt(DateTime.utc(2027, 3)), isFalse);
    final summary = ProfessionalAccess.fromJson(_subscriptionJson());
    expect(summary.trialDaysLeftAt(_now), 11);
    expect(summary.paidUntil, DateTime.utc(2027, 2, 8, 7));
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
      final receipt = await repository.subscribe(5);
      expect(requests.first.path, '/stores/professional/quote');
      expect(requests.first.queryParameters, {'months': 5});
      expect(requests.last.path, '/stores/professional/subscribe');
      expect(requests.last.method, 'POST');
      expect(requests.last.data, {'months': 5});
      expect(quote.amount, 77);
      expect(quote.missing, 56);
      expect(receipt.months, 5);
      expect(receipt.endsAt, DateTime.utc(2027, 2, 8, 7));
    },
  );

  for (final entry in {
    ProfessionalActionException.notEnoughCredits: 409,
    ProfessionalActionException.shopNotApproved: 409,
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
        repository.subscribe(2),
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

  test(
    'mock nối kỳ sau dùng thử và hạn trả phí, làm tròn tổng giá đồng',
    () async {
      final trialEnd = _now.add(const Duration(days: 11));
      final repository = MockProfessionalRepository(
        initial: ProfessionalSubscription(
          status: ProfessionalStatus.trial,
          active: true,
          endsAt: trialEnd,
          trialEndsAt: trialEnd,
          trialUsed: true,
          shopApproved: true,
          config: _config,
          available: 100,
        ),
        now: () => _now,
      );
      final quote = await repository.quote(2);
      expect(quote.amount, 25);
      expect(quote.startsAt, trialEnd);
      final first = await repository.subscribe(2);
      final status = await repository.load();
      expect(status.status, ProfessionalStatus.trial);
      expect(status.trialEndsAt, trialEnd);
      expect(status.paidUntil, first.endsAt);
      expect(status.available, 75);
      expect((await repository.quote(3)).startsAt, first.endsAt);
      await expectLater(
        repository.quote(1),
        throwsA(isA<ProfessionalActionException>()),
      );
    },
  );

  test('mock chặn shop chưa duyệt và báo đúng xu thiếu', () async {
    final unapproved = MockProfessionalRepository(
      config: _config,
      shopApproved: false,
      now: () => _now,
    );
    await expectLater(
      unapproved.subscribe(2),
      throwsA(
        isA<ProfessionalActionException>().having(
          (error) => error.code,
          'code',
          ProfessionalActionException.shopNotApproved,
        ),
      ),
    );
    final insufficient = MockProfessionalRepository(
      config: _config,
      available: 7,
      now: () => _now,
    );
    await expectLater(
      insufficient.subscribe(2),
      throwsA(
        isA<ProfessionalActionException>().having(
          (error) => error.details['missing'],
          'missing',
          18,
        ),
      ),
    );
  });
}
