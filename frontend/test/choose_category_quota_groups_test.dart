import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/theme/theme.dart';
import 'package:restore/data/models/category_model.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/modules/listings/bloc/create_listing/create_listing_bloc.dart';
import 'package:restore/modules/listings/bloc/create_listing/create_listing_event.dart';
import 'package:restore/modules/listings/models/posting_quota.dart';
import 'package:restore/modules/listings/repositories/category_repository.dart';
import 'package:restore/modules/listings/repositories/listings_repository.dart';
import 'package:restore/modules/listings/repositories/posting_quota_repository.dart';
import 'package:restore/modules/listings/views/choose_category/choose_category_view.dart';
import 'package:restore/shared/models/localized_text.dart';

const _vehicles = CategoryModel(
  id: 'vehicles',
  name: LocalizedText({'vi': 'Xe cộ'}),
  description: LocalizedText({}),
  subcategories: [
    SubcategoryModel(id: 'o-to', name: LocalizedText({'vi': 'Ô tô'})),
    SubcategoryModel(id: 'xe-dap', name: LocalizedText({'vi': 'Xe đạp'})),
    SubcategoryModel(
      id: 'phu-tung-xe',
      name: LocalizedText({'vi': 'Phụ tùng xe'}),
    ),
  ],
);

class _Categories implements CategoryRepository {
  @override
  Future<List<CategoryModel>> getCategories() async => [_vehicles];
}

class _Quota implements PostingQuotaRepository {
  @override
  Future<PostingQuota> getQuota() async => PostingQuota.fromJson({
    'tier': 'PERSONAL',
    'accountType': 'personal',
    'wallet': {'available': 80},
    // Tổng cũ không được khóa cả chuyên mục khi API đã có nhóm mặt hàng.
    'total': {'used': 99, 'limit': 99},
    'categories': [
      {
        'categoryId': 'vehicles',
        'used': 99,
        'limit': 99,
        'freeAvailable': false,
        'blockedBy': 'TOTAL',
        'extraCredits': 77,
        'displayDays': 30,
      },
    ],
    'groups': [
      {
        'groupId': 'vehicles-main',
        'name': 'Ô tô · Xe máy',
        'categoryId': 'vehicles',
        'used': 1,
        'limit': 1,
        'extraCredits': 20,
        'cycleEndsAt': '2026-11-30T17:00:00Z',
        'members': [
          {'subcategoryId': 'o-to'},
        ],
      },
      {
        'groupId': 'bicycles',
        'name': 'Xe đạp',
        'categoryId': 'vehicles',
        'used': 2,
        'limit': 5,
        'extraCredits': 20,
        'cycleEndsAt': '2026-11-30T17:00:00Z',
        'members': [
          {'subcategoryId': 'xe-dap'},
        ],
      },
      {
        'groupId': 'other-vehicle-parts',
        'name': 'Phụ tùng xe khác',
        'categoryId': 'vehicles',
        'used': 12,
        'limit': 12,
        'cycleMonths': 3,
        'extraCredits': 20,
        'cycleEndsAt': '2026-12-31T17:00:00Z',
        'members': [
          {'subcategoryId': 'phu-tung-xe'},
        ],
      },
      {
        'groupId': 'car-parts',
        'name': 'Phụ tùng ô tô',
        'categoryId': 'vehicles',
        'used': 2,
        'limit': 25,
        'extraCredits': 20,
        'cycleEndsAt': '2026-11-30T17:00:00Z',
        'members': [
          {
            'subcategoryId': 'phu-tung-xe',
            'attributeKey': 'part_type',
            'attributeValue': 'car',
          },
        ],
      },
    ],
  });
}

/// Màn chọn danh mục chỉ đọc danh mục và hạn mức, không gọi kho tin đăng.
class _NoListings implements ListingsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('Không được gọi kho tin đăng trong test này');
}

