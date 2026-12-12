import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/theme/theme.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/auth/bloc/auth/auth_bloc.dart';
import 'package:restore/features/auth/repositories/auth_repository.dart';
import 'package:restore/features/home/repositories/home_repository.dart';
import 'package:restore/features/home/views/home/home_view.dart';
import 'package:restore/features/listings/repositories/category_repository.dart';
import 'package:restore/features/location/bloc/user_area/user_area_cubit.dart';
import 'package:restore/features/location/repositories/location_repository.dart';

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

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

final _areaPanel = find.byWidgetPredicate(
  (w) => w.runtimeType.toString() == '_AreaPanel',
);

void main() {
  // 390: bảng trượt từ dưới lên; 700: bảng nổi ngay dưới nút khu vực
  for (final width in [390.0, 700.0]) {
    testWidgets('bấm nút khu vực ở trang chủ thì mở bảng chọn (rộng $width)', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 844);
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
      await _settle(tester);

      final pill = find.byTooltip('Đổi khu vực');
      final pillRect = tester.getRect(pill);
      await tester.tap(pill);
      await _settle(tester);
      expect(_areaPanel, findsOneWidget);
      // Bảng phải nằm trong màn hình
      final panel = tester.getRect(_areaPanel);
      expect(panel.top, lessThan(844));
      expect(panel.bottom, lessThanOrEqualTo(844));
      // Màn rộng: bảng thả ngay dưới nút khu vực
      if (width >= 600) expect(panel.top, lessThan(pillRect.bottom + 40));
    });
  }
}
