import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/theme/theme.dart';
import 'package:restore/data/models/category_model.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/account/models/profile_models.dart';
import 'package:restore/features/account/repositories/profile_repository.dart';
import 'package:restore/features/listings/bloc/create_listing/create_listing_bloc.dart';
import 'package:restore/features/listings/bloc/create_listing/create_listing_event.dart';
import 'package:restore/features/listings/models/posting_quota.dart';
import 'package:restore/features/listings/repositories/category_repository.dart';
import 'package:restore/features/listings/repositories/listings_repository.dart';
import 'package:restore/features/listings/repositories/posting_quota_repository.dart';
import 'package:restore/features/listings/views/choose_category/choose_category_view.dart';
import 'package:restore/shared/models/localized_text.dart';

import '../../support/fake_profile_repository.dart';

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

const _home = CategoryModel(
  id: 'home',
  name: LocalizedText({'vi': 'Nhà cửa'}),
  description: LocalizedText({}),
  subcategories: [
    SubcategoryModel(id: 'ban-ghe', name: LocalizedText({'vi': 'Bàn ghế'})),
    SubcategoryModel(id: 'quat', name: LocalizedText({'vi': 'Quạt'})),
  ],
);

final _homeQuota = PostingQuota.fromJson({
  'tier': 'PERSONAL',
  'accountType': 'personal',
  'wallet': {'available': 0},
  'total': {'used': 1, 'limit': 30},
  'categories': [
    {
      'categoryId': 'home',
      'used': 1,
      'limit': 30,
      'freeAvailable': true,
      'extraCredits': 9,
      'displayDays': 45,
    },
  ],
  'groups': [
    {
      'groupId': 'home-accessories',
      'name': 'Nội thất',
      'names': {'vi': 'Nội thất', 'en': 'Home & garden'},
      'categoryId': 'home',
      'used': 1,
      'limit': 30,
      'extraCredits': 9,
      'cycleEndsAt': '2026-11-30T17:00:00Z',
      'members': [
        {'subcategoryId': 'ban-ghe'},
        {'subcategoryId': 'quat'},
      ],
    },
  ],
});

class _FixedCategories implements CategoryRepository {
  final List<CategoryModel> value;
  _FixedCategories(this.value);
  @override
  Future<List<CategoryModel>> getCategories() async => value;
}

class _FixedQuota implements PostingQuotaRepository {
  final PostingQuota value;
  _FixedQuota(this.value);
  @override
  Future<PostingQuota> getQuota() async => value;
}

Future<({CreateListingBloc bloc, GoRouter router})> _open(
  WidgetTester tester, {
  List<CategoryModel>? categories,
  PostingQuota? quota,
  Locale locale = const Locale('vi'),
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final bloc =
      CreateListingBloc(
          listingsRepository: _NoListings(),
          categoryRepository: categories == null
              ? _Categories()
              : _FixedCategories(categories),
          postingQuotaRepository: quota == null ? _Quota() : _FixedQuota(quota),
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
    RepositoryProvider<ProfileRepository>(
      create: (_) => _VerifiedProfiles(),
      child: BlocProvider.value(
        value: bloc,
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) => MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.lightTheme,
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  return (bloc: bloc, router: router);
}

/// Người đăng đã xác minh số điện thoại (không hiện hộp mời xác minh)
class _VerifiedProfiles extends FakeProfileRepository {
  @override
  Future<ProfileData> getMe() async => const ProfileData(
    id: 'me',
    fullName: 'Người bán',
    username: 'nguoiban',
    followerCount: 0,
    followingCount: 0,
    ratingAverage: 0,
    phoneVerified: true,
  );
}

void main() {
  testWidgets('cùng danh mục cha hiện lượt theo từng nhóm và ngày Việt Nam', (
    tester,
  ) async {
    await _open(tester);
    expect(find.byIcon(AppIcons.lock), findsNothing);
    await tester.tap(find.text('Xe cộ'));
    await tester.pumpAndSettle();

    // Thẻ tóm tắt ghi tên nhóm và ngày cấp lại một lần; nhóm phụ tùng chờ chọn loại nên chưa hiện
    final summary = find.byKey(const ValueKey('group-quota-summary'));
    expect(summary, findsOneWidget);
    Finder inSummary(String text) =>
        find.descendant(of: summary, matching: find.text(text));
    expect(inSummary('Lượt đăng miễn phí kỳ này'), findsOneWidget);
    expect(inSummary('Ô tô · Xe máy'), findsOneWidget);
    expect(inSummary('Xe đạp'), findsOneWidget);
    expect(inSummary('Cấp lại 1/12'), findsNWidgets(2));
    expect(inSummary('Phụ tùng xe khác'), findsNothing);
    // Danh mục có nhiều nhóm: mỗi dòng có nhãn ngắn, không lặp tên nhóm
    expect(find.text('Đã dùng hết 1 lượt'), findsNWidgets(2));
    expect(find.text('Còn 3/5 lượt'), findsNWidgets(2));
    expect(find.textContaining('lượt · cấp lại'), findsNothing);
    expect(find.byIcon(AppIcons.lock), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tiếng Anh dùng tên nhóm tiếng Anh, không trộn tiếng Việt', (
    tester,
  ) async {
    await _open(
      tester,
      categories: [_home],
      quota: _homeQuota,
      locale: const Locale('en'),
    );
    await tester.tap(find.text('Nhà cửa'));
    await tester.pumpAndSettle();

    final summary = find.byKey(const ValueKey('group-quota-summary'));
    expect(
      find.descendant(of: summary, matching: find.text('Home & garden')),
      findsOneWidget,
    );
    expect(find.text('Nội thất'), findsNothing);
    expect(find.text('Free submissions this period'), findsOneWidget);
    expect(find.text('29/30 left'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('danh mục chỉ có một nhóm thì dòng con không lặp nhãn', (
    tester,
  ) async {
    await _open(tester, categories: [_home], quota: _homeQuota);
    await tester.tap(find.text('Nhà cửa'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('group-quota-summary')), findsOneWidget);
    expect(find.text('Nội thất'), findsOneWidget);
    expect(
      find.text('Còn 29/30 lượt'),
      findsOneWidget,
      reason: 'chỉ ở thẻ tóm tắt',
    );
    expect(find.text('Bàn ghế'), findsOneWidget);
    expect(find.text('Quạt'), findsOneWidget);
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
