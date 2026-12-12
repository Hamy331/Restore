import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/boost/models/listing_promotion.dart';
import 'package:restore/features/boost/repositories/promotion_repository.dart';
import 'package:restore/features/boost/widgets/listing_placement_view.dart';
import 'package:restore/features/listings/views/product_detail/widgets/product_detail_placement.dart';

Widget _wrap(Widget child) => MaterialApp(
  locale: const Locale('vi'),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: const [Locale('en'), Locale('vi')],
  home: Scaffold(
    body: Padding(padding: const EdgeInsets.all(16), child: child),
  ),
);

/// Không có vị trí: tin đang ẩn / chờ duyệt
class _NoPlacement extends MockPromotionRepository {
  _NoPlacement() : super(latency: Duration.zero);

  @override
  Future<ListingPlacement?> placement(String listingId) async => null;
}

void main() {
  testWidgets('chủ tin thấy tin đang ở trang mấy và bấm Đẩy tin', (
    tester,
  ) async {
    var boosts = 0;
    await tester.pumpWidget(
      _wrap(
        ProductDetailPlacement(
          listingId: 'l1',
          repository: MockPromotionRepository(latency: Duration.zero),
          onBoost: () => boosts++,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Vị trí tin đăng'), findsOneWidget);
    expect(find.text('Trang 4'), findsOneWidget);
    expect(
      find.text('Tin đang ở trang 4/6 trong mục Điện thoại.'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('placement-boost')));
    expect(boosts, 1);
  });

  testWidgets('tin ở trang đầu thì không gợi ý đẩy tin', (tester) async {
    await tester.pumpWidget(
      _wrap(
        ListingPlacementView(
          placement: const ListingPlacement(
            categoryName: 'Xe cộ',
            rank: 3,
            total: 14,
            page: 1,
            pages: 2,
          ),
          onBoost: () {},
        ),
      ),
    );
    expect(find.text('Trang 1'), findsOneWidget);
    expect(find.byKey(const ValueKey('placement-boost')), findsNothing);
  });

  testWidgets('không có vị trí thì ẩn cả khối', (tester) async {
    await tester.pumpWidget(
      _wrap(
        ProductDetailPlacement(
          listingId: 'l1',
          repository: _NoPlacement(),
          onBoost: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('listing-placement')), findsNothing);
    expect(find.text('Vị trí tin đăng'), findsNothing);
  });
}
