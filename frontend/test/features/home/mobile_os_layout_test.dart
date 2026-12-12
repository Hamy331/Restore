import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_dimesions.dart';
import 'package:restore/core/theme/theme.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/auth/bloc/auth/auth_bloc.dart';
import 'package:restore/features/auth/repositories/auth_repository.dart';
import 'package:restore/features/home/repositories/home_repository.dart';
import 'package:restore/features/home/views/home/home_desktop_view.dart';
import 'package:restore/features/home/views/home/home_mobile_view.dart';
import 'package:restore/features/home/views/home/home_view.dart';
import 'package:restore/features/listings/repositories/category_repository.dart';
import 'package:restore/features/location/bloc/user_area/user_area_cubit.dart';
import 'package:restore/features/location/repositories/location_repository.dart';

Widget _app() => MultiBlocProvider(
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
    locale: const Locale('vi'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: const [Locale('en'), Locale('vi')],
    theme: AppTheme.lightTheme,
    routerConfig: GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (_, _) => Scaffold(
            body: HomeView(
              homeRepository: MockHomeRepository(latency: Duration.zero),
              categoryRepository: MockCategoryRepository(
                latency: Duration.zero,
              ),
            ),
          ),
        ),
      ],
    ),
  ),
);

Future<void> _pumpHome(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final onError = FlutterError.onError;
  FlutterError.onError = (details) {
    if (!details.exceptionAsString().contains('RenderFlex overflowed')) {
      onError?.call(details);
    }
  };
  addTearDown(() => FlutterError.onError = onError);
  await tester.pumpWidget(_app());
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  tearDown(() => AppDimesions.debugMobileOsOverride = null);

  test('màn rộng: máy tính dùng bố cục desktop, Android / iPad thì không', () {
    AppDimesions.debugMobileOsOverride = false;
    expect(AppDimesions.isDesktopWidth(1280), isTrue);
    expect(AppDimesions.isDesktopWidth(500), isFalse);
    AppDimesions.debugMobileOsOverride = true;
    expect(AppDimesions.isDesktopWidth(1280), isFalse);
    expect(AppDimesions.isDesktopWidth(2000), isFalse);
  });

  // Galaxy Tab S10 Lite, iPad: ~800 x 1280 (dọc) và 1280 x 800 (ngang)
  for (final size in [const Size(800, 1280), const Size(1280, 800)]) {
    testWidgets('máy tính bảng Android / iPad ${size.width}x${size.height} '
        'mở trang chủ kiểu điện thoại', (tester) async {
      AppDimesions.debugMobileOsOverride = true;
      await _pumpHome(tester, size);
      expect(find.byType(HomeMobileView), findsOneWidget);
      expect(find.byType(HomeDesktopView), findsNothing);
    });
  }

  testWidgets('máy tính cùng bề rộng vẫn dùng trang chủ desktop', (
    tester,
  ) async {
    AppDimesions.debugMobileOsOverride = false;
    await _pumpHome(tester, const Size(1280, 800));
    expect(find.byType(HomeDesktopView), findsOneWidget);
    expect(find.byType(HomeMobileView), findsNothing);
  });
}
