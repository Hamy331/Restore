import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/l10n/app_localizations_vi.dart';
import 'package:restore/features/plans/models/plan_package.dart';
import 'package:restore/features/plans/views/plans/widgets/plan_checkout_sheet.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';

class _CheckoutCapture {
  PlanCheckoutResult? result;
  int completions = 0;
}

PlanQuote _quote({
  int periodMonths = 12,
  int discountPercent = 3,
  int available = 1000,
  int credit = 123,
  PlanChangeMode mode = PlanChangeMode.upgrade,
}) => PlanQuote(
  packageId: 'growing',
  mode: mode,
  price: 961,
  credit: credit,
  amount: 961 - credit,
  periodMonths: periodMonths,
  discountPercent: discountPercent,
  endsAt: DateTime(2027, 11, 29),
  available: available,
);

Future<_CheckoutCapture> _pumpCheckout(
  WidgetTester tester,
  PlanQuote quote, {
  Size size = const Size(400, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  final capture = _CheckoutCapture();
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              capture.result = await showPlanCheckoutSheet(
                context,
                quote: quote,
                planName: 'Growing',
              );
              capture.completions++;
            },
            child: const Text('Mở thanh toán'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Mở thanh toán'));
  await tester.pumpAndSettle();
  return capture;
}

void main() {
  final l10n = AppLocalizationsVi();

  testWidgets('nâng gói năm dùng nguyên báo giá và ưu đãi Professional', (
    tester,
  ) async {
    final capture = await _pumpCheckout(tester, _quote());
    expect(find.text(l10n.plansCheckoutYearly), findsOneWidget);
    expect(find.text(l10n.plansCheckoutCredit), findsOneWidget);
    expect(find.text('-123 xu'), findsOneWidget);
    expect(find.text(l10n.plansProfessionalDiscount(3)), findsOneWidget);
    expect(find.text(l10n.plansDiscountApplied), findsOneWidget);
    expect(find.text('961 xu'), findsOneWidget);
    expect(find.text('838 xu'), findsOneWidget);
    expect(find.text(l10n.plansAllCategories), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<String>), findsNothing);
    await tester.ensureVisible(find.text('Thanh toán 838 xu'));
    await tester.tap(find.text('Thanh toán 838 xu'));
    await tester.pumpAndSettle();
    expect(capture.completions, 1);
    expect(capture.result, isA<PlanCheckoutPay>());
    expect((capture.result as PlanCheckoutPay).periodMonths, 12);
    expect(tester.takeException(), isNull);
  });

  testWidgets('kỳ tháng và mức giảm lấy từ API, không cố định 3 phần trăm', (
    tester,
  ) async {
    final capture = await _pumpCheckout(
      tester,
      _quote(periodMonths: 1, discountPercent: 7, credit: 0),
      size: const Size(320, 568),
    );
    expect(find.text(l10n.plansCheckoutMonthly), findsOneWidget);
    expect(find.text(l10n.plansProfessionalDiscount(7)), findsOneWidget);
    expect(find.text(l10n.plansProfessionalDiscount(3)), findsNothing);
    // Phần còn lại làm tròn về 0 vẫn được giải thích trong báo giá nâng gói.
    expect(find.text('-0 xu'), findsOneWidget);
    await tester.ensureVisible(find.text('Thanh toán 961 xu'));
    await tester.tap(find.text('Thanh toán 961 xu'));
    await tester.pumpAndSettle();
    expect((capture.result as PlanCheckoutPay).periodMonths, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('thiếu xu báo đúng phần còn thiếu và trả lựa chọn nạp xu', (
    tester,
  ) async {
    final capture = await _pumpCheckout(tester, _quote(available: 800));
    expect(find.textContaining('Ví của bạn: 800 xu'), findsOneWidget);
    expect(find.textContaining('Bạn cần nạp thêm 38 xu.'), findsOneWidget);
    expect(find.text('Thanh toán 838 xu'), findsNothing);
    // Thiếu xu thì mặc định VNPAY, chọn VNPAY rồi xác nhận trả về PlanCheckoutVnpay
    final qr = find.byKey(const ValueKey('plan-pay-vnpay-action'));
    expect(qr, findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('plan-pay-credits')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(l10n.postingTopUp));
    await tester.tap(find.text(l10n.postingTopUp));
    await tester.pumpAndSettle();
    expect(capture.result, isA<PlanCheckoutTopUp>());
    expect(capture.completions, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chọn VNPAY rồi xác nhận trả về kỳ và tự gia hạn', (
    tester,
  ) async {
    final capture = await _pumpCheckout(tester, _quote(available: 5000));
    // Đủ xu thì mặc định trả xu
    expect(find.text('Thanh toán 838 xu'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('plan-pay-vnpay')));
    await tester.pumpAndSettle();
    expect(find.text('Thanh toán 838 xu'), findsNothing);
    final qr = find.byKey(const ValueKey('plan-pay-vnpay-action'));
    await tester.ensureVisible(qr);
    await tester.tap(qr);
    await tester.pumpAndSettle();
    expect(capture.completions, 1);
    expect(capture.result, isA<PlanCheckoutVnpay>());
    final result = capture.result as PlanCheckoutVnpay;
    expect([result.periodMonths, result.autoRenew], [12, true]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('không có ưu đãi thì ẩn dòng giảm, đóng sheet không mua gói', (
    tester,
  ) async {
    final capture = await _pumpCheckout(
      tester,
      _quote(discountPercent: 0, credit: 0, mode: PlanChangeMode.renew),
    );
    expect(find.text(l10n.plansDiscountApplied), findsNothing);
    expect(find.text(l10n.plansCheckoutCredit), findsNothing);
    await tester.tap(find.text(l10n.postingLater));
    await tester.pumpAndSettle();
    expect(capture.completions, 1);
    expect(capture.result, isNull);
    expect(find.text('Mở thanh toán'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chạm thanh toán liên tiếp chỉ đóng sheet một lần', (
    tester,
  ) async {
    final capture = await _pumpCheckout(tester, _quote());
    final pay = tester
        .widget<AppPrimaryActionButton>(find.byType(AppPrimaryActionButton))
        .onPressed!;
    // Callback đến lần nữa trong khi route vẫn đang chạy animation đóng.
    pay();
    pay();
    await tester.pumpAndSettle();
    expect(capture.completions, 1);
    expect(capture.result, isA<PlanCheckoutPay>());
    expect(find.text('Mở thanh toán'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
