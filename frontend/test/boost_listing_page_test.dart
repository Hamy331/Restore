import 'package:go_router/go_router.dart';
import 'package:restore/modules/professional/views/professional/professional_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/modules/boost/models/listing_promotion.dart';
import 'package:restore/modules/boost/repositories/promotion_repository.dart';
import 'package:restore/modules/boost/views/boost_listing/boost_listing_view.dart';
import 'package:restore/modules/listings/repositories/listings_repository.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';

/// Đếm số lần gọi và cho chờ khi đẩy tin, để thử bấm liên tục
class _CountingRepository extends MockPromotionRepository {
  _CountingRepository({
    super.freeLeft,
    this.visible = true,
    this.professional = true,
  }) : super(latency: Duration.zero);

  final bool visible;
  final bool professional;
  final List<int> boostDays = [];
  int boosts = 0;
  final List<String> features = [];
  Duration boostDelay = Duration.zero;
  Duration featureDelay = Duration.zero;

  @override
  Future<ListingPromotion> overview(String listingId) async {
    final value = await super.overview(listingId);
    if (visible && professional) return value;
    return ListingPromotion(
      listingId: value.listingId,
      title: value.title,
      promotable: visible,
      featureProfessional: professional,
      boostOptions: value.boostOptions,
      featureOptions: value.featureOptions,
      available: value.available,
      boostCredits: value.boostCredits,
    );
  }

  @override
  Future<BoostResult> boost(String listingId, {int days = 1}) async {
    boosts++;
    boostDays.add(days);
    await Future<void>.delayed(boostDelay);
    return super.boost(listingId, days: days);
  }

  @override
  Future<DateTime?> feature(String listingId, String packageId) async {
    features.add(packageId);
    await Future<void>.delayed(featureDelay);
    return super.feature(listingId, packageId);
  }
}

Future<void> _pump(WidgetTester tester, PromotionRepository repository) async {
  tester.view.physicalSize = const Size(400, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) =>
            BoostListingView(listingId: 'l1', repository: repository),
      ),
      GoRoute(
        path: ProfessionalView.path,
        builder: (_, _) =>
            const Scaffold(body: Text('professional-destination')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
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
  );
  await tester.pumpAndSettle();
}

String _balance(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const ValueKey('promo-balance'))).data!;

