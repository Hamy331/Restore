import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/config/dev_plan_override.dart';
import 'package:restore/data/models/enums/subscription_plan.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/modules/plans/models/plan_package.dart';
import 'package:restore/modules/credits/views/credit_topup/credit_topup_view.dart';
import 'package:restore/modules/plans/repositories/plans_repository.dart';
import 'package:restore/modules/plans/views/plans/plans_view.dart';
import 'package:restore/modules/plans/views/plans/widgets/plan_card.dart';

Future<MockPlansRepository> _pumpPlans(
  WidgetTester tester,
  Size size, {
  MockPlansRepository? repository,
  Locale locale = const Locale('vi'),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    DevPlanOverride.plan.value = SubscriptionPlan.personal;
  });
  final source = repository ?? MockPlansRepository();
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => MaterialApp.router(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => PlansView(repository: source),
            ),
            GoRoute(
              path: CreditTopupView.path,
              builder: (_, state) => Scaffold(
                body: Text('topup=${state.uri.queryParameters['need'] ?? ''}'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return source;
}

class _DowngradeQuote extends MockPlansRepository {
  @override
  Future<PlanQuote> quote(String packageId, {int periodMonths = 1}) async {
    throw const PlanActionException(PlanActionException.downgradeNotAllowed);
  }
}

class _CheckoutCreditConflict extends MockPlansRepository {
  @override
  Future<void> subscribe(String packageId, {int periodMonths = 1}) async {
    throw const PlanActionException(
      PlanActionException.notEnoughCredits,
      details: {'missing': 7, 'available': 42},
    );
  }
}

void main() {
  testWidgets('buy a plan with points from the plans page', (tester) async {
    final repository = await _pumpPlans(tester, const Size(1280, 1000));
    expect(find.text('Miễn phí'), findsOneWidget);
    expect(find.text('Basic'), findsOneWidget);
    expect(find.text('Growing'), findsOneWidget);
    expect(find.text('Pro'), findsOneWidget);
    expect(find.text('49'), findsOneWidget);
    expect(find.text('xu / tháng'), findsNWidgets(3));
    expect(find.text('Mua gói'), findsNWidgets(3));

    await tester.tap(find.text('Mua gói').first);
    await tester.pumpAndSettle();
    expect(find.text('Thanh toán 49 xu'), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<String>), findsNothing);

    await tester.tap(find.text('Thanh toán 49 xu'));
    await tester.pumpAndSettle();

    expect((await repository.current()).package.id, 'basic');
    expect(DevPlanOverride.plan.value, SubscriptionPlan.basic);
    expect(find.text('Gia hạn'), findsOneWidget);
    expect(find.text('Nâng cấp'), findsNWidgets(2));
    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop shows four Business plans side by side', (tester) async {
    await _pumpPlans(tester, const Size(1280, 900));
    final cards = find.byType(PlanCard);
    expect(cards, findsNWidgets(4));
    final first = tester.getRect(cards.at(0));
    final second = tester.getRect(cards.at(1));
    final third = tester.getRect(cards.at(2));
    final fourth = tester.getRect(cards.at(3));
    // Cùng hàng, cùng chiều cao, trái sang phải
    expect(second.top, first.top);
    expect(third.top, first.top);
    expect(fourth.top, first.top);
    expect(second.height, first.height);
    expect(third.height, first.height);
    expect(fourth.height, first.height);
    expect(second.left, greaterThan(first.right));
    expect(third.left, greaterThan(second.right));
    expect(fourth.left, greaterThan(third.right));
    // Nút của ba gói trả phí thẳng hàng ở đáy thẻ.
    final buttons = find.text('Mua gói');
    expect(
      tester.getCenter(buttons.at(0)).dy,
      tester.getCenter(buttons.at(1)).dy,
    );
    expect(
      tester.getCenter(buttons.at(1)).dy,
      tester.getCenter(buttons.at(2)).dy,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('year selection carries through the quote and purchase', (
    tester,
  ) async {
    final repository = await _pumpPlans(tester, const Size(1280, 1000));
    await tester.tap(find.text('Năm'));
    await tester.pumpAndSettle();
    expect(find.text('Bằng giá 10 tháng'), findsOneWidget);
    expect(find.text('490'), findsOneWidget);
    expect(find.text('990'), findsOneWidget);
    expect(find.text('1.790'), findsOneWidget);
    await tester.tap(find.text('Mua gói').first);
    await tester.pumpAndSettle();
    expect(find.text('Thanh toán 490 xu'), findsOneWidget);
    expect(find.text('12 tháng · bằng giá 10 tháng'), findsOneWidget);
    await tester.tap(find.text('Thanh toán 490 xu'));
    await tester.pumpAndSettle();
    final current = await repository.current();
    expect(current.package.tier, 'BASIC');
    expect(current.periodMonths, 12);
    expect(current.endsAt!.difference(DateTime.now()).inDays, 364);
    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a downgrade rejected by the server explains why without checkout',
    (tester) async {
      await _pumpPlans(
        tester,
        const Size(1280, 1000),
        repository: _DowngradeQuote(),
      );
      await tester.tap(find.text('Mua gói').first);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Chưa thể hạ gói khi gói cao hơn còn hạn. Bạn có thể chọn gói thấp hơn sau ngày hết hạn.',
        ),
        findsOneWidget,
      );
      expect(find.text('Thanh toán 49 xu'), findsNothing);
      await tester.pump(const Duration(seconds: 5));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'insufficient quote balance opens topup for exactly the missing credits',
    (tester) async {
      final repository = await _pumpPlans(
        tester,
        const Size(1280, 1000),
        repository: MockPlansRepository(available: 10),
      );
      await tester.tap(find.text('Mua gói').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nạp xu'));
      await tester.pumpAndSettle();
      expect(find.text('topup=39'), findsOneWidget);
      expect((await repository.current()).package.isPersonal, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'balance changed at payment uses missing credits from the server',
    (tester) async {
      await _pumpPlans(
        tester,
        const Size(1280, 1000),
        repository: _CheckoutCreditConflict(),
      );
      await tester.tap(find.text('Mua gói').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Thanh toán 49 xu'));
      await tester.pumpAndSettle();
      expect(find.text('topup=7'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'comparison reads configured benefits and prices including free',
    (tester) async {
      const free = PlanPackage(
        id: 'free',
        tier: 'PERSONAL',
        name: 'Miễn phí',
        priceCredits: 0,
        priorityLevel: 0,
        draftLimit: 8,
      );
      const configured = PlanPackage(
        id: 'custom-basic',
        tier: 'BASIC',
        name: 'Basic',
        priceCredits: 77,
        yearlyPriceCredits: 770,
        priorityLevel: 1,
        quotaMultiplierPercent: 175,
        draftLimit: 14,
        freeDaysPercent: 115,
        extraListingDiscountPercent: 11,
        boostDiscountPercent: 12,
        spotlightDiscountPercent: 13,
        extendDiscountPercent: 14,
      );
      await _pumpPlans(
        tester,
        const Size(1280, 1000),
        repository: MockPlansRepository(packages: [configured, free]),
      );
      expect(find.text('77'), findsOneWidget);
      expect(find.text('Giữ 8 tin nháp'), findsOneWidget);
      expect(find.text('Giữ 14 tin nháp'), findsOneWidget);
      expect(find.text('Lượt đăng ×1,75 theo nhóm mặt hàng'), findsOneWidget);
      expect(find.text('Giảm 11% giá đăng thêm tin'), findsOneWidget);
      expect(find.text('Giảm 12% giá Bump'), findsOneWidget);
      expect(find.textContaining('Giảm 13% Spotlight'), findsOneWidget);
      expect(find.text('Thêm 15% ngày hiển thị'), findsOneWidget);
      expect(find.text('Giảm 14% giá gia hạn hiển thị'), findsOneWidget);
      await tester.tap(find.text('Năm'));
      await tester.pumpAndSettle();
      expect(find.text('770'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('active Growing locks Basic and renews in the selected period', (
    tester,
  ) async {
    final seed = MockPlansRepository();
    final growing = (await seed.packages()).firstWhere(
      (p) => p.tier == 'GROWING',
    );
    final repository = MockPlansRepository(
      initialCurrent: CurrentPlan(
        package: growing,
        endsAt: DateTime.now().add(const Duration(days: 10)),
      ),
    );
    await _pumpPlans(tester, const Size(1280, 1000), repository: repository);
    final basic = tester.widget<PlanCard>(
      find.byKey(const ValueKey('business-plan-BASIC')),
    );
    expect(basic.onAction, isNull);
    expect(find.text('Chọn được khi gói hiện tại hết hạn'), findsOneWidget);
    expect(find.text('Gia hạn'), findsOneWidget);
    // Basic thấp hơn gói đang dùng: ghi "Hạ gói", không ghi "Nâng cấp"
    expect(find.text('Hạ gói'), findsOneWidget);
    expect(find.text('Nâng cấp'), findsOneWidget);
    await tester.tap(find.text('Năm'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gia hạn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thanh toán 990 xu'));
    await tester.pumpAndSettle();
    final current = await repository.current();
    expect(current.periodMonths, 12);
    expect(current.endsAt!.difference(DateTime.now()).inDays, 374);
    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
  });

  for (final locale in const [Locale('vi'), Locale('en')]) {
    for (final width in [320.0, 768.0]) {
      testWidgets('Business plans fit ${locale.languageCode} at $width', (
        tester,
      ) async {
        await _pumpPlans(tester, Size(width, 844), locale: locale);
        expect(tester.takeException(), isNull);
        await tester.tap(
          find.text(locale.languageCode == 'vi' ? 'Năm' : 'Year'),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('business-plan-PRO')),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
