import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/modules/plans/models/plan_package.dart';
import 'package:restore/modules/plans/repositories/plans_repository.dart';

const _free = PlanPackage(
  id: 'free',
  tier: 'PERSONAL',
  name: 'Miễn phí',
  priceCredits: 0,
  priorityLevel: 0,
  draftLimit: 4,
);
const _basic = PlanPackage(
  id: 'basic',
  tier: 'BASIC',
  name: 'Basic',
  priceCredits: 60,
  yearlyPriceCredits: 600,
  priorityLevel: 1,
);
const _growing = PlanPackage(
  id: 'growing',
  tier: 'GROWING',
  name: 'Growing',
  priceCredits: 120,
  yearlyPriceCredits: 1200,
  priorityLevel: 2,
);
const _pro = PlanPackage(
  id: 'pro',
  tier: 'PRO',
  name: 'Pro',
  priceCredits: 200,
  yearlyPriceCredits: 2000,
  priorityLevel: 3,
);
const _packages = [_free, _basic, _growing, _pro];
final _now = DateTime.utc(2026, 11, 29, 7);

Map<String, dynamic> _packageJson() => {
  'id': 'custom-growing',
  'tier': 'GROWING',
  'name': 'Growing cấu hình',
  'priceCredits': 121,
  'yearlyPriceCredits': 1111,
  'priorityLevel': 2,
  'quotaMultiplierPercent': 210,
  'freeDaysPercent': 115,
  'draftLimit': 22,
  'extraListingDiscountPercent': 6,
  'boostDiscountPercent': 8,
  'spotlightDiscountPercent': 9,
  'extendDiscountPercent': 4,
};

Map<String, dynamic> _quoteJson({int periodMonths = 1}) => {
  'packageId': 'custom-growing',
  'mode': 'UPGRADE',
  'price': 1078,
  'credit': 41,
  'amount': 1037,
  'periodMonths': periodMonths,
  'discountPercent': 3,
  'endsAt': '2027-11-29T07:00:00Z',
  'available': 1200,
};

ApiPlansRepository _api(
  void Function(RequestOptions, RequestInterceptorHandler) onRequest,
) {
  final client = ApiClient();
  final interceptor = InterceptorsWrapper(onRequest: onRequest);
  client.dio.interceptors.insert(0, interceptor);
  addTearDown(() => client.dio.interceptors.remove(interceptor));
  return ApiPlansRepository(apiClient: client);
}

