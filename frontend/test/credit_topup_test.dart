import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/data/models/credit_topup_model.dart';
import 'package:restore/data/models/enums/credit_enums.dart';
import 'package:restore/modules/credits/bloc/credit_history/credit_history_cubit.dart';
import 'package:restore/modules/credits/bloc/credit_topup/credit_topup_cubit.dart';
import 'package:restore/modules/credits/bloc/credit_topup/credit_topup_state.dart'
    show TopupOutcome;
import 'package:restore/modules/credits/models/credit_history_filter.dart';
import 'package:restore/modules/credits/models/topup_step.dart';
import 'package:restore/modules/credits/repositories/credit_repository.dart';
import 'package:restore/modules/credits/views/credit_bonus/credit_bonus_view.dart';
import 'package:restore/modules/credits/views/credit_topup/credit_topup_view.dart';
import 'package:restore/modules/credits/views/credit_topup/widgets/topup_pay_section.dart';
import 'package:restore/modules/credits/views/credit_wallet/credit_wallet_view.dart';
import 'package:restore/services/payment_return_links.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';

import 'feeds_test.dart' show host;

void main() {
  setUp(MockCreditRepository.reset);

  MockCreditRepository repo() => MockCreditRepository(latency: Duration.zero);

  test('topup credits the wallet only after the sandbox confirms', () async {
    final repository = repo();
    expect((await repository.getWallet()).available, 125000);

    final cubit = CreditTopupCubit(repository: repository);
    await cubit.load(preselectId: 'p20');
    expect(cubit.state.selectedId, 'p20');
    cubit.selectPackage('p100');
    cubit.next();
    expect(cubit.state.step, TopupStep.confirm);

    // Chưa đồng ý điều khoản thì không tạo đơn
    await cubit.pay();
    expect(cubit.state.order, isNull);

    cubit.toggleAgreed();
    await cubit.pay();
    expect(cubit.state.step, TopupStep.pay);
    expect(cubit.state.order!.status, TopupStatus.pending);
    expect((await repository.getWallet()).available, 125000);

    await cubit.simulate(success: true);
    expect(cubit.state.step, TopupStep.result);
    expect(cubit.state.outcome, TopupOutcome.success);
    final wallet = await repository.getWallet();
    // 1 xu = 1 đ, không tặng kèm khi nạp
    expect(wallet.available, 225000);
    expect(wallet.bonus, 30000);
    await cubit.close();
  });

  test(
    'an order opened by id goes straight to payment; back closes it',
    () async {
      final repository = repo();
      final order = await repository.createTopup('p20', CreditPayMethod.vnpay);

      final cubit = CreditTopupCubit(repository: repository);
      await cubit.resume(order.id);
      expect(cubit.state.fixedOrder, isTrue);
      expect(cubit.state.step, TopupStep.pay);
      expect(cubit.state.order?.id, order.id);
      // Không có bước xác nhận để lùi về: báo trang đóng, đơn chưa trả bị huỷ
      expect(cubit.back(), isFalse);
      await Future<void>.delayed(Duration.zero);
      expect((await repository.getTopup(order.id)).status, TopupStatus.failed);
      await cubit.close();

      // Đơn đã xong thì mở thẳng kết quả
      final paid = await repository.createTopup('p20', CreditPayMethod.vnpay);
      await repository.simulate(paid.id, success: true);
      final again = CreditTopupCubit(repository: repository);
      await again.resume(paid.id);
      expect(again.state.step, TopupStep.result);
      expect(again.state.outcome, TopupOutcome.success);
      await again.close();
    },
  );

  test('failed or cancelled topup adds nothing and can be retried', () async {
    final repository = repo();
    final cubit = CreditTopupCubit(repository: repository);
    await cubit.load();
    expect(cubit.state.selectedId, 'p100', reason: 'chọn sẵn gói phổ biến');
    cubit
      ..next()
      ..toggleAgreed();
    await cubit.pay();
    expect(cubit.state.order!.method, CreditPayMethod.vnpay);
    await cubit.cancel();
    expect(cubit.state.outcome, TopupOutcome.failed);
    expect((await repository.getWallet()).available, 125000);
    cubit.retry();
    expect(cubit.state.step, TopupStep.confirm);
    expect(cubit.state.order, isNull);
    await cubit.close();
  });

  test(
    'topup preselects the smallest pack that covers the missing points',
    () async {
      final cubit = CreditTopupCubit(repository: repo());
      await cubit.load(need: 40000);
      expect(cubit.state.selectedId, 'p50');
      await cubit.load(need: 5000);
      expect(cubit.state.selectedId, 'p20');
      await cubit.close();
    },
  );

  testWidgets('sandbox without VNPAY keys pays by simulation only', (
    tester,
  ) async {
    final cubit = CreditTopupCubit(repository: repo());
    addTearDown(cubit.close);
    await tester.runAsync(() async {
      await cubit.load();
      cubit
        ..next()
        ..toggleAgreed();
      await cubit.pay();
    });

    await tester.pumpWidget(
      host(
        const Locale('vi'),
        BlocProvider.value(value: cubit, child: const TopupPaySection()),
      ),
    );
    final primaryAction = find.byType(AppPrimaryActionButton);
    expect(cubit.state.order!.method, CreditPayMethod.vnpay);
    expect(
      find.text(
        'Máy chủ chưa cấu hình VNPAY: dùng nút giả lập bên dưới để thử.',
      ),
      findsOneWidget,
    );
    // Không có link VNPAY thì không có nút mở trang VNPAY
    expect(find.byKey(const ValueKey('topup-open-vnpay')), findsNothing);
    await tester.scrollUntilVisible(primaryAction, 160);
    expect(primaryAction, findsOneWidget);
    expect(
      tester.widget<AppPrimaryActionButton>(primaryAction).label,
      'Đã trả tiền',
    );
    await tester.scrollUntilVisible(find.text('Huỷ đơn'), 160);
    expect(find.byType(TextButton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test(
    'an expired order stays on the waiting step; renew makes a new order',
    () async {
      final repository = _ExpiringRepository(ttl: const Duration(minutes: -1));
      final cubit = CreditTopupCubit(repository: repository);
      await cubit.load(preselectId: 'p20');
      cubit
        ..next()
        ..toggleAgreed();
      await cubit.pay();
      final first = cubit.state.order!;

      // Máy chủ báo hết hạn: ở lại màn chờ (không sang kết quả thất bại)
      await cubit.checkNow();
      expect(cubit.state.step, TopupStep.pay);
      expect(cubit.state.order!.status, TopupStatus.expired);

      repository.ttl = const Duration(minutes: 15);
      await cubit.renew();
      expect(cubit.state.step, TopupStep.pay);
      expect(cubit.state.order!.id, isNot(first.id));
      expect(cubit.state.order!.status, TopupStatus.pending);
      expect(cubit.state.order!.amountVnd, first.amountVnd);
      await cubit.close();
    },
  );

  testWidgets('waiting step counts down, warns in the last two minutes', (
    tester,
  ) async {
    final repository = _ExpiringRepository(ttl: const Duration(seconds: 90));
    final cubit = CreditTopupCubit(repository: repository);
    addTearDown(cubit.close);
    await tester.runAsync(() async {
      await cubit.load();
      cubit
        ..next()
        ..toggleAgreed();
      await cubit.pay();
    });
    await tester.pumpWidget(
      host(
        const Locale('vi'),
        BlocProvider.value(value: cubit, child: const TopupPaySection()),
      ),
    );
    final countdown = find.byKey(const ValueKey('topup-countdown'));
    expect(
      find.descendant(
        of: countdown,
        matching: find.textContaining(RegExp(r'^Đơn hết hạn sau 01:[0-9]{2}$')),
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<Container>(countdown).decoration,
      isA<BoxDecoration>().having((d) => d.color, 'color', AppColors.warningBg),
    );
    expect(find.text('Đang chờ VNPAY xác nhận…'), findsOneWidget);
    expect(find.byKey(const ValueKey('topup-renew')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('expired order has no cancel and offers a new order', (
    tester,
  ) async {
    final repository = _ExpiringRepository(ttl: const Duration(minutes: -1));
    final cubit = CreditTopupCubit(repository: repository);
    addTearDown(cubit.close);
    await tester.runAsync(() async {
      await cubit.load();
      cubit
        ..next()
        ..toggleAgreed();
      await cubit.pay();
    });
    await tester.pumpWidget(
      host(
        const Locale('vi'),
        BlocProvider.value(value: cubit, child: const TopupPaySection()),
      ),
    );
    // Về 0: hỏi máy chủ ngay, đơn chuyển sang hết hạn mà vẫn ở màn chờ
    await tester.pump(const Duration(milliseconds: 10));
    await tester.pump(const Duration(milliseconds: 10));
    expect(cubit.state.order!.status, TopupStatus.expired);
    expect(find.text('Đơn đã hết hạn'), findsOneWidget);
    expect(
      find.text(
        'Đơn đã hết hạn. Nếu trang VNPAY còn mở, đừng thanh toán tiếp mà tạo đơn mới.',
      ),
      findsOneWidget,
    );
    expect(find.text('Huỷ đơn'), findsNothing);
    expect(find.text('Đã trả tiền'), findsNothing);
    expect(find.byKey(const ValueKey('topup-check-paid')), findsNothing);

    final renew = find.byKey(const ValueKey('topup-renew'));
    await tester.scrollUntilVisible(renew, 160);
    repository.ttl = const Duration(minutes: 15);
    await tester.tap(renew);
    await tester.pump(const Duration(milliseconds: 10));
    await tester.pump(const Duration(milliseconds: 10));
    expect(cubit.state.order!.status, TopupStatus.pending);
    expect(find.byKey(const ValueKey('topup-renew')), findsNothing);
    expect(find.textContaining('Đơn hết hạn sau 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
    // Đơn mới đang hỏi trạng thái: lùi bước để thôi hỏi và huỷ đơn chưa trả
    // ngay trong test (đồng hồ giả), không để hẹn giờ treo khi test kết thúc
    expect(cubit.back(), isTrue);
    await tester.pump(const Duration(milliseconds: 10));
  });

  test(
    'paying opens the VNPAY page; reopening and failures are handled',
    () async {
      final opened = <Uri>[];
      var canOpen = true;
      final cubit = CreditTopupCubit(
        repository: _VnpayRepository(),
        openUrl: (url) async {
          opened.add(url);
          return canOpen;
        },
      );
      await cubit.load(preselectId: 'p20');
      cubit
        ..next()
        ..toggleAgreed();
      await cubit.pay();
      expect(cubit.state.step, TopupStep.pay);
      expect(opened, [Uri.parse(_VnpayRepository.url)]);
      expect(cubit.state.errorCode, isNull);

      canOpen = false;
      await cubit.openPaymentPage();
      expect(opened, hasLength(2));
      expect(cubit.state.errorCode, 'PAYMENT_OPEN_FAILED');
      await cubit.close();
    },
  );

  test('a plan order opened with pay=1 opens VNPAY at once', () async {
    final repository = _VnpayRepository();
    final order = await repository.createTopup('p20', CreditPayMethod.vnpay);
    final opened = <Uri>[];
    final cubit = CreditTopupCubit(
      repository: repository,
      openUrl: (url) async {
        opened.add(url);
        return true;
      },
    );
    await cubit.resume(order.id);
    expect(opened, isEmpty, reason: 'VNPAY đưa về app: không mở lại trang');
    await cubit.resume(order.id, openPayment: true);
    expect(opened, hasLength(1));
    expect(
      CreditTopupView.location(orderId: order.id, openPayment: true),
      '/credits/topup?order=${order.id}&pay=1',
    );
    await cubit.close();
  });

  testWidgets('waiting step offers reopen, check again and cancel', (
    tester,
  ) async {
    final cubit = CreditTopupCubit(
      repository: _VnpayRepository(),
      openUrl: (_) async => true,
    );
    addTearDown(cubit.close);
    await tester.runAsync(() async {
      await cubit.load();
      cubit
        ..next()
        ..toggleAgreed();
      await cubit.pay();
    });
    await tester.pumpWidget(
      host(
        const Locale('vi'),
        BlocProvider.value(value: cubit, child: const TopupPaySection()),
      ),
    );
    expect(find.textContaining('Mã đơn RSMOCK'), findsOneWidget);
    expect(
      find.text('Chọn thẻ ATM, thẻ quốc tế hoặc VNPAY-QR'),
      findsOneWidget,
    );
    // Không phải chế độ thử: không có nút giả lập
    expect(find.text('Đã trả tiền'), findsNothing);
    final reopen = find.byKey(const ValueKey('topup-open-vnpay'));
    await tester.scrollUntilVisible(reopen, 160);
    expect(
      tester.widget<AppPrimaryActionButton>(reopen).label,
      'Mở lại trang VNPAY',
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('topup-check-paid')),
      160,
    );
    await tester.scrollUntilVisible(find.text('Huỷ đơn'), 160);
    expect(tester.takeException(), isNull);
    expect(cubit.back(), isTrue);
    await tester.pump(const Duration(milliseconds: 10));
  });

  test('VNPAY order fields and failure reasons are read from the API', () {
    final order = CreditTopupModel.fromJson({
      'id': 'o1',
      'code': 'RS7K2Q9M',
      'status': 'FAILED',
      'method': 'VNPAY',
      'amountVnd': 50000,
      'credits': 50000,
      'expiresAt': '2026-12-09T15:03:05.000Z',
      'providerResponseCode': '24',
      'payment': {'sandbox': false, 'vnpay': null},
    });
    expect(order.method, CreditPayMethod.vnpay);
    expect(order.responseCode, '24');
    expect(order.paymentUrl, isNull);
    final paid = CreditTopupModel.fromJson({
      'id': 'o2',
      'code': 'RS7K2Q9N',
      'status': 'PAID',
      'method': 'VNPAY',
      'expiresAt': '2026-12-09T15:03:05.000Z',
      'providerTxnId': 'VNPAY-14732658',
      'providerBankCode': 'NCB',
      'providerCardType': 'ATM',
      'payment': {
        'vnpay': {'paymentUrl': 'https://x'},
      },
    });
    expect(paid.vnpayTransactionNo, '14732658');
    expect(paid.paymentUrl, 'https://x');
    expect(
      CreditTopupModel.fromJson({
        'id': 'o3',
        'method': 'VNPAY',
        'providerTxnId': 'SANDBOX-RS1',
      }).vnpayTransactionNo,
      isNull,
    );
  });

  test('VNPAY return links open the topup result of the order', () {
    expect(
      paymentReturnLocation(
        Uri.parse('roundstore://topup/result?orderId=abc&result=success'),
      ),
      '/credits/topup?order=abc',
    );
    expect(
      paymentReturnLocation(Uri.parse('roundstore://topup/result')),
      isNull,
    );
    expect(
      paymentReturnLocation(
        Uri.parse('https://roundstore.app/topup?orderId=a'),
      ),
      isNull,
    );
  });

  test('VNPAY orders say whether the app or a browser opened them', () {
    // Điện thoại nhận deep link; web, desktop quay về trang nạp xu của bản web
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    for (final (platform, client) in [
      (TargetPlatform.android, 'app'),
      (TargetPlatform.iOS, 'app'),
      (TargetPlatform.windows, 'web'),
      (TargetPlatform.macOS, 'web'),
    ]) {
      debugDefaultTargetPlatformOverride = platform;
      expect(PaymentReturnLinks.client, client, reason: '$platform');
    }
  });

  test('history filters by type', () async {
    final cubit = CreditHistoryCubit(repository: repo());
    await cubit.load();
    expect(cubit.state.items, hasLength(5));
    await cubit.load(CreditHistoryFilter.refund);
    expect(cubit.state.items, hasLength(1));
    await cubit.load(CreditHistoryFilter.spend);
    expect(cubit.state.items.every((t) => t.amount < 0), isTrue);
    await cubit.close();
  });

  test('bonus points are split per grant, soonest expiry first', () async {
    final batches = await repo().getBonusBatches();
    // Số dư xu tặng 30.000 chia từ lần hạn xa nhất về: tặng kèm nạp 10.000 (83 ngày), hoàn 20.000/25.000 (81 ngày)
    expect(batches.map((b) => b.amount), [20000, 10000]);
    expect(batches.first.type, CreditTxnType.refund);
    expect(batches.first.daysLeft(DateTime.now()), 81);
  });

  testWidgets('bonus page lists each grant and its expiry date', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      host(const Locale('vi'), CreditBonusView(repository: repo())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Xu tặng và hạn dùng'), findsOneWidget);
    expect(find.textContaining('30.000'), findsWidgets);
    expect(find.text('Xu được hoàn'), findsOneWidget);
    expect(find.text('Tặng kèm khi nạp'), findsOneWidget);
    expect(find.textContaining('còn 81 ngày'), findsOneWidget);
    expect(find.textContaining('còn 83 ngày'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final locale in const [Locale('vi'), Locale('en')]) {
    testWidgets('wallet and topup screens render in ${locale.languageCode}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        host(locale, CreditWalletView(repository: repo())),
      );
      await tester.pumpAndSettle();
      final vi = locale.languageCode == 'vi';
      expect(find.text(vi ? '125.000 xu' : '125,000 points'), findsOneWidget);
      expect(
        find.text(vi ? 'Lịch sử giao dịch' : 'Transaction history'),
        findsOneWidget,
      );
      expect(
        find.byTooltip(vi ? 'Lịch sử xu' : 'Points history'),
        findsNothing,
      );
      expect(
        find.text(locale.languageCode == 'vi' ? 'Nạp xu' : 'Buy points'),
        findsWidgets,
      );

      await tester.pumpWidget(
        host(locale, CreditTopupView(repository: repo())),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(locale.languageCode == 'vi' ? 'Phổ biến' : 'Popular'),
        findsOneWidget,
      );
      await tester.tap(
        find.text(
          locale.languageCode == 'vi'
              ? 'Tiếp tục · 100.000 đ'
              : 'Continue · 100,000 đ',
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(
          locale.languageCode == 'vi'
              ? 'Thanh toán qua VNPAY'
              : 'Pay with VNPAY',
        ),
        findsOneWidget,
      );
      await tester.ensureVisible(find.byType(Checkbox));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      await tester.tap(
        find.text(
          vi ? 'Thanh toán 100.000 đ qua VNPAY' : 'Pay 100,000 đ with VNPAY',
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      // Đơn mẫu có sandbox = true và chưa có link VNPAY: hiện ghi chú giả lập
      expect(
        find.text(
          vi
              ? 'Máy chủ chưa cấu hình VNPAY: dùng nút giả lập bên dưới để thử.'
              : 'VNPAY is not configured on the server: use the simulate buttons below to test.',
        ),
        findsOneWidget,
      );
      final simulate = find.text(vi ? 'Đã trả tiền' : 'Paid');
      await tester.scrollUntilVisible(
        simulate,
        160,
        scrollable: find.descendant(
          of: find.byType(TopupPaySection),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(simulate);
      await tester.pumpAndSettle();
      expect(
        find.text(vi ? 'Nạp thành công' : 'Purchase complete'),
        findsOneWidget,
      );
      expect(find.text(vi ? '+100.000 xu' : '+100,000 points'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

/// Kho giả có đơn hết hạn sau [ttl] (âm: hết hạn ngay); hỏi lại đơn đã quá hạn
/// thì trả EXPIRED như máy chủ
class _ExpiringRepository extends MockCreditRepository {
  _ExpiringRepository({required this.ttl}) : super(latency: Duration.zero);

  Duration ttl;
  final Map<String, DateTime> _expiry = {};

  @override
  Future<CreditTopupModel> createTopup(
    String packageId,
    CreditPayMethod method,
  ) async {
    final order = await super.createTopup(packageId, method);
    _expiry[order.id] = DateTime.now().add(ttl);
    return _withExpiry(order);
  }

  @override
  Future<CreditTopupModel> getTopup(String id) async {
    final order = _withExpiry(await super.getTopup(id));
    return order.status == TopupStatus.pending &&
            !order.expiresAt.isAfter(DateTime.now())
        ? order.copyWith(status: TopupStatus.expired)
        : order;
  }

  CreditTopupModel _withExpiry(CreditTopupModel order) => CreditTopupModel(
    id: order.id,
    code: order.code,
    status: order.status,
    method: order.method,
    amountVnd: order.amountVnd,
    credits: order.credits,
    bonusCredits: order.bonusCredits,
    expiresAt: _expiry[order.id] ?? order.expiresAt,
    paidAt: order.paidAt,
    sandbox: order.sandbox,
    paymentUrl: order.paymentUrl,
    planPackageId: order.planPackageId,
  );
}

/// Kho giả trả đơn kèm link VNPAY như backend thật
class _VnpayRepository extends MockCreditRepository {
  _VnpayRepository() : super(latency: Duration.zero);

  static const url =
      'https://sandbox.vnpayment.vn/paymentv2/vpcpay.html?vnp_TxnRef=RSMOCK01';

  @override
  Future<CreditTopupModel> createTopup(
    String packageId,
    CreditPayMethod method,
  ) async => _withUrl(await super.createTopup(packageId, method));

  @override
  Future<CreditTopupModel> getTopup(String id) async =>
      _withUrl(await super.getTopup(id));

  CreditTopupModel _withUrl(CreditTopupModel order) => CreditTopupModel(
    id: order.id,
    code: order.code,
    status: order.status,
    method: order.method,
    amountVnd: order.amountVnd,
    credits: order.credits,
    bonusCredits: order.bonusCredits,
    expiresAt: order.expiresAt,
    paidAt: order.paidAt,
    paymentUrl: order.status == TopupStatus.pending ? url : null,
  );
}