Future<({CreateListingBloc bloc, GoRouter router})> _open(
  WidgetTester tester,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final bloc =
      CreateListingBloc(
          listingsRepository: _NoListings(),
          categoryRepository: _Categories(),
          postingQuotaRepository: _Quota(),
        )
        ..add(const CategoriesRequested())
        ..add(const PostingQuotaRequested());
  final router = GoRouter(
    initialLocation: '/create-listing/category',
    routes: [
      GoRoute(
        path: '/create-listing/category',
        builder: (_, _) => const ChooseCategoryView(),
      ),
      GoRoute(
        path: '/create-listing/details',
        builder: (_, _) => const Scaffold(body: Text('Bước thông tin')),
      ),
    ],
  );
  addTearDown(bloc.close);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    BlocProvider.value(
      value: bloc,
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.lightTheme,
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  return (bloc: bloc, router: router);
}

void main() {
  testWidgets('cùng danh mục cha hiện lượt theo từng nhóm và ngày Việt Nam', (
    tester,
  ) async {
    await _open(tester);
    expect(find.byIcon(AppIcons.lock), findsNothing);
    await tester.tap(find.text('Xe cộ'));
    await tester.pumpAndSettle();

    expect(
      find.text('Ô tô · Xe máy: còn 0/1 lượt · cấp lại 1/12'),
      findsOneWidget,
    );
    expect(find.text('Xe đạp: còn 3/5 lượt · cấp lại 1/12'), findsOneWidget);
    expect(find.byIcon(AppIcons.lock), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chọn nhóm hết lượt dùng đúng giá xu thay vì tổng chuyên mục', (
    tester,
  ) async {
    final app = await _open(tester);
    await tester.tap(find.text('Xe cộ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ô tô'));
    await tester.pumpAndSettle();

    expect(find.text('Đăng tin này với 20 xu'), findsOneWidget);
    expect(find.text('Tiếp tục · 20 xu'), findsOneWidget);
    expect(find.text('Lượt được cấp lại ngày 1/12'), findsOneWidget);
    expect(find.textContaining('77 xu'), findsNothing);
    await tester.tap(find.text('Tiếp tục · 20 xu'));
    await tester.pumpAndSettle();

    expect(find.text('Bước thông tin'), findsOneWidget);
    expect(app.bloc.state.draft.subcategoryId, 'o-to');
    expect(tester.takeException(), isNull);
  });

  testWidgets('chưa chọn loại phụ tùng không chặn theo nhóm mặc định đã hết', (
    tester,
  ) async {
    final app = await _open(tester);
    await tester.tap(find.text('Xe cộ'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Chọn loại phụ tùng ở bước tiếp theo để xem đúng nhóm hạn mức.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Phụ tùng xe'));
    await tester.pumpAndSettle();

    expect(find.text('Bước thông tin'), findsOneWidget);
    expect(find.text('Nhóm mặt hàng đã hết lượt'), findsNothing);
    expect(app.bloc.state.draft.subcategoryId, 'phu-tung-xe');
    expect(tester.takeException(), isNull);
  });

  testWidgets('đổi loại phụ tùng cập nhật banner từ chu kỳ tháng sang quý', (
    tester,
  ) async {
    final app = await _open(tester);
    app.bloc.add(const CategorySelected('vehicles', 'phu-tung-xe'));
    await tester.pumpAndSettle();
    app.bloc.add(const AttributeChanged('part_type', 'car'));
    await tester.pumpAndSettle();
    expect(
      find.text('Phụ tùng ô tô: còn 23/25 lượt · cấp lại 1/12'),
      findsOneWidget,
    );

    app.bloc.add(const AttributeChanged('part_type', 'motorbike'));
    await tester.pumpAndSettle();
    expect(
      find.text('Phụ tùng xe khác: còn 0/12 lượt · cấp lại 1/1'),
      findsOneWidget,
    );
    expect(
      find.text('Phụ tùng ô tô: còn 23/25 lượt · cấp lại 1/12'),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
}
