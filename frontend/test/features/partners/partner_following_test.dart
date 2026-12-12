import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/feeds/models/feed_models.dart';
import 'package:restore/features/feeds/repositories/feeds_repository.dart';
import 'package:restore/features/account/models/profile_models.dart';
import 'package:restore/features/account/views/follow_list/follow_list_mobile_view.dart';
import 'package:restore/features/partners/bloc/followed_partners/followed_partners_cubit.dart';
import 'package:restore/features/partners/repositories/partner_directory_repository.dart';
import 'package:restore/features/partners/models/followed_partner.dart';
import 'package:restore/features/partners/repositories/partner_following_repository.dart';
import 'package:restore/features/partners/views/followed_partners/followed_partners_view.dart';
import 'package:restore/features/following/views/following_hub/following_hub_view.dart';
import 'package:restore/features/partners/widgets/partner_follow_button.dart';

import '../../support/fake_profile_repository.dart';

final _repo = MockPartnerFollowingRepository(latency: Duration.zero);

/// Bảng tin rỗng: trang Đang theo dõi không gọi API thật trong test
class _NoFeeds implements FeedsRepository {
  @override
  Future<FeedPage<FeedPost>> posts({
    bool following = false,
    String? authorId,
    String? cursor,
    String? query,
  }) async => const FeedPage([], null);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<void> _pump(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(420, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => home),
      GoRoute(
        path: '/following-partners',
        builder: (_, _) => FollowedPartnersView(repository: _repo),
      ),
      GoRoute(
        path: '/shops/:id',
        builder: (_, s) => Text('shop ${s.pathParameters['id']}'),
      ),
    ],
  );
  await tester.pumpWidget(
    ScreenUtilInit(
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
  await _settle(tester);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(() {
    MockPartnerDirectoryRepository.followingIds
      ..clear()
      ..addAll({'partner-apple', 'partner-samsung'});
  });

  test('FollowedPartner đọc JSON của API, luôn là đang theo dõi', () {
    final partner = FollowedPartner.fromJson({
      'id': 's1',
      'ownerId': 'u1',
      'name': 'Shop A',
      'followerCount': 3,
      'newListingCount': 2,
      'followedAt': '2026-11-10T00:00:00.000Z',
    });
    expect(partner.partner.isFollowing, isTrue);
    expect(partner.newListingCount, 2);
    expect(partner.followedAt, DateTime.utc(2026, 11, 10));
    final off = partner.withFollowing(false);
    expect(off.partner.isFollowing, isFalse);
    expect(off.partner.followerCount, 2);
  });

  test('ProfileData đọc followingPartnerCount', () {
    final profile = ProfileData.fromJson({
      'id': 'me',
      'followingCount': 2,
      'followingPartnerCount': 3,
    });
    expect(profile.followingPartnerCount, 3);
    expect(profile.copyWith(bio: 'x').followingPartnerCount, 3);
  });

  test('cubit bỏ theo dõi giữ dòng shop, đổi tổng số', () async {
    final cubit = FollowedPartnersCubit(_repo);
    await cubit.load();
    expect(cubit.state.total, 2);
    final lumi = cubit.state.partners.firstWhere(
      (s) => s.id == 'partner-apple',
    );
    await cubit.toggleFollow(lumi);
    expect(cubit.state.partners.length, 2);
    expect(cubit.state.total, 1);
    expect(
      MockPartnerDirectoryRepository.followingIds,
      isNot(contains('partner-apple')),
    );
    await cubit.close();
  });

  testWidgets('trang Đang theo dõi của mình có tab Shop', (tester) async {
    await _pump(
      tester,
      FollowListMobileView(
        userId: 'me',
        repository: FakeProfileRepository(),
        partnerRepository: _repo,
        showPartners: true,
        openPartners: true,
      ),
    );
    expect(find.text('Đối tác'), findsWidgets);
    expect(find.text('Táo Xanh Mobile'), findsOneWidget);
    expect(find.text('Sao Việt Mobile'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('followed-partners-feed')));
    await _settle(tester);
    expect(find.text('Đối tác bạn theo dõi'), findsOneWidget);
    expect(find.text('Tin mới nhất'), findsOneWidget);
  });

  testWidgets('hồ sơ người khác không có tab Shop', (tester) async {
    await _pump(
      tester,
      FollowListMobileView(userId: 'u2', repository: FakeProfileRepository()),
    );
    expect(find.text('Đối tác'), findsNothing);
  });

  testWidgets('chưa theo dõi đối tác nào thì mời khám phá', (tester) async {
    MockPartnerDirectoryRepository.followingIds.clear();
    await _pump(tester, FollowedPartnersView(repository: _repo));
    expect(find.text('Bạn chưa theo dõi Đối tác nào'), findsOneWidget);
    expect(find.text('Khám phá Đối Tác RoundStore'), findsOneWidget);
  });

  testWidgets('trang Đang theo dõi: chưa theo dõi thì gợi ý, theo dõi xong '
      'xem tin và lọc theo shop', (tester) async {
    MockPartnerDirectoryRepository.followingIds.clear();
    await _pump(
      tester,
      FollowingHubView(
        partnerRepository: _repo,
        profileRepository: FakeProfileRepository(),
        feedsRepository: _NoFeeds(),
      ),
    );
    expect(
      find.text('Theo dõi đối tác để không bỏ lỡ tin mới'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('following-hub-see-feed')), findsNothing);

    final kodo = find.byKey(const ValueKey('suggestion-partner-samsung'));
    await tester.tap(
      find.descendant(of: kodo, matching: find.byType(PartnerFollowButton)),
    );
    await _settle(tester);
    expect(
      MockPartnerDirectoryRepository.followingIds,
      contains('partner-samsung'),
    );
    await tester.tap(find.text('Xem tin mới từ 1 đối tác'));
    await _settle(tester);

    expect(find.text('Mới từ đối tác bạn theo dõi'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('following-filter-partner-samsung')),
    );
    await _settle(tester);
    expect(
      find.byKey(const ValueKey('following-open-partner')),
      findsOneWidget,
    );
  });
}
