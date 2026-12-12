// So ảnh chụp màn hình: font vẽ khác nhau giữa Windows và Linux nên CI bỏ qua tag này
@Tags(['golden'])
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/features/auth/bloc/auth/auth_bloc.dart';
import 'package:restore/features/location/bloc/user_area/user_area_cubit.dart';
import 'package:restore/data/models/enums/subscription_plan.dart';
import '../support/load_test_fonts.dart';

import 'package:flutter/material.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/config/dev_plan_override.dart';
import 'package:restore/core/theme/theme.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/home/views/home/home_view.dart';
import 'package:restore/features/partners/views/partners_directory/partners_directory_view.dart';
import '../fakes/auth/mock_auth_repository.dart';
import '../fakes/home/mock_home_repository.dart';
import '../fakes/listings/mock_category_repository.dart';
import '../fakes/location/mock_location_repository.dart';
import '../fakes/partners/mock_partner_directory_repository.dart';
import '../fakes/partners/mock_partner_following_repository.dart';

Widget _app() {
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/home',
        builder: (_, _) => Scaffold(
          body: HomeView(
            homeRepository: MockHomeRepository(latency: Duration.zero),
            categoryRepository: MockCategoryRepository(latency: Duration.zero),
          ),
        ),
      ),
      GoRoute(
        path: PartnersDirectoryView.path,
        builder: (_, _) => PartnersDirectoryView(
          repository: MockPartnerDirectoryRepository(latency: Duration.zero),
          followingRepository: MockPartnerFollowingRepository(latency: Duration.zero),
        ),
      ),
    ],
  );
  return MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => AuthBloc(MockAuthRepository(latency: Duration.zero)),
      ),
      BlocProvider(
        create: (_) => UserAreaCubit(
          locationRepository: MockLocationRepository(latency: Duration.zero),
        )..selectNationwide(),
      ),
    ],
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      locale: const Locale('vi'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('vi')],
      theme: AppTheme.lightTheme,
      routerConfig: router,
    ),
  );
}

Future<void> _settle(WidgetTester tester, [int frames = 20]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _shot(WidgetTester tester, String file) async {
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      final provider = (element.widget as Image).image;
      if (provider is AssetImage ||
          (provider is ResizeImage && provider.imageProvider is AssetImage)) {
        await precacheImage(provider, element);
      }
    }
  });
  await _settle(tester, 5);
  await expectLater(find.byType(MaterialApp), matchesGoldenFile(file));
}

void main() {
  setUpAll(loadTestFonts);
  setUp(() => DevPlanOverride.plan.value = SubscriptionPlan.personal);
  tearDown(() => DevPlanOverride.plan.value = SubscriptionPlan.personal);

  testWidgets('home plan shots', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app());
    await _settle(tester, 30);
    await _shot(tester, 'out/home_1_ca_nhan.png');
    DevPlanOverride.next();
    await _settle(tester, 5);
    await _shot(tester, 'out/home_2_ban_chuyen.png');
    // Giữ ba gói và nhịp chụp của bộ ảnh đối chiếu cũ.
    DevPlanOverride.plan.value = SubscriptionPlan.shop;
    await _settle(tester, 5);
    await _shot(tester, 'out/home_3_pro.png');

    GoRouter.of(
      tester.element(find.byType(HomeView)),
    ).push(PartnersDirectoryView.path);
    await _settle(tester, 30);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
    await _settle(tester, 10);
    await _shot(tester, 'out/partners_1.png');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -700));
    await _settle(tester, 10);
    await _shot(tester, 'out/partners_2.png');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
    await _settle(tester, 10);
    await _shot(tester, 'out/partners_3.png');
  });
}
