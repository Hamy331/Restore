import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/account/models/account_listing.dart';
import 'package:restore/features/account/views/account/account_view.dart';
import 'package:restore/features/auth/bloc/auth/auth_bloc.dart';
import 'package:restore/features/auth/repositories/auth_repository.dart';
import 'package:restore/features/listings/views/listing_drafts/listing_drafts_view.dart';
import '../../support/fake_account_listings_repository.dart';
import '../../support/page_scroll.dart';
import '../../support/fake_profile_repository.dart';

/// Tab "Hết hạn" và "Nháp" trong Quản lý tin: tin nằm đúng tab, tin nháp mở
/// thẳng bước soạn tiếp qua `/create-listing/drafts?open=<id>`.
void main() {
  late List<Uri> opened;

  Future<void> pumpAccount(
    WidgetTester tester,
    List<AccountListing> extra, {
    Size size = const Size(360, 780),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    opened = [];
    final repository = FakeAccountListingsRepository(extra: extra);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: AccountView(
              profileRepository: FakeProfileRepository(),
              listingsRepository: repository,
            ),
          ),
        ),
        GoRoute(
          path: ListingDraftsView.path,
          builder: (_, state) {
            opened.add(state.uri);
            return const Scaffold(body: Text('drafts-page'));
          },
        ),
      ],
    );
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AuthBloc(MockAuthRepository(latency: Duration.zero)),
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openTab(WidgetTester tester, String label) async {
    // Tab có thể nằm ngoài màn (hàng tab cuộn ngang, trang đã cuộn xuống)
    await tester.ensureVisible(find.text(label));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  ScrollPosition tabScroll(WidgetTester tester) => tester
      .state<ScrollableState>(
        find.descendant(
          of: find.byKey(const ValueKey('account-listing-tabs')),
          matching: find.byType(Scrollable),
        ),
      )
      .position;

  testWidgets('narrow screen: tabs keep their size and scroll sideways', (
    tester,
  ) async {
    await pumpAccount(tester, const []);
    final position = tabScroll(tester);
    expect(position.maxScrollExtent, greaterThan(0));
    expect(position.pixels, 0);

    await openTab(tester, 'ĐÃ BÁN (0)');
    expect(position.pixels, greaterThan(0), reason: 'cuộn tới tab cuối');
    final sold = tester.getRect(find.text('ĐÃ BÁN (0)'));
    expect(sold.left, greaterThanOrEqualTo(0));
    expect(sold.right, lessThanOrEqualTo(360));
    expect(find.text('Chưa có tin đã bán'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide screen: tabs spread across the row without scrolling', (
    tester,
  ) async {
    await pumpAccount(tester, const [], size: const Size(1280, 900));
    expect(tabScroll(tester).maxScrollExtent, 0);
    final bar = tester.getRect(
      find.byKey(const ValueKey('account-listing-tabs')),
    );
    final first = tester.getRect(find.text('ĐANG HIỂN THỊ (3)'));
    final last = tester.getRect(find.text('ĐÃ BÁN (0)'));
    // Khoảng trống chia đều: tab đầu / cuối cách mép hàng như nhau
    expect(
      (first.left - bar.left - (bar.right - last.right)).abs(),
      lessThan(1),
    );
    expect(first.left - bar.left, greaterThan(12));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'expired tab lists only expired listings and offers reactivation',
    (tester) async {
      final now = DateTime.now();
      await pumpAccount(tester, [
        AccountListing(
          id: '301',
          title: 'Nồi chiên không dầu',
          price: 800000,
          category: 'Gia dụng',
          views: 4,
          image: '',
          createdAt: now.subtract(const Duration(days: 70)),
          expiresAt: now.subtract(const Duration(days: 3)),
          status: AccountListingStatus.expired,
        ),
      ]);

      expect(find.text('HẾT HẠN (1)'), findsOneWidget);
      expect(find.text('Nồi chiên không dầu'), findsNothing);

      await openTab(tester, 'HẾT HẠN (1)');
      expect(find.text('Nồi chiên không dầu'), findsOneWidget);
      expect(find.text('Máy ảnh Fujifilm X-T20 kèm kit'), findsNothing);
      final day = DateFormat(
        'dd/MM/yyyy',
      ).format(now.subtract(const Duration(days: 3)));
      expect(find.text('Đã hết hạn $day'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Kích hoạt lại'),
        200,
        scrollable: pageScroll,
      );
      expect(find.text('Kích hoạt lại'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('empty expired and draft tabs show their own message', (
    tester,
  ) async {
    await pumpAccount(tester, const []);
    await openTab(tester, 'HẾT HẠN (0)');
    expect(find.text('Chưa có tin hết hạn'), findsOneWidget);
    await openTab(tester, 'NHÁP (0)');
    expect(find.text('Chưa có tin nháp'), findsOneWidget);
  });

  testWidgets('draft tab opens the draft straight into the composer', (
    tester,
  ) async {
    await pumpAccount(tester, const [
      AccountListing(
        id: 'draft-1',
        title: '',
        price: 0,
        category: '',
        views: 0,
        image: '',
        status: AccountListingStatus.draft,
      ),
      AccountListing(
        id: 'draft 2',
        title: 'Ghế công thái học',
        price: 1200000,
        category: 'Nội thất',
        views: 0,
        image: '',
        status: AccountListingStatus.draft,
      ),
    ]);

    await openTab(tester, 'NHÁP (2)');
    expect(find.text('Chưa có tiêu đề'), findsOneWidget);
    expect(find.text('Ghế công thái học'), findsOneWidget);

    // Bấm cả dòng tin nháp
    await tester.tap(find.byKey(const ValueKey('account-draft-draft-1')));
    await tester.pumpAndSettle();
    expect(find.text('drafts-page'), findsOneWidget);
    expect(opened.single.queryParameters['open'], 'draft-1');

    // Quay lại rồi bấm nút "Soạn tiếp" của tin thứ hai (id có khoảng trắng)
    GoRouter.of(tester.element(find.text('drafts-page'))).pop();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Soạn tiếp').last,
      200,
      scrollable: pageScroll,
    );
    await tester.tap(find.text('Soạn tiếp').last);
    await tester.pumpAndSettle();
    expect(opened.last.queryParameters['open'], 'draft 2');
    expect(tester.takeException(), isNull);
  });
}
