import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/core/config/dev_plan_override.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/data/models/enums/subscription_plan.dart';
import 'package:restore/modules/listings/data/mock_posting_quota_store.dart';
import 'package:restore/modules/listings/data/posting_quota_mock_data.dart';
import 'package:restore/modules/listings/models/listing_draft.dart';
import 'package:restore/modules/listings/models/posting_quota.dart';
import 'package:restore/modules/listings/repositories/listings_repository.dart';
import 'package:restore/modules/listings/repositories/posting_quota_repository.dart';

Map<String, dynamic> groupedFixture() => {
  'tier': 'BASIC',
  'quotaMultiplierPercent': 150,
  'accountType': 'business',
  'wallet': {'available': 125},
  'categories': [
    {
      'categoryId': 'vehicles',
      'used': 100,
      'limit': 55,
      'freeAvailable': false,
      'extraCredits': 19,
      'displayDays': 60,
      'dayPacks': [
        {'days': 30, 'vnd': 15000},
        {'days': 15, 'vnd': 9000},
        {'days': 60, 'vnd': 27000},
      ],
    },
  ],
  'groups': [
    {
      'groupId': 'other-parts',
      'name': 'Phụ tùng xe còn lại',
      'categoryId': 'vehicles',
      'cycleMonths': 3,
      'used': 18,
      'limit': 18,
      'cycleStartsAt': '2026-09-30T17:00:00Z',
      'cycleEndsAt': '2026-12-31T17:00:00Z',
      'extraCredits': 19,
      'members': [
        {'subcategoryId': 'phu-tung-xe'},
      ],
    },
    {
      'groupId': 'car-parts',
      'name': 'Phụ tùng ô tô',
      'categoryId': 'vehicles',
      'cycleMonths': 1,
      'used': 2,
      'limit': 37,
      'cycleStartsAt': '2026-10-31T17:00:00Z',
      'cycleEndsAt': '2026-11-30T17:00:00Z',
      'extraCredits': 19,
      'freeAvailable': true,
      'members': [
        {
          'subcategoryId': 'phu-tung-xe',
          'attributeKey': 'part_type',
          'attributeValue': 'car',
        },
      ],
    },
  ],
};

