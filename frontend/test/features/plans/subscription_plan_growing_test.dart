import 'package:flutter_test/flutter_test.dart';
import 'package:restore/core/config/dev_plan_override.dart';
import 'package:restore/data/models/enums/subscription_plan.dart';
import 'package:restore/l10n/app_localizations_vi.dart';
import 'package:restore/features/listings/data/mock_posting_quota_store.dart';
import 'package:restore/features/listings/models/draft_quota.dart';
import 'package:restore/features/partners/utils/seller_session.dart';
import 'package:restore/features/plans/models/plan_package.dart';
import 'package:restore/features/plans/utils/plan_session.dart';

void main() {
  late SubscriptionPlan previousPlan;
  late bool previousPartner;
  late Map<String, int> previousUsage;
  setUp(() {
    previousPlan = DevPlanOverride.plan.value;
    previousPartner = SellerSession.isPartner.value;
    previousUsage = {...MockPostingQuotaStore.used};
  });
  tearDown(() {
    DevPlanOverride.plan.value = previousPlan;
    SellerSession.isPartner.value = previousPartner;
    MockPostingQuotaStore.used
      ..clear()
      ..addAll(previousUsage);
  });

  test('tier GROWING giữ đúng hạng và tên Business', () {
    final plan = SubscriptionPlan.fromTier('GROWING');
    expect(plan, SubscriptionPlan.growing);
    expect(plan.label(AppLocalizationsVi()), 'Growing');
    expect(SubscriptionPlan.personal.label(AppLocalizationsVi()), 'Miễn phí');
    expect(SubscriptionPlan.fromTier(null), SubscriptionPlan.personal);
  });

  test('đổi gói mẫu đi qua đủ bốn hạng Business', () {
    DevPlanOverride.plan.value = SubscriptionPlan.personal;
    DevPlanOverride.next();
    expect(DevPlanOverride.plan.value, SubscriptionPlan.basic);
    DevPlanOverride.next();
    expect(DevPlanOverride.plan.value, SubscriptionPlan.growing);
    DevPlanOverride.next();
    expect(DevPlanOverride.plan.value, SubscriptionPlan.shop);
    DevPlanOverride.next();
    expect(DevPlanOverride.plan.value, SubscriptionPlan.personal);
  });

  test(
    'Growing áp dụng hạn mức, bản nháp và ngày hiển thị theo chính sách',
    () {
      DevPlanOverride.plan.value = SubscriptionPlan.growing;
      final quota = MockPostingQuotaStore.quota();
      expect(quota.tier, 'GROWING');
      expect(quota.quotaMultiplierPercent, 200);
      expect(quota.groupFor('phu-tung-xe', {'part_type': 'car'})?.limit, 50);
      expect(quota.groupFor('xe-dap')?.limit, 10);
      expect(quota.display.displayDays, 66);
      expect(quota.forCategory('vehicles').displayDays, 66);
      expect(quota.forCategory('electronics').displayDays, 66);
      expect(quota.display.extendDiscountPercent, 7);
      // 20.000 xu giảm 7% theo Growing
      expect(quota.forCategory('vehicles').extraCredits, 18600);
      expect(DraftQuota.mockLimitFor(SubscriptionPlan.growing), 20);
    },
  );

  test('phiên Business giữ Growing còn hạn và không đổi trạng thái shop', () {
    const package = PlanPackage(
      id: 'growing',
      tier: 'GROWING',
      name: 'Growing',
      priceCredits: 99,
      priorityLevel: 2,
    );
    SellerSession.isPartner.value = false;
    PlanSession.apply(
      CurrentPlan(
        package: package,
        endsAt: DateTime.now().add(const Duration(days: 1)),
      ),
    );
    expect(DevPlanOverride.plan.value, SubscriptionPlan.growing);
    expect(SellerSession.isPartner.value, isFalse);

    SellerSession.isPartner.value = true;
    PlanSession.apply(
      CurrentPlan(
        package: package,
        endsAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    );
    expect(DevPlanOverride.plan.value, SubscriptionPlan.personal);
    expect(SellerSession.isPartner.value, isTrue);
  });
}
