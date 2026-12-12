import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/data/models/category_model.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/account/bloc/account_listings/account_listings_cubit.dart';
import 'package:restore/features/account/models/account_listing.dart';
import 'package:restore/features/account/views/account/widgets/listing_lifecycle_actions.dart';
import 'package:restore/features/credits/views/credit_topup/credit_topup_view.dart';
import 'package:restore/features/listings/models/posting_quota.dart';

import '../../support/fake_account_listings_repository.dart';

AccountListing _expiredCarPart() => AccountListing(
  id: 'car-part',
  title: 'Gương ô tô đã qua sử dụng',
  price: 250000,
  category: 'Xe cộ',
  categoryId: 'vehicles',
  subcategoryId: 'phu-tung-xe',
  attributes: const {'part_type': 'car'},
  views: 5,
  image: '',
  status: AccountListingStatus.hidden,
  expiresAt: DateTime.now().subtract(const Duration(days: 1)),
);

class _QuotaFailureRepository extends FakeAccountListingsRepository {
  _QuotaFailureRepository({
    required AccountListing item,
    required this.categoryFails,
    this.quotaFails = true,
  }) : super(extra: [item]);

  final bool categoryFails;
  final bool quotaFails;
  final changed = <(String, AccountListingStatus, bool)>[];

  @override
  Future<void> changeStatus(
    String id,
    AccountListingStatus status, {
    bool payWithCredits = false,
  }) async {
    changed.add((id, status, payWithCredits));
    throw AccountListingActionException(
      AccountListingActionException.postingLimitReached,
      details: {
        'categoryId': 'vehicles',
        if (quotaFails) ...{
          'groupId': 'car-parts',
          'groupName': 'Phụ tùng ô tô',
          'used': 25,
          'limit': 25,
          'cycleEndsAt': '2026-11-30T17:00:00.000Z',
          'extraCredits': 17,
        },
        'available': 3,
      },
    );
  }

  @override
  Future<PostingQuota> postingQuota() async {
    if (quotaFails) throw StateError('Không tải được hạn mức');
    return PostingQuota.fromJson({
      'wallet': {'available': 3},
      'categories': [
        {'categoryId': 'vehicles', 'limit': 37, 'extraCredits': 5},
      ],
      'groups': [
        {
          'groupId': 'other-parts',
          'name': 'Phụ tùng xe còn lại',
          'categoryId': 'vehicles',
          'used': 12,
          'limit': 12,
          'extraCredits': 5,
          'members': [
            {'subcategoryId': 'phu-tung-xe'},
          ],
        },
        {
          'groupId': 'car-parts',
          'name': 'Phụ tùng ô tô',
          'categoryId': 'vehicles',
          'used': 25,
          'limit': 25,
          'extraCredits': 17,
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

  @override
  Future<CategoryModel?> category(String id) async {
    if (categoryFails) throw StateError('Không tải được danh mục');
    return null;
  }
}

Future<GoRouter> _pumpReactivation(
  WidgetTester tester,
  AccountListing item,
  _QuotaFailureRepository repository,
  List<int?> topUps,
) async {
  tester.view.physicalSize = const Size(400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  final cubit = AccountListingsCubit(repository);
  await cubit.load();
  addTearDown(cubit.close);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => showAccountListing(context, item),
              child: const Text('Kích hoạt lại'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: CreditTopupView.path,
        builder: (_, state) {
          final need = int.tryParse(state.uri.queryParameters['need'] ?? '');
          topUps.add(need);
          return Scaffold(body: Text('Nạp thêm $need xu'));
        },
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    BlocProvider.value(
      value: cubit,
      child: MaterialApp.router(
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
  await tester.tap(find.text('Kích hoạt lại'));
  await tester.pumpAndSettle();
  return router;
}

void main() {
  test('đổi trạng thái giữ danh mục con và thuộc tính để chọn nhóm', () {
    final item = _expiredCarPart();
    final visible = item.withStatus(AccountListingStatus.visible);
    expect(visible.status, AccountListingStatus.visible);
    expect(visible.categoryId, 'vehicles');
    expect(visible.subcategoryId, 'phu-tung-xe');
    expect(visible.attributes, {'part_type': 'car'});
  });

  for (final categoryFails in [false, true]) {
    testWidgets('kích hoạt lại dùng chi tiết lỗi khi hạn mức hỏng và danh mục '
        '${categoryFails ? 'hỏng' : 'không còn tồn tại'}', (tester) async {
      final item = _expiredCarPart();
      final repository = _QuotaFailureRepository(
        item: item,
        categoryFails: categoryFails,
      );
      final topUps = <int?>[];
      final router = await _pumpReactivation(tester, item, repository, topUps);
      expect(find.text('Phụ tùng ô tô'), findsOneWidget);
      expect(find.text('Hiện lại tin này với 17 xu'), findsOneWidget);
      expect(find.textContaining('Ví của bạn: 3 xu'), findsOneWidget);
      expect(find.textContaining('Bạn cần nạp thêm 14 xu.'), findsOneWidget);
      expect(find.text('Lượt được cấp lại ngày 1/12'), findsOneWidget);
      expect(repository.changed, [
        ('car-part', AccountListingStatus.visible, false),
      ]);
      await tester.tap(find.text('Nạp xu'));
      await tester.pumpAndSettle();
      expect(topUps, [14]);
      expect(find.text('Nạp thêm 14 xu'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('kích hoạt lại ưu tiên nhóm khớp thuộc tính của tin', (
    tester,
  ) async {
    final item = _expiredCarPart();
    final repository = _QuotaFailureRepository(
      item: item,
      categoryFails: false,
      quotaFails: false,
    );
    final topUps = <int?>[];
    final router = await _pumpReactivation(tester, item, repository, topUps);
    expect(find.text('Phụ tùng ô tô'), findsOneWidget);
    expect(find.text('Hiện lại tin này với 17 xu'), findsOneWidget);
    expect(find.text('Phụ tùng xe còn lại'), findsNothing);
    await tester.tap(find.text('Nạp xu'));
    await tester.pumpAndSettle();
    expect(topUps, [14]);
    router.pop();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