void main() {
  testWidgets('free boost asks first, then shows running state and history', (
    tester,
  ) async {
    final repository = _CountingRepository();
    await _pump(tester, repository);
    expect(find.text('Quảng bá tin'), findsOneWidget);
    expect(_balance(tester), '40 xu');
    // Chưa quảng bá lần nào: ẩn lịch sử; tin đang ở trang 4/6 của danh mục
    expect(find.byKey(const ValueKey('promo-history')), findsNothing);
    expect(find.text('Trang 4'), findsOneWidget);
    expect(
      find.text('Tin đang ở trang 4/6 trong mục Điện thoại.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('promo-boost-button')));
    await tester.pumpAndSettle();
    expect(repository.boosts, 0, reason: 'phải hỏi lại trước');
    await tester.tap(find.byKey(const ValueKey('promo-confirm')));
    await tester.pumpAndSettle();

    expect(repository.boosts, 1);
    expect(find.text('Đã đẩy tin lên đầu'), findsOneWidget);
    expect(find.textContaining('Đẩy lại sau'), findsOneWidget);
    expect(find.byKey(const ValueKey('promo-chip-boost')), findsOneWidget);
    expect(find.text('Đẩy tin 24 giờ'), findsOneWidget);
    expect(find.text('Lượt tặng'), findsOneWidget);
    expect(_balance(tester), '40 xu');
    // Đã đẩy: tin lên trang đầu
    expect(find.text('Trang 1'), findsOneWidget);

    // Đang chạy: nút bị khoá
    await tester.tap(find.byKey(const ValueKey('promo-boost-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('promo-confirm')), findsNothing);
    expect(tester.takeException(), isNull);
    // Chờ toast tự đóng để không còn Timer treo khi test kết thúc
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets(
    'Spotlight starts at 24 hours, then permits appended extensions',
    (tester) async {
      final repository = _CountingRepository();
      await _pump(tester, repository);
      expect(
        find.byKey(const ValueKey('promo-option-featured-1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('promo-option-featured-3')),
        findsNothing,
      );
      await tester.tap(find.byKey(const ValueKey('promo-feature-button')));
      await tester.pumpAndSettle();
      expect(find.text('Ví còn 32 xu sau khi trả.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('promo-confirm')));
      await tester.pumpAndSettle();
      final firstEnd = (await tester.runAsync(
        () => repository.overview('l1'),
      ))!.featureRunningUntil!;
      expect(find.text('+3 ngày'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const ValueKey('promo-option-featured-3')),
      );
      await tester.tap(find.byKey(const ValueKey('promo-option-featured-3')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('promo-feature-button')),
      );
      await tester.tap(find.byKey(const ValueKey('promo-feature-button')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Gia hạn thêm 3 ngày ·'), findsOneWidget);
      expect(find.text('Ví còn 9 xu sau khi trả.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('promo-confirm')));
      await tester.pumpAndSettle();
      expect(repository.features, ['featured-1', 'featured-3']);
      final value = (await tester.runAsync(() => repository.overview('l1')))!;
      expect(value.featureRunningUntil, firstEnd.add(const Duration(days: 3)));
      expect(value.available, 9);
      expect(tester.takeException(), isNull);
      // Chờ toast tự đóng để không còn Timer treo khi test kết thúc
      await tester.pump(const Duration(seconds: 4));
    },
  );

  testWidgets('buying Spotlight shows loading only on the Spotlight button', (
    tester,
  ) async {
    final repository = _CountingRepository()
      ..featureDelay = const Duration(seconds: 1);
    await _pump(tester, repository);
    final featureButton = find.byKey(const ValueKey('promo-feature-button'));
    await tester.ensureVisible(featureButton);
    await tester.tap(featureButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('promo-confirm')));
    await tester.pump(const Duration(milliseconds: 100));

    Finder loadingIn(String key) => find.descendant(
      of: find.byKey(ValueKey(key)),
      matching: find.byType(AppLoadingIndicator),
    );
    expect(loadingIn('promo-feature-button'), findsOneWidget);
    expect(loadingIn('promo-boost-button'), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(repository.features, ['featured-1']);
    expect(loadingIn('promo-feature-button'), findsNothing);
    expect(tester.takeException(), isNull);
    // Chờ toast tự đóng để không còn Timer treo khi test kết thúc
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('paid 72-hour Bump preserves the free 24-hour allowance', (
    tester,
  ) async {
    final repository = _CountingRepository();
    await _pump(tester, repository);
    await tester.tap(find.byKey(const ValueKey('promo-bump-3')));
    await tester.pumpAndSettle();
    expect(find.text('Đẩy tin · 11 xu'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('promo-boost-button')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bump 72 giờ ·'), findsOneWidget);
    expect(find.text('Ví còn 29 xu sau khi trả.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('promo-confirm')));
    await tester.pumpAndSettle();
    expect(repository.boostDays, [3]);
    final value = (await tester.runAsync(() => repository.overview('l1')))!;
    expect(value.boostFreeLeft, 1);
    expect(value.history.single.durationDays, 3);
    expect(value.history.single.free, isFalse);
    // Lịch sử ghi đúng gói đã mua, không phải luôn "24 giờ"
    final history = find.byKey(const ValueKey('promo-history'));
    await tester.ensureVisible(history);
    expect(
      find.descendant(of: history, matching: find.text('Đẩy tin 3 ngày')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: history, matching: find.text('Đẩy tin 24 giờ')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
    // Chờ toast tự đóng để không còn Timer treo khi test kết thúc
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('Personal sees a Professional invitation and can still Bump', (
    tester,
  ) async {
    final repository = _CountingRepository(professional: false);
    await _pump(tester, repository);
    expect(find.byKey(const ValueKey('promo-boost-button')), findsOneWidget);
    expect(find.byKey(const ValueKey('promo-feature-button')), findsNothing);
    expect(
      find.textContaining('Spotlight dành cho tài khoản chuyên nghiệp còn hạn.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Tài khoản chuyên nghiệp'));
    await tester.pumpAndSettle();
    expect(find.text('professional-destination'), findsOneWidget);
    expect(repository.features, isEmpty);
  });

  testWidgets('paid boost: tapping confirm twice sends one request', (
    tester,
  ) async {
    final repository = _CountingRepository(freeLeft: 0)
      ..boostDelay = const Duration(milliseconds: 300);
    await _pump(tester, repository);
    expect(find.text('Đẩy tin · 4 xu'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('promo-boost-button')));
    await tester.pumpAndSettle();
    final confirm = find.byKey(const ValueKey('promo-confirm'));
    await tester.tap(confirm);
    await tester.tap(confirm, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(
      find.byKey(const ValueKey('promo-boost-button')),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(repository.boosts, 1);
    expect(_balance(tester), '36 xu');
    expect(tester.takeException(), isNull);
    // Chờ toast tự đóng để không còn Timer treo khi test kết thúc
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('hidden listing shows a notice instead of the offers', (
    tester,
  ) async {
    await _pump(tester, _CountingRepository(visible: false));
    expect(find.byKey(const ValueKey('boost-not-promotable')), findsOneWidget);
    expect(find.byKey(const ValueKey('promo-boost-card')), findsNothing);
    expect(find.byKey(const ValueKey('promo-feature-card')), findsNothing);
  });

  test('parses the promotion API response', () {
    final value = ListingPromotion.fromJson({
      'listingId': 'a',
      'title': 'Tủ',
      'price': '900000',
      'image': null,
      'status': 'AVAILABLE',
      'promotable': true,
      'available': 11,
      'discountPercent': 20,
      'boost': {
        'credits': 4,
        'options': [
          {'days': 1, 'credits': 4},
          {'days': 3, 'credits': 17},
          {'days': 7, 'credits': 39},
        ],
        'free': false,
        'freeLeft': 0,
        'freePerMonth': 5,
        'runningUntil': '2026-11-12T09:00:00.000Z',
      },
      'feature': {
        'professional': true,
        'discountPercent': 7,
        'runningUntil': null,
        'options': [
          {
            'packageId': 'featured-1',
            'durationDays': 1,
            'credits': 8,
            'kind': 'START',
          },
        ],
      },
      'history': [
        {
          'id': 'p1',
          'kind': 'BUMP',
          'packageId': 'bump-1',
          'durationDays': 1,
          'source': 'INCLUDED',
          'startsAt': '2026-11-11T09:00:00.000Z',
          'endsAt': '2026-11-12T09:00:00.000Z',
        },
      ],
    });
    expect(value.price, 900000);
    expect(value.boostCost, 4);
    expect(value.boostOptions.map((o) => o.credits), [4, 17, 39]);
    expect(value.featureProfessional, isTrue);
    expect(value.featureDiscountPercent, 7);
    expect(value.featureOptions.single.kind, 'START');
    expect(value.boostRunningUntil, isNotNull);
    expect(value.featureRunningUntil, isNull);
    expect(value.featureOptions.single.credits, 8);
    expect(value.history.single.kind, PromotionKind.bump);
    expect(value.history.single.free, isTrue);
  });
}
