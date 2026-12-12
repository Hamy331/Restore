import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/config/dev_plan_override.dart';
import 'package:restore/data/models/enums/subscription_plan.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/plans/models/plan_package.dart';
import 'package:restore/features/credits/views/credit_topup/credit_topup_view.dart';
import 'package:restore/features/plans/repositories/plans_repository.dart';
import 'package:restore/features/plans/views/plans/plans_view.dart';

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
                body: Text(
                  state.uri.queryParameters['order'] != null
                      ? 'order=${state.uri.queryParameters['order']}'
                            ' pay=${state.uri.queryParameters['pay']}'
                      : 'topup=${state.uri.queryParameters['need'] ?? ''}',
                ),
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
  Future<void> subscribe(
    String packageId, {
    int periodMonths = 1,
    bool autoRenew = true,
  }) async {
    throw const PlanActionException(
      PlanActionException.notEnoughCredits,
      details: {'missing': 7000, 'available': 42000},
    );
  }
}

/// Trả qua VNPAY: ghi lại yêu cầu, trả về mã đơn để mở màn thanh toán
class _VnpayPlans extends MockPlansRepository {
  _VnpayPlans() : super(available: 10000);
  final requests = <(String, int, bool)>[];

  @override
  Future<String?> subscribeVnpay(
    String packageId, {
    int periodMonths = 1,
    bool autoRenew = true,
  }) async {
    requests.add((packageId, periodMonths, autoRenew));
    return 'order-1';
  }
}

