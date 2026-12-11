import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/routes/app_router.dart';
import 'package:restore/data/models/user_model.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/auth/bloc/auth/auth_bloc.dart';
import 'package:restore/features/auth/bloc/auth/auth_event.dart';
import 'package:restore/features/auth/bloc/login/login_bloc.dart';
import 'package:restore/features/auth/data/auth_mock_data.dart';
import 'package:restore/features/auth/repositories/auth_repository.dart';
import 'package:restore/features/auth/views/login/login_view.dart';
import 'package:restore/features/home/views/home/home_view.dart';
import 'package:restore/features/location/bloc/user_area/user_area_cubit.dart';
import 'package:restore/features/location/repositories/location_repository.dart';

void main() {
  testWidgets('trang đăng nhập độc lập mở đích ngay sau khi có phiên', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = MockAuthRepository(latency: Duration.zero);
    final auth = AuthBloc(repository);
    addTearDown(auth.close);
    final router = GoRouter(
      initialLocation: '/login?from=/account',
      routes: [
        GoRoute(
          path: '/login',
          builder: (_, _) => BlocProvider(
            create: (_) => LoginBloc(repository),
            child: const LoginView(),
          ),
        ),
        GoRoute(
          path: '/account',
          builder: (_, _) => const Scaffold(body: Text('Tài khoản')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      BlocProvider.value(
        value: auth,
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) => MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(router.canPop(), isFalse);
    expect(find.byType(LoginView), findsOneWidget);

    auth.add(
      const LoggedIn(
        UserModel(
          id: 'demo',
          email: 'demo@example.com',
          fullName: 'Demo',
          username: 'demo',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/account');
    expect(find.text('Tài khoản'), findsOneWidget);
  });

  testWidgets(
    'mở app chưa đăng nhập vào Home và đăng nhập khi mở trang Tài khoản',
    (tester) async {
      // Bố cục điện thoại: luồng điều hướng không phụ thuộc khung desktop
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final reflectUrls = GoRouter.optionURLReflectsImperativeAPIs;
      GoRouter.optionURLReflectsImperativeAPIs = true;
      addTearDown(() => GoRouter.optionURLReflectsImperativeAPIs = reflectUrls);
      final values = <String, String>{};
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
        (call) async {
          final a = Map<String, dynamic>.from(call.arguments as Map);
          if (call.method == 'write') values[a['key']] = a['value'];
          if (call.method == 'read') return values[a['key']];
          if (call.method == 'delete') values.remove(a['key']);
          return null;
        },
      );
      final repo = MockAuthRepository(latency: Duration.zero);
      final bloc = AuthBloc(repo);
      final router = createAppRouter(bloc);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: bloc),
            // Khu vực của người dùng: app cung cấp ở main.dart
            BlocProvider(
              create: (_) =>
                  UserAreaCubit(locationRepository: MockLocationRepository())
                    ..selectNationwide(),
            ),
          ],
          child: ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (_, _) => MaterialApp.router(
              routerConfig: router,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [Locale('vi')],
              locale: const Locale('vi'),
            ),
          ),
        ),
      );
      bloc.add(const AuthCheckRequested());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(router.routeInformationProvider.value.uri.path, '/home');
      expect(find.byType(HomeView), findsOneWidget);
      router.go('/account');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        router.routeInformationProvider.value.uri.toString(),
        '/login?from=%2Faccount',
      );
      // Router kiểm tra onEnter trước khi dựng trang: chờ thêm một khung hình
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(LoginView), findsOneWidget);
      final user = (await tester.runAsync(
        () => repo.login('minhanh@example.com', AuthMockData.password),
      ))!;
      bloc.add(LoggedIn(user));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(router.routeInformationProvider.value.uri.path, '/account');
      await tester.pump(const Duration(seconds: 2));
      // Chờ toast tự đóng để không còn Timer treo khi test kết thúc
      await tester.pump(const Duration(seconds: 4));
    },
  );

  testWidgets(
    'mở link cũ không còn trang lúc đang khôi phục phiên thì về Home',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // Mở thẳng link /shops/:id cũ (trang shop đã chuyển chỗ)
      tester.platformDispatcher.defaultRouteNameTestValue = '/shops/abc';
      addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
      final bloc = AuthBloc(MockAuthRepository(latency: Duration.zero));
      addTearDown(bloc.close);
      final router = createAppRouter(bloc);
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: bloc),
            BlocProvider(
              create: (_) =>
                  UserAreaCubit(locationRepository: MockLocationRepository())
                    ..selectNationwide(),
            ),
          ],
          child: ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (_, _) => MaterialApp.router(
              routerConfig: router,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('vi'),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(router.routeInformationProvider.value.uri.path, '/splash');

      bloc.add(
        const LoggedIn(
          UserModel(
            id: 'demo',
            email: 'demo@example.com',
            fullName: 'Demo',
            username: 'demo',
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      // Trước đây kẹt ở /splash?from=/shops/abc mãi mãi
      expect(router.routeInformationProvider.value.uri.path, '/home');
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(HomeView), findsOneWidget);
      // Chờ hiệu ứng hiện dần của Home chạy xong để không còn Timer treo
      await tester.pump(const Duration(seconds: 1));
    },
  );
}