void main() {
  test(
    'packages request includes the configured free plan and parses all policy fields',
    () async {
      RequestOptions? sent;
      final repository = _api((request, handler) {
        sent = request;
        handler.resolve(
          Response(
            requestOptions: request,
            statusCode: 200,
            data: <String, dynamic>{
              'data': [
                {
                  'id': 'free',
                  'tier': 'PERSONAL',
                  'priceCredits': 0,
                  'yearlyPriceCredits': 0,
                  'draftLimit': 4,
                },
                _packageJson(),
              ],
            },
          ),
        );
      });
      final packages = await repository.packages();
      expect(sent?.path, '/stores/packages');
      expect(sent?.queryParameters, {'includeFree': true});
      expect(packages.first.draftLimit, 4);
      final growing = packages.last;
      expect(growing.plan.tier, 'GROWING');
      expect(growing.creditsForPeriod(1), 121);
      expect(growing.creditsForPeriod(12), 1111);
      expect(growing.quotaMultiplierPercent, 210);
      expect(growing.freeDaysPercent, 115);
      expect(growing.draftLimit, 22);
      expect(growing.extraListingDiscountPercent, 6);
      expect(growing.boostDiscountPercent, 8);
      expect(growing.spotlightDiscountPercent, 9);
      expect(growing.extendDiscountPercent, 4);
    },
  );

  test('year price is unavailable when the server does not supply it', () {
    final package = PlanPackage.fromJson({
      'id': 'basic',
      'tier': 'BASIC',
      'priceCredits': 88,
    });
    expect(package.priceCredits, 88);
    expect(package.yearlyPriceCredits, 0);
    expect(package.periodMonths, 1);
  });

  test(
    'current plan reads its billing period and Professional discount',
    () async {
      final repository = _api((request, handler) {
        expect(request.path, '/stores/me');
        handler.resolve(
          Response(
            requestOptions: request,
            statusCode: 200,
            data: <String, dynamic>{
              'data': {
                'package': _packageJson(),
                'periodMonths': 12,
                'businessDiscountPercent': 3,
                'endsAt': '2027-11-29T07:00:00Z',
                'category': {'id': 'legacy-category'},
              },
            },
          ),
        );
      });
      final current = await repository.current();
      expect(current.periodMonths, 12);
      expect(current.businessDiscountPercent, 3);
      expect(current.isActiveAt(_now), isTrue);
      expect(current.package.id, 'custom-growing');
    },
  );

  test(
    'monthly and yearly quotes forward the requested period and keep server amounts',
    () async {
      final requests = <RequestOptions>[];
      final repository = _api((request, handler) {
        requests.add(request);
        handler.resolve(
          Response(
            requestOptions: request,
            statusCode: 200,
            data: <String, dynamic>{
              'data': _quoteJson(
                periodMonths: request.queryParameters['periodMonths'] as int,
              ),
            },
          ),
        );
      });
      final monthly = await repository.quote('custom-growing');
      final yearly = await repository.quote('custom-growing', periodMonths: 12);
      expect(requests.first.queryParameters, {
        'packageId': 'custom-growing',
        'periodMonths': 1,
      });
      expect(requests.last.queryParameters, {
        'packageId': 'custom-growing',
        'periodMonths': 12,
      });
      expect(yearly.periodMonths, 12);
      expect(monthly.periodMonths, 1);
      expect(yearly.discountPercent, 3);
      expect(yearly.mode, PlanChangeMode.upgrade);
      expect(yearly.credit, 41);
      expect(yearly.amount, 1037);
      expect(yearly.enough, isTrue);
    },
  );

  test(
    'subscribe sends only packageId and periodMonths, without category',
    () async {
      final requests = <RequestOptions>[];
      final repository = _api((request, handler) {
        requests.add(request);
        handler.resolve(Response(requestOptions: request, statusCode: 200));
      });
      await repository.subscribe('custom-growing', periodMonths: 12);
      await repository.subscribe('custom-growing');
      expect(requests.first.path, '/stores/subscribe');
      expect(requests.first.method, 'POST');
      expect(requests.first.data, {
        'packageId': 'custom-growing',
        'periodMonths': 12,
      });
      expect(requests.last.data, {
        'packageId': 'custom-growing',
        'periodMonths': 1,
      });
    },
  );

  test(
    '409 downgrade and insufficient wallet errors retain their code and details',
    () async {
      final repository = _api((request, handler) {
        final quoting = request.method == 'GET';
        final data = <String, dynamic>{
          'code': quoting
              ? 'STORE_DOWNGRADE_NOT_ALLOWED'
              : 'NOT_ENOUGH_CREDITS',
          'error': quoting ? 'Gói hiện tại còn hạn.' : 'Không đủ xu.',
          'details': quoting
              ? {'endsAt': '2027-01-01T00:00:00Z'}
              : {'required': 1037, 'available': 1000, 'missing': 37},
        };
        handler.reject(
          DioException(
            requestOptions: request,
            response: Response(
              requestOptions: request,
              statusCode: 409,
              data: data,
            ),
            type: DioExceptionType.badResponse,
          ),
        );
      });
      await expectLater(
        repository.quote('basic'),
        throwsA(
          isA<PlanActionException>()
              .having(
                (error) => error.code,
                'code',
                PlanActionException.downgradeNotAllowed,
              )
              .having(
                (error) => error.details['endsAt'],
                'endsAt',
                '2027-01-01T00:00:00Z',
              ),
        ),
      );
      await expectLater(
        repository.subscribe('pro', periodMonths: 12),
        throwsA(
          isA<PlanActionException>()
              .having(
                (error) => error.code,
                'code',
                PlanActionException.notEnoughCredits,
              )
              .having((error) => error.details['missing'], 'missing', 37)
              .having((error) => error.message, 'message', 'Không đủ xu.'),
        ),
      );
    },
  );

  group('mock follows the Business billing rules', () {
    MockPlansRepository repository({
      CurrentPlan? current,
      int available = 5000,
      int businessDiscountPercent = 0,
    }) => MockPlansRepository(
      packages: _packages,
      initialCurrent: current,
      available: available,
      businessDiscountPercent: businessDiscountPercent,
      now: () => _now,
    );

    test(
      'contains all four tiers and uses configurable monthly and yearly prices',
      () async {
        final repo = repository();
        expect((await repo.packages()).map((package) => package.tier), [
          'PERSONAL',
          'BASIC',
          'GROWING',
          'PRO',
        ]);
        expect((await repo.current()).package.draftLimit, 4);
        expect((await repo.quote('basic')).amount, 60);
        final yearly = await repo.quote('basic', periodMonths: 12);
        expect(yearly.amount, 600);
        expect(yearly.mode, PlanChangeMode.newPlan);
        expect(yearly.endsAt.difference(_now), const Duration(days: 365));
      },
    );

    test(
      'same-plan renewal appends the selected period to the existing expiry',
      () async {
        final expires = _now.add(const Duration(days: 10));
        final repo = repository(
          current: CurrentPlan(
            package: _basic,
            periodMonths: 1,
            endsAt: expires,
          ),
        );
        final yearly = await repo.quote('basic', periodMonths: 12);
        expect(yearly.mode, PlanChangeMode.renew);
        expect(yearly.credit, 0);
        expect(yearly.endsAt, expires.add(const Duration(days: 365)));
        await repo.subscribe('basic', periodMonths: 12);
        expect((await repo.current()).periodMonths, 12);
        expect((await repo.quote('pro')).available, 4400);
      },
    );

    test(
      'upgrade credits the old monthly period and starts a fresh period today',
      () async {
        final repo = repository(
          current: CurrentPlan(
            package: _basic,
            endsAt: _now.add(const Duration(days: 15)),
          ),
        );
        final quote = await repo.quote('growing');
        expect(quote.mode, PlanChangeMode.upgrade);
        expect(quote.credit, 30);
        expect(quote.amount, 90);
        expect(quote.endsAt, _now.add(const Duration(days: 30)));
      },
    );

    test(
      'yearly upgrade prorates against 365 days rather than a monthly period',
      () async {
        final repo = repository(
          current: CurrentPlan(
            package: _basic,
            periodMonths: 12,
            endsAt: _now.add(const Duration(days: 182, hours: 12)),
          ),
        );
        final quote = await repo.quote('growing', periodMonths: 12);
        expect(quote.credit, 300);
        expect(quote.amount, 900);
        expect(quote.endsAt, _now.add(const Duration(days: 365)));
      },
    );

    test(
      'Professional discount is shown in quotes and charged before subtracting credit',
      () async {
        final repo = repository(
          current: CurrentPlan(
            package: _basic,
            endsAt: _now.add(const Duration(days: 15)),
          ),
          businessDiscountPercent: 3,
        );
        expect((await repo.current()).businessDiscountPercent, 3);
        final quote = await repo.quote('growing');
        expect(quote.discountPercent, 3);
        expect(quote.price, 117);
        expect(quote.credit, 30);
        expect(quote.amount, 87);
        await repo.subscribe('growing');
        expect((await repo.quote('pro')).available, 4913);
      },
    );

    test(
      'active downgrade fails, while an expired plan starts a new period',
      () async {
        final active = repository(
          current: CurrentPlan(
            package: _pro,
            endsAt: _now.add(const Duration(days: 1)),
          ),
        );
        await expectLater(
          active.quote('basic'),
          throwsA(
            isA<PlanActionException>().having(
              (error) => error.code,
              'code',
              PlanActionException.downgradeNotAllowed,
            ),
          ),
        );
        final expired = repository(
          current: CurrentPlan(package: _pro, endsAt: _now),
        );
        expect((await expired.current()).package.isPersonal, isTrue);
        final quote = await expired.quote('basic');
        expect(quote.mode, PlanChangeMode.newPlan);
        expect(quote.credit, 0);
        expect(quote.amount, 60);
      },
    );

    test('insufficient wallet leaves the existing plan intact', () async {
      final repo = repository(available: 59);
      await expectLater(
        repo.subscribe('basic'),
        throwsA(
          isA<PlanActionException>()
              .having(
                (error) => error.code,
                'code',
                PlanActionException.notEnoughCredits,
              )
              .having((error) => error.details['missing'], 'missing', 1),
        ),
      );
      expect((await repo.current()).package.isPersonal, isTrue);
      expect((await repo.quote('basic')).available, 59);
    });
  });
}
