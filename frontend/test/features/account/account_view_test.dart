import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/features/account/views/edit_profile/edit_profile_view.dart';
import 'package:restore/features/auth/bloc/auth/auth_bloc.dart';
import 'package:restore/features/auth/repositories/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/account/bloc/account_listings/account_listings_cubit.dart';
import 'package:restore/features/account/models/account_listing.dart';
import 'package:restore/features/account/bloc/follow_list/follow_list_cubit.dart';
import 'package:restore/features/account/bloc/public_profile/public_profile_cubit.dart';
import 'package:restore/features/account/bloc/user_profile/user_profile_cubit.dart';
import 'package:restore/features/account/bloc/user_profile/user_profile_state.dart';
import 'package:restore/features/account/models/profile_models.dart';
import '../../support/fake_account_listings_repository.dart';
import '../../support/fake_profile_repository.dart';
import 'package:restore/features/account/views/account/account_view.dart';
import 'package:restore/features/account/views/account/account_desktop_shell.dart';

Widget host(Widget child) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(body: child),
      ),
      GoRoute(
        path: EditProfileView.path,
        builder: (_, state) =>
            EditProfileView(cubit: state.extra! as UserProfileCubit),
      ),
    ],
  );
  return BlocProvider(
    create: (_) => AuthBloc(MockAuthRepository(latency: Duration.zero)),
    child: ScreenUtilInit(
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
}

Finder field(String key) => find.byKey(ValueKey(key));

void main() {
  testWidgets('desktop account menus start open and collapse independently', (
    tester,
  ) async {
    final sidebarGroups = ValueNotifier<Map<int, bool>>(const {});
    final dropdownGroups = ValueNotifier<Map<int, bool>>(const {});
    addTearDown(sidebarGroups.dispose);
    addTearDown(dropdownGroups.dispose);
    const sidebar = ValueKey('sidebar');
    const dropdown = ValueKey('dropdown');
    Finder menuText(Key menu, String text) =>
        find.descendant(of: find.byKey(menu), matching: find.text(text));

    await tester.pumpWidget(
      host(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 240,
              child: SingleChildScrollView(
                child: DesktopAccountNavigation(
                  key: sidebar,
                  location: '/account',
                  expandedGroups: sidebarGroups,
                ),
              ),
            ),
            MenuAnchor(
              menuChildren: [
                SizedBox(
                  width: 240,
                  child: DesktopAccountNavigation(
                    key: dropdown,
                    location: '/account',
                    expandedGroups: dropdownGroups,
                  ),
                ),
              ],
              builder: (context, controller, _) => TextButton(
                onPressed: controller.open,
                child: const Text('Mở menu'),
              ),
            ),
          ],
        ),
      ),
    );
    for (final label in [
      'Lịch sử giao dịch',
      'Quảng bá tin',
      'Xu RoundStore',
      'Tin đã lưu',
    ]) {
      expect(menuText(sidebar, label), findsOneWidget);
    }
    final nextGroup = menuText(sidebar, 'Theo dõi & tin đã lưu');
    final before = tester.getTopLeft(nextGroup).dy;
    await tester.tap(menuText(sidebar, 'Ví & gói'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));
    final during = tester.getTopLeft(nextGroup).dy;
    await tester.pumpAndSettle();
    final after = tester.getTopLeft(nextGroup).dy;
    expect(during, lessThan(before));
    expect(during, greaterThan(after));
    expect(menuText(sidebar, 'Xu RoundStore'), findsNothing);
    expect(menuText(sidebar, 'Lịch sử giao dịch'), findsOneWidget);

    await tester.tap(find.text('Mở menu'));
    await tester.pumpAndSettle();
    expect(menuText(dropdown, 'Lịch sử giao dịch'), findsOneWidget);
    expect(menuText(dropdown, 'Xu RoundStore'), findsOneWidget);

    await tester.tap(menuText(dropdown, 'Bán hàng'));
    await tester.pumpAndSettle();
    expect(menuText(sidebar, 'Lịch sử giao dịch'), findsOneWidget);
    expect(menuText(dropdown, 'Lịch sử giao dịch'), findsNothing);
    expect(menuText(dropdown, 'Xu RoundStore'), findsOneWidget);
  });

  testWidgets('account profile opens menu and moves a listing to hidden', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(host(account()));
    await tester.pumpAndSettle();

    expect(find.text('Nguyễn Hoàng Huy'), findsOneWidget);
    final nameTop = tester.getTopLeft(find.text('Nguyễn Hoàng Huy')).dy;
    final handleTop = tester.getTopLeft(find.text('@hoanghuy')).dy;
    final ratingTop = tester.getTopLeft(find.text('4.9 (12 đánh giá)')).dy;
    expect(nameTop, lessThan(handleTop));
    expect(handleTop, lessThan(ratingTop));
    expect(find.text('Người theo dõi'), findsOneWidget);
    expect(find.text('4.9 (12 đánh giá)'), findsOneWidget);
    expect(find.text('ĐANG HIỂN THỊ (3)'), findsOneWidget);
    expect(find.textContaining('Điện tử · Đăng 2 ngày trước'), findsOneWidget);

    await tester.tap(find.byTooltip('Chỉnh sửa trang'));
    await tester.pumpAndSettle();
    expect(find.text('Chỉnh sửa hồ sơ'), findsOneWidget);
    // Trang sửa hồ sơ: ô nhập nằm ngay trong mục Thông tin tài khoản
    await tester.ensureVisible(field('edit-profile-name'));
    await tester.enterText(field('edit-profile-name'), 'Huy Nguyễn');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('edit-profile-save')));
    await tester.pumpAndSettle();
    expect(find.text('Huy Nguyễn'), findsOneWidget);
    // đợi thông báo "Đã lưu hồ sơ" tự ẩn để không che các nút phía trên
    expect(find.text('Đã lưu hồ sơ'), findsOneWidget);
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Đang theo dõi'), findsOneWidget);
    expect(find.text('Chỉnh sửa'), findsWidgets);

    await tester.tap(find.byTooltip('Menu và cài đặt'));
    await tester.pumpAndSettle();
    expect(find.text('Xu RoundStore'), findsOneWidget);
    expect(find.text('Đánh giá của tôi'), findsOneWidget);
    expect(find.text('Đối Tác RoundStore'), findsOneWidget);
    // Menu dài hơn màn hình test, cuộn tới nút Đăng xuất trước khi bấm
    await tester.ensureVisible(find.text('Đăng xuất'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đăng xuất'));
    await tester.pumpAndSettle();
    expect(find.text('Đăng xuất khỏi RoundStore?'), findsOneWidget);
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Ẩn tin').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ẩn tin').first);
    await tester.pumpAndSettle();
    expect(find.text('ĐANG HIỂN THỊ (2)'), findsOneWidget);
    await tester.ensureVisible(find.text('ĐÃ ẨN (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ĐÃ ẨN (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Máy ảnh Fujifilm X-T20 kèm kit'), findsOneWidget);
    await tester.ensureVisible(find.text('CHỜ DUYỆT (0)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CHỜ DUYỆT (0)'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có tin chờ duyệt'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('edit profile page validates and reports a taken username', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(host(account()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Chỉnh sửa trang'));
    await tester.pumpAndSettle();
    final username = field('edit-profile-username');
    await tester.ensureVisible(username);
    await tester.enterText(username, 'Bad Name');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('edit-profile-save')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        '3–30 ký tự: chữ thường, số, dấu chấm hoặc gạch dưới, có ít nhất một '
        'chữ cái; dấu chấm không đứng đầu, cuối hoặc liền nhau.',
      ),
      findsOneWidget,
    );
    await tester.enterText(username, 'taken');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('edit-profile-save')));
    await tester.pumpAndSettle();
    expect(find.text('Tên người dùng đã được sử dụng.'), findsOneWidget);
    expect(find.text('Chỉnh sửa hồ sơ'), findsOneWidget);
  });

  test('listings load per tab and move between tabs', () async {
    final cubit = AccountListingsCubit(FakeAccountListingsRepository());
    await cubit.load();
    expect(cubit.state.count(AccountListingStatus.visible), 3);
    expect(cubit.state.count(AccountListingStatus.hidden), 0);
    await cubit.setStatus('101', AccountListingStatus.hidden);
    expect(cubit.state.count(AccountListingStatus.visible), 2);
    expect(cubit.state.count(AccountListingStatus.hidden), 1);
    cubit.select(AccountListingStatus.hidden);
    expect(cubit.state.displayed.single.id, '101');
    await cubit.close();
  });

  test('public profile follows and updates the follower count', () async {
    final cubit = PublicProfileCubit(FakeProfileRepository(), 'other');
    await cubit.load();
    expect(cubit.state.profile!.isFollowing, isFalse);
    await cubit.toggleFollow();
    expect(cubit.state.profile!.isFollowing, isTrue);
    expect(cubit.state.profile!.followerCount, 1);
    await cubit.toggleFollow();
    expect(cubit.state.profile!.followerCount, 0);
    await cubit.close();
  });

  test('follow list toggles a user in place', () async {
    final repository = _FollowRepository();
    final cubit = FollowListCubit(repository, 'me', FollowListKind.followers);
    await cubit.load();
    expect(cubit.state.users.single.isFollowing, isFalse);
    await cubit.toggleFollow(cubit.state.users.single);
    expect(cubit.state.users.single.isFollowing, isTrue);
    expect(repository.followed, ['u1']);
    await cubit.close();
  });

  test('saving maps backend username errors', () async {
    final cubit = UserProfileCubit(FakeProfileRepository());
    await cubit.load();
    expect(
      await cubit.update({'username': 'taken'}),
      ProfileSaveResult.usernameTaken,
    );
    expect(await cubit.update({'username': 'fine'}), ProfileSaveResult.saved);
    expect(cubit.state.profile!.username, 'fine');
    await cubit.close();
  });
}

class _FollowRepository extends FakeProfileRepository {
  final followed = <String>[];
  @override
  Future<void> follow(String id) async => followed.add(id);
  @override
  Future<({List<FollowUser> items, bool hasMore})> follows(
    String id,
    FollowListKind kind, {
    int page = 1,
  }) async => (
    items: const [FollowUser(id: 'u1', fullName: 'Lan', username: 'lan')],
    hasMore: false,
  );
}

/// Trang tài khoản dùng dữ liệu trong bộ nhớ thay cho API.
Widget account() => AccountView(
  profileRepository: FakeProfileRepository(),
  listingsRepository: FakeAccountListingsRepository(),
);
