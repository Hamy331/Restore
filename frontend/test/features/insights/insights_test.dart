import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/insights/models/seller_insights.dart';
import 'package:restore/features/insights/repositories/insights_repository.dart';
import 'package:restore/features/insights/views/insights/insights_view.dart';
import 'package:restore/features/insights/views/insights/widgets/insight_views_chart.dart';
import '../../fakes/insights/mock_insights_repository.dart';

Future<void> _pump(
  WidgetTester tester, {
  InsightsRepository? repository,
}) async {
  tester.view.physicalSize = const Size(400, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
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
      home: InsightsView(
        repository:
            repository ?? MockInsightsRepository(latency: Duration.zero),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  _englishPlurals();
  testWidgets(
    'shows fixed full-week periods, opens, top listings, keywords and Feeds',
    (tester) async {
      await _pump(tester);
      expect(find.text('Thống kê'), findsOneWidget);
      expect(find.byKey(const ValueKey('ins-kpi-views')), findsOneWidget);
      expect(find.textContaining('Tăng'), findsWidgets);
      expect(find.byKey(const ValueKey('ins-kpi-saves')), findsOneWidget);
      expect(find.byKey(const ValueKey('ins-kpi-chats')), findsOneWidget);
      expect(find.byKey(const ValueKey('ins-bar-6')), findsOneWidget);
      expect(find.byKey(const ValueKey('ins-bar-7')), findsNothing);
      expect(find.byKey(const ValueKey('ins-period')), findsOneWidget);
      // Tổng quan: tin sắp hết hạn và tình trạng tin
      expect(find.text('1 tin hết hạn trong 7 ngày tới'), findsOneWidget);
      expect(find.byKey(const ValueKey('ins-status')), findsOneWidget);
      expect(find.byKey(const ValueKey('ins-top-l1')), findsNothing);

      expect(find.text('Chạm vào cột để xem từng ngày'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('ins-bar-0')));
      await tester.pump();
      expect(find.textContaining('lượt mở'), findsWidgets);
      expect(find.text('Chạm vào cột để xem từng ngày'), findsNothing);
      expect(find.text('30 ngày'), findsNothing);

      await tester.tap(find.text('Tin đăng'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ins-top-l1')), findsOneWidget);

      await tester.tap(find.text('Người mua'));
      await tester.pumpAndSettle();
      expect(find.text('Đang tăng'), findsOneWidget);
      expect(find.byKey(const ValueKey('ins-feed-p1')), findsOneWidget);
      expect(find.byKey(const ValueKey('ins-ask-shop')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Personal sees lifetime opens and Professional invitation only', (
    tester,
  ) async {
    await _pump(
      tester,
      repository: _FixedInsights(
        const SellerInsights(
          days: 7,
          listingViews: [
            InsightListing(id: 'a', title: 'Tủ gỗ', totalViews: 81),
            InsightListing(id: 'b', title: ' ', totalViews: 1),
          ],
        ),
      ),
    );
    expect(find.text('81 lượt mở'), findsOneWidget);
    expect(find.text('Chưa có tiêu đề'), findsOneWidget);
    expect(find.byKey(const ValueKey('ins-period')), findsNothing);
    expect(find.byKey(const ValueKey('ins-kpi-views')), findsNothing);
    expect(find.text('Tài khoản chuyên nghiệp'), findsWidgets);
  });
  testWidgets(
    'partial search collection hides growth and zero previous opens shows absolute gain',
    (tester) async {
      await _pump(
        tester,
        repository: _FixedInsights(
          const SellerInsights(
            days: 7,
            professional: true,
            views: InsightMetric(12, 0),
            viewsComparisonAvailable: true,
            keywords: [InsightKeyword(keyword: 'Ghế', users: 3, growing: true)],
          ),
        ),
      );
      expect(find.text('Tăng 12 lượt so với kỳ trước'), findsOneWidget);
      // Không có tin sắp hết hạn thì không hiện cảnh báo
      expect(find.byKey(const ValueKey('ins-expiring')), findsNothing);
      await tester.tap(find.text('Người mua'));
      await tester.pumpAndSettle();
      expect(find.text('Ghế'), findsOneWidget);
      expect(find.text('Đang tăng'), findsNothing);
      expect(find.textContaining('Chưa đo đủ'), findsWidgets);
    },
  );

  test('change vs previous period and nice axis max', () {
    expect(const InsightMetric(120, 100).changePercent, 20);
    expect(const InsightMetric(50, 100).changePercent, -50);
    expect(const InsightMetric(5, 0).changePercent, isNull);
    expect(InsightViewsChart.niceMax(0), 1);
    expect(InsightViewsChart.niceMax(7), 10);
    expect(InsightViewsChart.niceMax(23), 50);
    expect(InsightViewsChart.niceMax(100), 100);
  });

  test('parses GET /listings/insights', () {
    final value = SellerInsights.fromJson({
      'days': 7,
      'totals': {
        'views': 30,
        'viewsPrev': 20,
        'saves': 3,
        'savesPrev': 0,
        'chats': 2,
        'chatsPrev': 4,
      },
      'listings': {
        'active': 3,
        'pending': 1,
        'hidden': 0,
        'sold': 2,
        'expiringSoon': 1,
      },
      'promotions': {'boosts': 2, 'features': 1},
      'daily': [
        {'date': '2026-11-11', 'views': 5, 'saves': 1},
      ],
      'top': [
        {
          'id': 'a',
          'title': 'Tủ',
          'price': '900000',
          'image': null,
          'views': 5,
          'saves': 1,
          'totalViews': 40,
          'bumpUntil': '2030-01-01T00:00:00.000Z',
        },
      ],
    });
    expect(value.views.changePercent, 50);
    expect(value.chats.changePercent, -50);
    expect(value.daily.single.date, DateTime(2026, 11, 11));
    expect(value.top.single.isPromotedAt(DateTime(2026, 11, 11)), isTrue);
    expect([value.sold, value.expiringSoon, value.boosts], [2, 1, 2]);
  });
}

class _FixedInsights implements InsightsRepository {
  const _FixedInsights(this.value);
  final SellerInsights value;
  @override
  Future<SellerInsights> load(int days) async => value;
}

void _englishPlurals() {
  test('English counts use the singular for one', () async {
    final l = await AppLocalizations.delegate.load(const Locale('en'));
    expect(l.insOpenCount(1), '1 open');
    expect(l.insOpenCount(5), '5 opens');
    expect(l.insAbsoluteIncrease(1), 'Up 1 from the previous period');
    expect(l.insSaveCount(1), '1 save');
    expect(l.insSaveCount(3), '3 saves');
  });
}