void main() {
  testWidgets('buy a plan with points from the plans page', (tester) async {
    final repository = await _pumpPlans(tester, const Size(1280, 1000));
    expect(find.text('Miễn phí'), findsOneWidget);
    expect(find.text('Basic'), findsOneWidget);
    expect(find.text('Growing'), findsOneWidget);
    expect(find.text('Pro'), findsOneWidget);
    expect(find.text('49.000'), findsOneWidget);
    expect(find.text('xu / tháng'), findsNWidgets(4));
    expect(find.text('Mua gói'), findsNWidgets(3));

    await tester.tap(find.text('Mua gói').first);
    await tester.pumpAndSettle();
    expect(find.text('Thanh toán 49.000 xu'), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<String>), findsNothing);

    await tester.tap(find.text('Thanh toán 49.000 xu'));
    await tester.pumpAndSettle();

    expect((await repository.current()).package.id, 'basic');
    expect(DevPlanOverride.plan.value, SubscriptionPlan.basic);
    expect(find.text('Gia hạn'), findsOneWidget);
    expect(find.text('Nâng cấp'), findsNWidgets(2));
    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('three paid Business plans are columns of one comparison table', (
    tester,
  ) async {
    await _pumpPlans(tester, const Size(1280, 900));
    final first = tester.getRect(
      find.byKey(const ValueKey('business-plan-BASIC')),
    );
    final second = tester.getRect(
      find.byKey(const ValueKey('business-plan-GROWING')),
    );
    final third = tester.getRect(
      find.byKey(const ValueKey('business-plan-PRO')),
    );
    // Cột Miễn phí đứng đầu để đối chiếu, giá 0 và không có nút
    final free = tester.getRect(
      find.byKey(const ValueKey('business-plan-PERSONAL')),
    );
    expect(free.top, first.top);
    expect(first.left, greaterThanOrEqualTo(free.right));
    expect(find.text('Miễn phí'), findsOneWidget);
    // Cùng hàng tiêu đề, trái sang phải, cột rộng bằng nhau
    expect(second.top, first.top);
    expect(third.top, first.top);
    expect(second.width, moreOrLessEquals(first.width));
    expect(second.left, greaterThanOrEqualTo(first.right));
    expect(third.left, greaterThanOrEqualTo(second.right));
    expect(find.text('Giá theo tháng'), findsOneWidget);
    // Chưa có gói nào: không tô cột đang dùng
    expect(find.byKey(const ValueKey('business-plan-current')), findsNothing);
    // Nút của ba gói nằm cùng hàng giá ở cuối bảng.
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
    expect(find.text('490.000'), findsOneWidget);
    expect(find.text('990.000'), findsOneWidget);
    expect(find.text('1.790.000'), findsOneWidget);
    await tester.tap(find.text('Mua gói').first);
    await tester.pumpAndSettle();
    expect(find.text('Thanh toán 490.000 xu'), findsOneWidget);
    expect(find.text('12 tháng · bằng giá 10 tháng'), findsOneWidget);
    await tester.tap(find.text('Thanh toán 490.000 xu'));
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
      expect(find.text('Thanh toán 49.000 xu'), findsNothing);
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
        repository: MockPlansRepository(available: 10000),
      );
      await tester.tap(find.text('Mua gói').first);
      await tester.pumpAndSettle();
      // Thiếu xu thì mặc định chọn VNPAY; chọn lại xu thì nạp xu
      expect(
        find.byKey(const ValueKey('plan-pay-vnpay-action')),
        findsOneWidget,
      );
      expect(find.textContaining('Thanh toán 49.000'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('plan-pay-credits')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nạp xu'));
      await tester.pumpAndSettle();
      expect(find.text('topup=39000'), findsOneWidget);
      expect((await repository.current()).package.isPersonal, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'choosing VNPAY then confirming opens the payment screen for the order',
    (tester) async {
      final repository = _VnpayPlans();
      await _pumpPlans(tester, const Size(1280, 1000), repository: repository);
      await tester.tap(find.text('Mua gói').first);
      await tester.pumpAndSettle();
      expect(find.text('Phương thức thanh toán'), findsOneWidget);
      expect(find.text('Xu trong ví'), findsOneWidget);
      expect(find.text('Thanh toán qua VNPAY'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('plan-pay-vnpay')));
      await tester.tap(find.byKey(const ValueKey('plan-auto-renew')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('plan-pay-vnpay-action')));
      await tester.pumpAndSettle();
      expect(repository.requests, [('basic', 1, false)]);
      // Mở luôn trang VNPAY của đơn vừa tạo
      expect(find.text('order=order-1 pay=1'), findsOneWidget);
      // Chưa trả thì gói chưa đổi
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
      await tester.tap(find.text('Thanh toán 49.000 xu'));
      await tester.pumpAndSettle();
      expect(find.text('topup=7000'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'comparison reads configured benefits and prices with free first',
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
        displayDays: 63,
        serviceDiscountPercent: 11,
      );
      await _pumpPlans(
        tester,
        const Size(1280, 1000),
        repository: MockPlansRepository(packages: [configured, free]),
      );
      expect(find.text('77'), findsOneWidget);
      // Cột Miễn phí để đối chiếu: số tin nháp 8 của nó hiện
      expect(find.text('8'), findsOneWidget);
      expect(find.text('14'), findsOneWidget);
      expect(find.text('×1,75'), findsOneWidget);
      expect(find.text('63'), findsOneWidget);
      expect(find.text('11%'), findsOneWidget);
      await tester.tap(find.text('Năm'));
      await tester.pumpAndSettle();
      expect(find.text('770'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'active Growing schedules a downgrade, auto-renew and renews yearly',
    (tester) async {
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
      expect(
        find.byKey(const ValueKey('business-plan-current')),
        findsOneWidget,
      );
      expect(find.text('Đang dùng'), findsOneWidget);
      // Kỳ sau: Growing tự gia hạn; Miễn phí và Basic thấp hơn ghi "Hạ gói"
      expect(find.byKey(const ValueKey('plan-renewal')), findsOneWidget);
      expect(find.textContaining('Growing tự gia hạn ngày'), findsOneWidget);
      expect(find.text('Hạ gói'), findsNWidgets(2));
      expect(find.text('Nâng cấp'), findsOneWidget);

      // Hạ xuống Basic: xác nhận rồi hẹn từ ngày hết hạn, gói hiện tại giữ nguyên
      await tester.tap(find.text('Hạ gói').last);
      await tester.pumpAndSettle();
      expect(find.text('Hạ xuống Basic?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('plan-downgrade-confirm')));
      await tester.pumpAndSettle();
      var current = await repository.current();
      expect(current.package.tier, 'GROWING');
      expect(
        [current.renewal!.packageId, current.renewal!.changed],
        ['basic', true],
      );
      expect(find.text('Đã hẹn'), findsOneWidget);
      expect(find.textContaining('Kỳ sau: Basic từ'), findsOneWidget);
      // Giữ gói hiện tại: bỏ hẹn
      await tester.tap(find.byKey(const ValueKey('plan-renewal-keep')));
      await tester.pumpAndSettle();
      expect((await repository.current()).renewal!.changed, isFalse);
      expect(find.text('Đã hẹn'), findsNothing);
      // Tắt tự gia hạn: hết hạn về Miễn phí, cột Miễn phí ghi "Đã hẹn"
      await tester.tap(find.byKey(const ValueKey('plan-renewal-switch')));
      await tester.pumpAndSettle();
      expect((await repository.current()).renewal!.autoRenew, isFalse);
      expect(find.textContaining('tài khoản về gói Miễn phí'), findsOneWidget);
      expect(find.text('Đã hẹn'), findsOneWidget);

      // Gia hạn theo năm, tắt tự gia hạn ngay lúc mua
      await tester.tap(find.text('Năm'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gia hạn'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('plan-auto-renew')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Thanh toán 990.000 xu'));
      await tester.pumpAndSettle();
      current = await repository.current();
      expect(current.periodMonths, 12);
      expect(current.endsAt!.difference(DateTime.now()).inDays, 374);
      expect(current.renewal!.autoRenew, isFalse);
      await tester.pump(const Duration(seconds: 5));
      expect(tester.takeException(), isNull);
    },
  );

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