void main() {
  test('attribute rule wins over an earlier general rule', () {
    final quota = PostingQuota.fromJson(groupedFixture());
    expect(
      quota.groupFor('phu-tung-xe', {'part_type': 'car'})?.groupId,
      'car-parts',
    );
    expect(
      quota.groupFor('phu-tung-xe', {'part_type': 'motorbike'})?.groupId,
      'other-parts',
    );
    expect(quota.groupFor('phu-tung-xe')?.groupId, 'other-parts');
    expect(quota.groupFor('unmapped'), isNull);
    expect(quota.groupFor(null), isNull);
    expect(quota.needsAttributes('phu-tung-xe'), isTrue);
    expect(quota.needsAttributes('phu-tung-xe', {'part_type': 'car'}), isFalse);
    expect(quota.needsAttributes('unmapped'), isFalse);
  });

  test('numeric attribute values match strings, boolean values do not', () {
    final fixture = groupedFixture();
    final groups = fixture['groups'] as List;
    (groups[1] as Map)['members'] = [
      {
        'subcategoryId': 'phu-tung-xe',
        'attributeKey': 'part_type',
        'attributeValue': '42',
      },
    ];
    final quota = PostingQuota.fromJson(fixture);
    expect(
      quota.groupFor('phu-tung-xe', {'part_type': 42})?.groupId,
      'car-parts',
    );
    expect(
      quota.groupFor('phu-tung-xe', {'part_type': 42.0})?.groupId,
      'car-parts',
    );
    expect(
      quota.groupFor('phu-tung-xe', {'part_type': true})?.groupId,
      'other-parts',
    );
  });

  test(
    'selected group overrides aggregate category usage and preserves its prices',
    () {
      final quota = PostingQuota.fromJson(groupedFixture());
      final car = quota.forListing(
        'vehicles',
        subcategoryId: 'phu-tung-xe',
        attributes: {'part_type': 'car'},
      );
      expect(car.isFull, isFalse);
      expect(car.remaining, 35);
      expect(car.groupName, 'Phụ tùng ô tô');
      expect(car.displayDays, 60);
      expect(car.dayPacks.map((pack) => pack.days), [15, 30]);
      expect(car.dayPacks.last.vnd, 15000);
      expect(car.extraCredits, 19);
      final motorbike = quota.forListing(
        'vehicles',
        subcategoryId: 'phu-tung-xe',
        attributes: {'part_type': 'motorbike'},
      );
      expect(motorbike.isFull, isTrue);
      expect(motorbike.cycleMonths, 3);
      expect(quota.groups.first.renewalDate, DateTime.utc(2027, 1, 1));
      expect(quota.groups.last.renewalDate, DateTime.utc(2026, 12, 1));
      expect(quota.quotaMultiplierPercent, 150);
    },
  );

  test(
    'unmapped subcategory is not blocked by the aggregate category quota',
    () {
      final quota = PostingQuota.fromJson(groupedFixture());
      expect(quota.forCategory('vehicles').isFull, isTrue);
      expect(
        quota.forListing('vehicles', subcategoryId: 'unmapped').isFull,
        isFalse,
      );
    },
  );

  test('legacy response still uses its category restriction', () {
    final fixture = groupedFixture()..remove('groups');
    final quota = PostingQuota.fromJson(fixture);
    expect(
      quota.forListing('vehicles', subcategoryId: 'phu-tung-xe').isFull,
      isTrue,
    );
    expect(quota.forListing('vehicles').extraCredits, 19);
  });

  test(
    'missing display prices are not inferred from the extra listing price',
    () {
      final category = CategoryPostingQuota.fromJson({
        'categoryId': 'vehicles',
        'used': 1,
        'limit': 1,
        'extraCredits': 20,
      });
      expect(category.extraCredits, 20);
      expect(category.extendCredits, isNull);
      expect(category.dayPacks, isEmpty);
    },
  );

  test(
    'server conflict refreshes usage, credits and the rule after reassignment',
    () {
      final original = PostingQuota.fromJson(groupedFixture());
      final updated = original.withLimitDetails(
        {
          'categoryId': 'vehicles',
          'groupId': 'new-car-parts',
          'groupName': 'Phụ tùng ô tô mới',
          'used': 5,
          'limit': 5,
          'cycleEndsAt': '2026-12-31T17:00:00Z',
          'extraCredits': 7,
          'available': 3,
        },
        subcategoryId: 'phu-tung-xe',
        attributes: {'part_type': 'car'},
      );
      final selected = updated.forListing(
        'vehicles',
        subcategoryId: 'phu-tung-xe',
        attributes: {'part_type': 'car'},
      );
      expect(selected.groupId, 'new-car-parts');
      expect(selected.isFull, isTrue);
      expect(selected.used, 5);
      expect(selected.extraCredits, 7);
      expect(selected.cycleEndsAt, DateTime.utc(2026, 12, 31, 17));
      expect(updated.walletAvailable, 3);
      expect(
        updated.groupFor('phu-tung-xe', {'part_type': 'motorbike'})?.groupId,
        'other-parts',
      );
      expect(
        original.groupFor('phu-tung-xe', {'part_type': 'car'})?.groupId,
        'car-parts',
      );
      expect(original.walletAvailable, 125);
    },
  );

  test('API repository parses groups from the response envelope', () async {
    final client = ApiClient();
    String? path;
    final interceptor = InterceptorsWrapper(
      onRequest: (request, handler) {
        path = request.path;
        handler.resolve(
          Response(
            requestOptions: request,
            data: <String, dynamic>{'data': groupedFixture()},
            statusCode: 200,
          ),
        );
      },
    );
    client.dio.interceptors.insert(0, interceptor);
    addTearDown(() => client.dio.interceptors.remove(interceptor));
    final quota = await ApiPostingQuotaRepository(apiClient: client).getQuota();
    expect(path, '/listings/posting-quota');
    expect(quota.groups.length, 2);
    expect(quota.groups.last.remaining, 35);
  });

  test('mock periods follow Vietnam month and quarter boundaries', () {
    final now = DateTime.parse('2026-12-31T18:00:00Z');
    expect(PostingQuotaMockData.cycle(now, 1), {
      'cycleStartsAt': '2026-12-31T17:00:00.000Z',
      'cycleEndsAt': '2027-01-31T17:00:00.000Z',
    });
    expect(
      PostingQuotaMockData.cycle(DateTime.parse('2026-11-30T18:00:00Z'), 3),
      {
        'cycleStartsAt': '2026-09-30T17:00:00.000Z',
        'cycleEndsAt': '2026-12-31T17:00:00.000Z',
      },
    );
  });

  group('mock group quotas and publishing', () {
    late Map<String, int> before;
    late SubscriptionPlan beforePlan;
    setUp(() {
      before = {...MockPostingQuotaStore.used};
      beforePlan = DevPlanOverride.plan.value;
      DevPlanOverride.plan.value = SubscriptionPlan.personal;
    });
    tearDown(() {
      MockPostingQuotaStore.used
        ..clear()
        ..addAll(before);
      DevPlanOverride.plan.value = beforePlan;
    });

    test(
      'Basic rounds group limits down and keeps category display prices',
      () async {
        DevPlanOverride.plan.value = SubscriptionPlan.basic;
        final quota = await MockPostingQuotaRepository(
          latency: Duration.zero,
        ).getQuota();
        expect(quota.groupFor('phu-tung-xe', {'part_type': 'car'})?.limit, 37);
        expect(quota.groupFor('xe-dap')?.limit, 7);
        expect(
          quota.groupFor('phu-tung-xe', {'part_type': 'motorbike'})?.limit,
          18,
        );
        expect(quota.forCategory('electronics').dayPacks.last.vnd, 12000);
        expect(quota.forCategory('pets').dayPacks.last.vnd, 6000);
        // Basic giảm 5%: 6.000 → 5.700 xu
        expect(quota.forCategory('pets').dayPacks.last.credits, 5700);
      },
    );

    test(
      'publishing uses the selected group and paid listings consume no free quota',
      () async {
        MockPostingQuotaStore.used['car-parts'] = 24;
        MockPostingQuotaStore.used['other-vehicle-parts'] = 12;
        final repository = MockListingsRepository(latency: Duration.zero);
        const draft = ListingDraft(
          categoryId: 'vehicles',
          subcategoryId: 'phu-tung-xe',
          attributes: {'part_type': 'car'},
        );
        await repository.publish(draft, null);
        expect(MockPostingQuotaStore.used['car-parts'], 25);
        expect(MockPostingQuotaStore.used['other-vehicle-parts'], 12);
        await expectLater(
          repository.publish(draft, null),
          throwsA(
            isA<ListingSaveException>().having(
              (error) => (error.cause as PostingLimitReachedException)
                  .details['groupId'],
              'groupId',
              'car-parts',
            ),
          ),
        );
        await repository.publish(draft, null, payWithCredits: true);
        expect(MockPostingQuotaStore.used['car-parts'], 25);
      },
    );
  });
}
