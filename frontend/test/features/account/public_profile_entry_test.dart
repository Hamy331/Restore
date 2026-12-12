import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/utils/animations/app_page_transitions.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/account/models/profile_models.dart';
import 'package:restore/features/account/views/public_profile/public_profile_entry.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';

import '../../support/fake_profile_repository.dart';

/// Hồ sơ `u1` có tên `minhanh`; tải được theo id hoặc `@minhanh`.
class _Profiles extends FakeProfileRepository {
  bool fail = false;
  final requests = <String>[];

  @override
  Future<ProfileData> getUser(String id) async {
    requests.add(id);
    if (fail) throw Exception('offline');
    if (id != 'u1' && id != '@minhanh') throw Exception('not found');
    return const ProfileData(
      id: 'u1',
      fullName: 'Minh Anh',
      username: 'minhanh',
      followerCount: 0,
      followingCount: 0,
      ratingAverage: 0,
    );
  }
}

/// Router giống app: `/users/:id` và `/u/:handle` cùng mở [PublicProfileEntry]
/// bằng trang `fadeSlide` (khóa trang theo `state.pageKey`).
GoRouter _router(_Profiles repo) {
  Widget entry(GoRouterState state, String param) => PublicProfileEntry(
    param: param,
    repository: repo,
    profileBuilder: (p) => Scaffold(body: Text('profile ${p.id}')),
  );
  return GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => Scaffold(
          body: TextButton(
            onPressed: () => context.push('/users/u1'),
            child: const Text('Xem trang'),
          ),
        ),
      ),
      GoRoute(
        path: '/u/:handle',
        pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
          state: state,
          child: entry(state, state.pathParameters['handle']!),
        ),
      ),
      GoRoute(
        path: '/users/:id',
        pageBuilder: (_, state) => AppPageTransitions.fadeSlide(
          state: state,
          child: entry(state, state.pathParameters['id']!),
        ),
      ),
    ],
  );
}

Future<GoRouter> _open(WidgetTester tester, _Profiles repo) async {
  final router = _router(repo);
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
  await tester.tap(find.text('Xem trang'));
  await tester.pumpAndSettle();
  return router;
}

void main() {
  testWidgets(
    'mở /users/<id> (VD nút Xem trang trong chat) đổi sang /u/@tên và hiện hồ sơ',
    (tester) async {
      final repo = _Profiles();
      final router = await _open(tester, repo);

      expect(router.state.uri.path, '/u/@minhanh');
      expect(find.text('profile u1'), findsOneWidget);
      expect(find.byType(AppLoadingIndicator), findsNothing);
      // Hồ sơ đã tải theo id không cần tải lại theo tên
      expect(repo.requests, ['u1']);
    },
  );

  testWidgets('tải hồ sơ lỗi thì hiện Thử lại, bấm lại tải được', (
    tester,
  ) async {
    final repo = _Profiles()..fail = true;
    await _open(tester, repo);

    expect(find.byType(AppLoadingIndicator), findsNothing);
    final l = await AppLocalizations.delegate.load(const Locale('vi'));
    expect(find.text(l.retry), findsOneWidget);

    repo.fail = false;
    await tester.tap(find.text(l.retry));
    await tester.pumpAndSettle();
    expect(find.text('profile u1'), findsOneWidget);
  });
}
