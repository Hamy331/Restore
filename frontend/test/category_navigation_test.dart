import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/data/models/category_model.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/modules/category_detail/bloc/category_detail_state.dart';
import 'package:restore/modules/category_detail/repositories/category_listings_repository.dart';
import 'package:restore/modules/category_detail/views/category_detail/category_detail_view.dart';
import 'package:restore/modules/listings/data/listing_mock_data.dart';
import 'package:restore/modules/listings/repositories/category_repository.dart';
import 'package:restore/shared/models/listing_filter.dart';
import 'package:restore/shared/widgets/filter/listing_chip_filter_bar.dart';

/// Trang danh mục trên điện thoại: bỏ lọc danh mục và quay lại không được
/// văng ra khỏi trang, mà về trang mọi danh mục để chọn danh mục cha khác
void main() {
  final l10n = lookupAppLocalizations(const Locale('vi'));
  final pets = CategoryModel.fromJson(
    ListingMockData.categories.firstWhere((json) => json['id'] == 'pets'),
  );
  const petsName = 'Thú cưng';

  /// Home giả có một nút mở trang Thú cưng như dải danh mục ở Home
  GoRouter router() => GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/home',
        builder: (context, _) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => context.push(
                CategoryDetailView.location(pets.id),
                extra: pets,
              ),
              child: const Text('home'),
            ),
          ),
        ),
      ),
      // Giống route thật trong app_router, chỉ thay nguồn dữ liệu bằng mẫu
      GoRoute(
        path: CategoryDetailView.path,
        builder: (_, state) => CategoryDetailView(
          categoryId: state.pathParameters['id']!,
          subcategoryId: state.uri.queryParameters['sub'],
          fromSearch: state.uri.queryParameters['from'] == 'search',
          fromAll: state.uri.queryParameters['from'] == 'all',
          category: state.extra is CategoryModel
              ? state.extra! as CategoryModel
              : null,
          filter: state.extra is ListingFilter
              ? state.extra! as ListingFilter
              : null,
          repository: MockCategoryListingsRepository(latency: Duration.zero),
          categoryRepository: MockCategoryRepository(latency: Duration.zero),
        ),
      ),
    ],
  );

  Future<GoRouter> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final appRouter = router();
    addTearDown(appRouter.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: appRouter,
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    );
    await tester.pumpAndSettle();
    return appRouter;
  }

  /// Trang trên cùng (kể cả trang đã push), không phải URL gốc
  String pathOf(GoRouter router) =>
      router.routerDelegate.currentConfiguration.last.matchedLocation;

  /// Mở trang Thú cưng từ Home
  Future<void> openPets(WidgetTester tester) async {
    await tester.tap(find.text('home'));
    await tester.pumpAndSettle();
  }

  Finder categoryChip(String label) => find.descendant(
    of: find.byType(ListingChipFilterBar),
    matching: find.widgetWithText(ListingBarChip, label),
  );

  Future<void> tapChipClose(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: categoryChip(label),
        matching: find.byIcon(AppIcons.close),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapBack(WidgetTester tester) async {
    await tester.tap(find.byTooltip(l10n.back).first);
    await tester.pumpAndSettle();
  }

  /// Chạm chip "Danh mục" rồi chọn danh mục cha [name] trong bảng chọn
  Future<void> pickParent(WidgetTester tester, String name) async {
    await tester.tap(categoryChip(l10n.listingFilterCategory));
    await tester.pumpAndSettle();
    expect(find.text(l10n.categoryPickerTitle), findsWidgets);
    await tester.tap(find.text(name).last);
    await tester.pumpAndSettle();
  }

  testWidgets('× on the category chip stays on a listing of all categories', (
    tester,
  ) async {
    final app = await pumpApp(tester);
    await openPets(tester);
    expect(pathOf(app), '/categories/pets');
    expect(categoryChip(petsName), findsOneWidget);

    await tapChipClose(tester, petsName);

    // Vẫn ở trang tin, chỉ bỏ lọc danh mục: chip trở về "Danh mục"
    expect(
      pathOf(app),
      '/categories/${CategoryDetailState.allCategoriesId}',
    );
    expect(find.text('home'), findsNothing);
    expect(categoryChip(l10n.listingFilterCategory), findsOneWidget);
    expect(categoryChip(petsName), findsNothing);

    // Chip "Danh mục" mở thẳng danh sách danh mục cha
    await pickParent(tester, petsName);
    expect(pathOf(app), '/categories/pets');

    // Quay lại thì về trang mọi danh mục (bảng chọn danh mục cha), không
    // về Home
    await tapBack(tester);
    expect(
      pathOf(app),
      '/categories/${CategoryDetailState.allCategoriesId}',
    );
    expect(categoryChip(l10n.listingFilterCategory), findsOneWidget);

    // Trang mọi danh mục quay lại mới về Home
    await tapBack(tester);
    expect(pathOf(app), '/home');
  });

  testWidgets('back from a category opened on Home shows all categories', (
    tester,
  ) async {
    final app = await pumpApp(tester);
    await openPets(tester);

    await tapBack(tester);
    expect(
      pathOf(app),
      '/categories/${CategoryDetailState.allCategoriesId}',
    );
    expect(categoryChip(l10n.listingFilterCategory), findsOneWidget);

    await tapBack(tester);
    expect(pathOf(app), '/home');
  });

  testWidgets('system back follows the same path as the back button', (
    tester,
  ) async {
    final app = await pumpApp(tester);
    await openPets(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(
      pathOf(app),
      '/categories/${CategoryDetailState.allCategoriesId}',
    );
  });

  testWidgets('"All categories" in the picker drops the category filter', (
    tester,
  ) async {
    final app = await pumpApp(tester);
    await openPets(tester);

    // Chip Thú cưng mở danh mục con; ← trong bảng ra danh sách danh mục cha,
    // nay có thêm dòng "Tất cả danh mục"
    await tester.tap(categoryChip(petsName));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byIcon(AppIcons.back),
      ),
    );
    await tester.pumpAndSettle();
    final allRow = find.descendant(
      of: find.byType(ListView),
      matching: find.text(l10n.categoryPickerTitle),
    );
    expect(allRow, findsOneWidget);
    await tester.tap(allRow);
    await tester.pumpAndSettle();

    expect(
      pathOf(app),
      '/categories/${CategoryDetailState.allCategoriesId}',
    );
    expect(categoryChip(l10n.listingFilterCategory), findsOneWidget);
  });

  testWidgets('× on a category opened from all categories returns there', (
    tester,
  ) async {
    final app = await pumpApp(tester);
    await openPets(tester);
    await tapChipClose(tester, petsName);
    await pickParent(tester, petsName);
    expect(pathOf(app), '/categories/pets');

    await tapChipClose(tester, petsName);
    expect(
      pathOf(app),
      '/categories/${CategoryDetailState.allCategoriesId}',
    );
    // Trang mọi danh mục cũ được giữ (không chồng thêm trang): quay lại là
    // về Home
    await tapBack(tester);
    expect(pathOf(app), '/home');
  });
}
