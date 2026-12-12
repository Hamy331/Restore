import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/professional/bloc/professional_cubit.dart';
import 'package:restore/features/professional/models/professional.dart';
import 'package:restore/features/professional/repositories/professional_repository.dart';
import 'package:restore/features/professional/views/professional/professional_view.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';
import '../../fakes/professional/mock_professional_repository.dart';

const _config = ProfessionalConfig(
  monthlyPrice: 12345,
  minMonths: 2,
  maxMonths: 8,
  businessDiscountPercent: 4,
);

class _Repository extends MockProfessionalRepository {
  _Repository({super.available = 100000, super.initial})
    : super(config: _config);

  bool delayQuotes = false;
  bool failQuotes = false;
  bool failLoads = false;
  bool payThenLoseResponse = false;
  int loads = 0;
  final requested = <int>[];
  final purchases = <int>[];
  final pending = <int, Completer<ProfessionalQuote>>{};
  Completer<void>? paymentBarrier;
  Completer<void>? loadBarrier;
  ProfessionalActionException? paymentError;

  @override
  Future<ProfessionalSubscription> load() async {
    loads++;
    if (loadBarrier != null) await loadBarrier!.future;
    if (failLoads) throw StateError('Không tải được cấu hình');
    return super.load();
  }

  @override
  Future<ProfessionalQuote> quote(int months) {
    requested.add(months);
    if (failQuotes) return Future.error(StateError('Báo giá thất bại'));
    if (delayQuotes) {
      final completer = Completer<ProfessionalQuote>();
      pending[months] = completer;
      return completer.future;
    }
    return super.quote(months);
  }

  Future<void> completeQuote(int months, {int? amount}) async {
    final quote = await super.quote(months);
    pending[months]!.complete(
      ProfessionalQuote(
        months: months,
        amount: amount ?? quote.amount,
        startsAt: quote.startsAt,
        endsAt: quote.endsAt,
        available: quote.available,
      ),
    );
  }

  @override
  Future<ProfessionalQuote> subscribe(int months, String termsVersion) async {
    purchases.add(months);
    if (paymentBarrier != null) await paymentBarrier!.future;
    if (paymentError != null) throw paymentError!;
    final receipt = await super.subscribe(months, termsVersion);
    if (payThenLoseResponse) throw StateError('Đã trừ xu nhưng mất phản hồi');
    return receipt;
  }
}

