import 'package:restore/core/config/dev_plan_override.dart';
import 'package:restore/data/models/enums/subscription_plan.dart';

import 'package:restore/features/listings/models/display_pricing.dart';
import 'package:restore/features/listings/models/posting_quota.dart';
import 'posting_quota_mock_data.dart';

/// Lượt đã gửi đăng theo nhóm trong kỳ của dữ liệu mẫu.
/// Ẩn hoặc bán tin không trả lượt; tin trả xu không gọi recordPublished.
class MockPostingQuotaStore {
  MockPostingQuotaStore._();

  static final Map<String, int> used = {
    for (final group in PostingQuotaMockData.groups)
      group['groupId'] as String: group['used'] as int,
  };
  static final Map<String, String> _cycleStarts = {
    for (final group in PostingQuotaMockData.groups)
      group['groupId'] as String: PostingQuotaMockData.cycle(
        DateTime.now(),
        group['cycleMonths'] as int,
      )['cycleStartsAt']!,
  };

  static int _discount(int credits, int discount) =>
      (credits * (100 - discount) + 99) ~/ 100;

  static PostingQuota quota({DateTime? now}) {
    final current = now ?? DateTime.now();
    final plan = DevPlanOverride.plan.value;
    final multiplier = switch (plan) {
      SubscriptionPlan.personal => 100,
      SubscriptionPlan.basic => 150,
      SubscriptionPlan.growing => 200,
      SubscriptionPlan.shop => 300,
    };
    final discount = switch (plan) {
      SubscriptionPlan.personal => 0,
      SubscriptionPlan.basic => 5,
      SubscriptionPlan.growing => 7,
      SubscriptionPlan.shop => 10,
    };
    final display = DisplayPricing(
      displayDays: switch (plan) {
        SubscriptionPlan.growing => 66,
        SubscriptionPlan.shop => 72,
        _ => 60,
      },
      extendDiscountPercent: discount,
    );
    final seed = PostingQuotaMockData.quota;
    final groups = [
      for (final raw in seed['groups'] as List)
        Map<String, dynamic>.from(raw as Map),
    ];
    for (final group in groups) {
      final id = group['groupId'] as String;
      final cycle = PostingQuotaMockData.cycle(
        current,
        group['cycleMonths'] as int,
      );
      if (_cycleStarts[id] != cycle['cycleStartsAt']) {
        used[id] = 0;
        _cycleStarts[id] = cycle['cycleStartsAt']!;
      }
      group.addAll(cycle);
      group['used'] = used[id] ?? 0;
      group['limit'] = (group['baseLimit'] as int) * multiplier ~/ 100;
      group['freeAvailable'] = (group['used'] as int) < (group['limit'] as int);
      group['extraCredits'] = _discount(group['extraCredits'] as int, discount);
    }
    return PostingQuota.fromJson({
      ...seed,
      'tier': plan.tier,
      'accountType': plan == SubscriptionPlan.personal
          ? 'personal'
          : 'business',
      'quotaMultiplierPercent': multiplier,
      'defaultLimit': groups.first['limit'],
      'total': {
        'used': groups.fold<int>(
          0,
          (sum, group) => sum + (group['used'] as int),
        ),
        'limit': groups.fold<int>(
          0,
          (sum, group) => sum + (group['limit'] as int),
        ),
      },
      'boost': {'freePerMonth': 0, 'freeLeft': 0, 'discountPercent': discount},
      'display': {
        ...Map<String, dynamic>.from(seed['display'] as Map),
        'displayDays': display.displayDays,
        'packs': _packs((seed['display'] as Map)['packs'] as List, discount),
        'extendDiscountPercent': display.extendDiscountPercent,
      },
      'categories': [
        for (final raw in seed['categories'] as List)
          _category(
            Map<String, dynamic>.from(raw as Map),
            groups,
            display,
            discount,
          ),
      ],
      'groups': groups,
    });
  }

  static Map<String, dynamic> _category(
    Map<String, dynamic> category,
    List<Map<String, dynamic>> groups,
    DisplayPricing display,
    int discount,
  ) {
    final groupIds = category['groupIds'] as List;
    final selected = groups.where(
      (group) => groupIds.contains(group['groupId']),
    );
    return {
      ...category,
      'used': selected.fold<int>(
        0,
        (sum, group) => sum + (group['used'] as int),
      ),
      'limit': selected.fold<int>(
        0,
        (sum, group) => sum + (group['limit'] as int),
      ),
      'freeAvailable': selected.any((group) => group['freeAvailable'] == true),
      'displayDays': display.displayDays,
      'dayPacks': _packs(category['dayPacks'] as List, discount),
      'extraCredits': _discount(category['extraCredits'] as int, discount),
      'boostCredits': _discount(category['boostCredits'] as int, discount),
      'extendCredits': _discount(category['extendCredits'] as int, discount),
    };
  }

  /// Mốc gia hạn 15 / 30 ngày, giá xu giảm theo gói
  static List<Map<String, dynamic>> _packs(List packs, int discount) => [
    for (final raw in packs)
      {
        ...Map<String, dynamic>.from(raw as Map),
        'discountPercent': discount,
        'credits': _discount(raw['vnd'] as int, discount),
      },
  ];

  static void recordPublished(
    String categoryId, {
    String? subcategoryId,
    Map<String, dynamic> attributes = const {},
  }) {
    final group = quota().groupFor(subcategoryId, attributes);
    if (group == null) return;
    used[group.groupId] = (used[group.groupId] ?? 0) + 1;
  }
}
