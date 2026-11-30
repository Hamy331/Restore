import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/modules/boost/models/listing_promotion.dart';
import 'package:restore/modules/boost/models/promotion_hub.dart';
import 'package:restore/modules/boost/repositories/promotion_repository.dart';
import 'package:restore/modules/listings/repositories/listings_repository.dart';

ApiPromotionRepository _api(
  void Function(RequestOptions, RequestInterceptorHandler) handle,
) {
  final client = ApiClient();
  final interceptor = InterceptorsWrapper(onRequest: handle);
  client.dio.interceptors.insert(0, interceptor);
  addTearDown(() => client.dio.interceptors.remove(interceptor));
  return ApiPromotionRepository(apiClient: client);
}

void main() {
  for (final days in [1, 3, 7]) {
    test('Bump sends the selected $days-day duration', () async {
      final repository = _api((request, handler) {
        expect(request.path, '/listings/l1/boost');
        expect(request.method, 'POST');
        expect(request.data, {'days': days});
        handler.resolve(
          Response(
            requestOptions: request,
            statusCode: 200,
            data: {
              'data': {'free': false, 'credits': 37, 'freeLeft': 0},
            },
          ),
        );
      });
      expect((await repository.boost('l1', days: days)).credits, 37);
    });
  }

  test('Professional access denial preserves the server explanation', () async {
    final repository = _api((request, handler) {
      handler.reject(
        DioException(
          requestOptions: request,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: request,
            statusCode: 403,
            data: {
              'code': 'PROFESSIONAL_REQUIRED',
              'error': 'Cần Shop Professional đang có hiệu lực.',
            },
          ),
        ),
      );
    });
    await expectLater(
      repository.feature('l1', 'featured-1'),
      throwsA(
        isA<ListingBoostException>()
            .having((e) => e.code, 'code', 'PROFESSIONAL_REQUIRED')
            .having(
              (e) => e.message,
              'message',
              'Cần Shop Professional đang có hiệu lực.',
            ),
      ),
    );
  });

  test('free allowance only applies to the 24-hour Bump API price', () {
    final value = ListingPromotion.fromJson({
      'listingId': 'l1',
      'boost': {
        'freeLeft': 1,
        'credits': 21,
        'options': [
          {'days': 1, 'credits': 21},
          {'days': 3, 'credits': 57},
          {'days': 7, 'credits': 123},
        ],
      },
    });
    expect(value.bumpChoices.map((o) => o.credits), [0, 57, 123]);
    expect(value.featureProfessional, isFalse);
  });

  test('promotion hub reads Professional access from the API', () {
    expect(
      PromotionHub.fromJson({
        'available': 0,
        'professional': true,
      }).professional,
      isTrue,
    );
    expect(PromotionHub.fromJson({'available': 0}).professional, isFalse);
  });

  test('a changed Spotlight price or mode updates the overview', () {
    ListingPromotion overview(FeatureOption option) => ListingPromotion(
      listingId: 'l1',
      title: 'Tủ',
      promotable: true,
      available: 80,
      boostCredits: 9,
      featureProfessional: true,
      featureOptions: [option],
    );
    final start = overview(
      const FeatureOption(
        packageId: 'featured-1',
        durationDays: 1,
        credits: 20,
        kind: 'START',
      ),
    );
    final extension = overview(
      const FeatureOption(
        packageId: 'featured-1',
        durationDays: 1,
        credits: 15,
        kind: 'EXTEND',
      ),
    );
    expect(start, isNot(extension));
  });
}