Future<GoRouter> _pump(
  WidgetTester tester,
  ProfessionalRepository repository, {
  Size size = const Size(390, 1000),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => ProfessionalView(repository: repository),
      ),
      GoRoute(
        path: '/credits/topup',
        builder: (_, state) =>
            Scaffold(body: Text('topup=${state.uri.queryParameters['need']}')),
      ),
      GoRoute(
        path: '/my-shop',
        builder: (_, _) => const Scaffold(body: Text('Hồ sơ shop')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => MaterialApp.router(
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

void main() {
  test('tải lại dữ liệu khóa báo giá cũ cho tới khi có kết quả', () async {
    final repository = _Repository();
    final cubit = ProfessionalCubit(repository);
    addTearDown(cubit.close);
    await cubit.load();
    cubit.acceptTerms(true);
    expect(cubit.state.canPay, isTrue);
    repository.loadBarrier = Completer<void>();
    final refreshing = cubit.load(showLoading: false);
    expect(cubit.state.quoting, isTrue);
    expect(cubit.state.quote, isNull);
    await cubit.selectMonths(3);
    expect(cubit.state.months, 2);
    expect(await cubit.subscribe(), isFalse);
    expect(repository.purchases, isEmpty);
    repository.loadBarrier!.complete();
    await refreshing;
    expect(cubit.state.canPay, isTrue);
  });

  test(
    'mất phản hồi sau thanh toán không cho gửi lại trước khi đọc dữ liệu server',
    () async {
      final repository = _Repository()..payThenLoseResponse = true;
      final cubit = ProfessionalCubit(repository);
      addTearDown(cubit.close);
      await cubit.load();
      cubit.acceptTerms(true);
      await expectLater(cubit.subscribe(), throwsStateError);
      expect(cubit.state.quote, isNull);
      expect(cubit.state.canPay, isFalse);
      expect(cubit.state.paymentUncertain, isTrue);
      await cubit.selectMonths(3);
      expect(cubit.state.months, 2);
      expect(await cubit.subscribe(), isFalse);
      expect(repository.purchases, [2]);
      repository.failLoads = true;
      await cubit.load(showLoading: false);
      expect(cubit.state.canPay, isFalse);
      await cubit.selectMonths(3);
      expect(cubit.state.months, 2);
      repository.failLoads = false;
      await cubit.load(showLoading: false);
      expect(cubit.state.subscription?.paidUntil, isNotNull);
      expect(cubit.state.subscription?.available, 75310);
      expect(repository.purchases, [2]);
    },
  );

  test('đổi số tháng nhanh chỉ giữ báo giá cuối cùng', () async {
    final repository = _Repository();
    final cubit = ProfessionalCubit(repository);
    addTearDown(cubit.close);
    await cubit.load();
    cubit.acceptTerms(true);
    repository.delayQuotes = true;
    final older = cubit.selectMonths(3);
    final newer = cubit.selectMonths(4);
    expect(cubit.state.canPay, isFalse);
    await repository.completeQuote(4, amount: 666);
    await newer;
    await repository.completeQuote(3, amount: 555);
    await older;
    expect(cubit.state.months, 4);
    expect(cubit.state.quote?.amount, 666);
    expect(cubit.state.quote?.months, 4);
    expect(cubit.state.quoting, isFalse);
  });

  test(
    'báo giá hỏng không cho thanh toán giá cũ, chọn ngoài giới hạn không gọi API',
    () async {
      final repository = _Repository();
      final cubit = ProfessionalCubit(repository);
      addTearDown(cubit.close);
      await cubit.load();
      cubit.acceptTerms(true);
      repository.failQuotes = true;
      await cubit.selectMonths(3);
      expect(cubit.state.quote, isNull);
      expect(cubit.state.canPay, isFalse);
      expect(await cubit.subscribe(), isFalse);
      final count = repository.requested.length;
      await cubit.selectMonths(1);
      expect(repository.requested.length, count);
      expect(cubit.state.errorCode, ProfessionalActionException.invalidMonths);
      expect(repository.purchases, isEmpty);
    },
  );

  test(
    'thanh toán liên tiếp chỉ gửi một lần và không đổi tháng trong lúc mua',
    () async {
      final repository = _Repository()..paymentBarrier = Completer<void>();
      final cubit = ProfessionalCubit(repository);
      addTearDown(cubit.close);
      await cubit.load();
      cubit.acceptTerms(true);
      final first = cubit.subscribe();
      expect(cubit.state.paying, isTrue);
      expect(await cubit.subscribe(), isFalse);
      await cubit.selectMonths(5);
      expect(cubit.state.months, 2);
      expect(repository.purchases, [2]);
      repository.paymentBarrier!.complete();
      expect(await first, isTrue);
      expect(cubit.state.paying, isFalse);
      expect(cubit.state.subscription?.paidUntil, isNotNull);
      expect(cubit.state.subscription?.status, ProfessionalStatus.active);
    },
  );

  test('đóng cubit trong lúc báo giá không phát state hay gọi mua', () async {
    final repository = _Repository();
    final cubit = ProfessionalCubit(repository);
    await cubit.load();
    cubit.acceptTerms(true);
    repository.delayQuotes = true;
    final pending = cubit.selectMonths(3);
    await cubit.close();
    await repository.completeQuote(3);
    await pending;
    expect(cubit.isClosed, isTrue);
    expect(repository.purchases, isEmpty);
  });

  /// Người chưa từng có tài khoản chuyên nghiệp: màn 1 → màn 2 → thanh toán
  Future<void> toCheckout(WidgetTester tester) async {
    expect(find.byKey(const ValueKey('professional-step-fit')), findsOneWidget);
    final benefits = find.byKey(const ValueKey('professional-see-benefits'));
    await tester.ensureVisible(benefits);
    await tester.tap(benefits);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Khi tiếp tục, bạn đồng ý với Hợp đồng tài khoản chuyên nghiệp.',
      ),
      findsOneWidget,
    );
    final start = find.byKey(const ValueKey('professional-start'));
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('professional-step-checkout')),
      findsOneWidget,
    );
  }

  Future<void> pay(WidgetTester tester) async {
    final action = find.byKey(const ValueKey('professional-pay'));
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pumpAndSettle();
  }

  testWidgets('màn 2 có giá theo cấu hình, quay lại thì về màn 1', (
    tester,
  ) async {
    await _pump(tester, _Repository());
    await tester.tap(find.byKey(const ValueKey('professional-see-benefits')));
    await tester.pumpAndSettle();
    expect(find.textContaining('trả trước từ 2 tháng'), findsOneWidget);
    expect(find.textContaining('12.345'), findsOneWidget);
    await tester.tap(find.byIcon(AppIcons.back).first);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('professional-step-fit')), findsOneWidget);
  });

  testWidgets('mua số tháng do API cấu hình rồi hiện màn thành công', (
    tester,
  ) async {
    final repository = _Repository();
    await _pump(tester, repository);
    await toCheckout(tester);
    // Không còn ô tick hợp đồng: đồng ý ở màn 2 là đủ
    expect(
      find.byKey(const ValueKey('professional-accept-terms')),
      findsNothing,
    );
    expect(
      find.text('Bạn đã đồng ý Hợp đồng tài khoản chuyên nghiệp'),
      findsOneWidget,
    );
    expect(find.textContaining('chọn từ 2 đến 8 tháng'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const ValueKey('professional-months')),
    );
    await tester.tap(find.byKey(const ValueKey('professional-months')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3 tháng').last);
    await tester.pumpAndSettle();
    expect(repository.requested, contains(3));
    expect(find.text('37.035 xu'), findsOneWidget);
    expect(
      find.text('Ví của bạn: 100.000 xu · còn 62.965 xu sau khi trả'),
      findsOneWidget,
    );
    await pay(tester);
    expect(repository.purchases, [3]);
    expect((await repository.load()).status, ProfessionalStatus.active);
    expect(
      find.byKey(const ValueKey('professional-step-success')),
      findsOneWidget,
    );
    expect(find.text('Bạn đã có tài khoản chuyên nghiệp'), findsOneWidget);
    expect(find.byKey(const ValueKey('professional-done')), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('thiếu xu thì nút là Nạp N xu, đi nạp đúng phần thiếu', (
    tester,
  ) async {
    final repository = _Repository(available: 3000);
    final router = await _pump(tester, repository);
    await toCheckout(tester);
    expect(
      find.text('Ví của bạn: 3.000 xu · cần nạp thêm 21.690 xu'),
      findsOneWidget,
    );
    expect(find.text('Nạp 21.690 xu'), findsOneWidget);
    await pay(tester);
    expect(find.text('topup=21690'), findsOneWidget);
    expect(repository.purchases, isEmpty);
    router.pop();
    await tester.pumpAndSettle();
    expect(repository.loads, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ví thay đổi lúc mua dùng số xu thiếu trong lỗi server', (
    tester,
  ) async {
    final repository = _Repository()
      ..paymentError = const ProfessionalActionException(
        ProfessionalActionException.notEnoughCredits,
        details: {'missing': 7},
      );
    await _pump(tester, repository);
    await toCheckout(tester);
    await pay(tester);
    expect(find.text('topup=7'), findsOneWidget);
    expect(repository.purchases, [2]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hợp đồng đổi phiên bản thì phải đồng ý lại mới trả được', (
    tester,
  ) async {
    final repository = _Repository()
      ..paymentError = const ProfessionalActionException(
        ProfessionalActionException.termsNotAccepted,
      );
    await _pump(tester, repository);
    await toCheckout(tester);
    await pay(tester);
    final action = find.byKey(const ValueKey('professional-pay'));
    expect(tester.widget<AppPrimaryActionButton>(action).onPressed, isNull);
    final review = find.text('Xem và đồng ý hợp đồng');
    await tester.ensureVisible(review);
    await tester.tap(review);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('professional-accept-terms')));
    await tester.pumpAndSettle();
    expect(tester.widget<AppPrimaryActionButton>(action).onPressed, isNotNull);
    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('hết hạn vào thẳng trang gia hạn trên màn hẹp', (tester) async {
    await _pump(
      tester,
      _Repository(
        initial: ProfessionalSubscription(
          status: ProfessionalStatus.expired,
          paidUntil: DateTime.now().subtract(const Duration(days: 1)),
          config: _config,
          available: 100000,
        ),
      ),
      size: const Size(320, 568),
    );
    expect(
      find.text(
        'Tài khoản chuyên nghiệp đã hết hạn · Nhãn và quyền lợi đang tạm ẩn',
      ),
      findsOneWidget,
    );
    expect(find.text('Gia hạn tài khoản chuyên nghiệp'), findsOneWidget);
    expect(find.byKey(const ValueKey('professional-step-fit')), findsNothing);
    await tester.ensureVisible(find.byKey(const ValueKey('professional-pay')));
    expect(
      find.text(
        'Khi thanh toán, bạn đồng ý với Hợp đồng tài khoản chuyên nghiệp.',
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<AppPrimaryActionButton>(
            find.byKey(const ValueKey('professional-pay')),
          )
          .onPressed,
      isNotNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('lỗi tải trang có thể thử lại mà không bịa giá cấu hình', (
    tester,
  ) async {
    final repository = _Repository()..failLoads = true;
    await _pump(tester, repository);
    expect(
      find.text('Không tải được thông tin tài khoản chuyên nghiệp.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('professional-months')), findsNothing);
    repository.failLoads = false;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('professional-step-fit')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
