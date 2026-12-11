import 'package:restore/features/home/views/home/home_mobile_view.dart';
import 'package:restore/features/home/bloc/home_cubit.dart';
import 'package:restore/features/home/views/home/home_desktop_view.dart';
import 'package:dio/dio.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/routes/app_router.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/auth/bloc/auth/auth_bloc.dart';
import 'package:restore/features/auth/bloc/auth/auth_event.dart';
import 'package:restore/features/auth/data/auth_mock_data.dart';
import 'package:restore/features/auth/repositories/auth_repository.dart';
import 'package:restore/shared/widgets/listing/app_listing_card.dart';
import 'package:restore/features/location/bloc/user_area/user_area_cubit.dart';
import 'package:restore/features/location/repositories/location_repository.dart';

/// Mở app với AuthBloc dùng tài khoản mẫu, token lưu trong bộ nhớ
Future<(AuthBloc, GoRouter, MockAuthRepository)> _openApp(
  WidgetTester tester,
) async {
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
  tester.view.physicalSize = const Size(1125, 2436);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  // Font Ahem của môi trường test rộng hơn font thật nên dòng khu vực trên
  // thẻ tin bị tràn vài px; bỏ qua riêng lỗi này
  final onError = FlutterError.onError;
  FlutterError.onError = (details) {
    if (details.exceptionAsString().contains('RenderFlex overflowed')) return;
    onError?.call(details);
  };
  addTearDown(() => FlutterError.onError = onError);
  // Auth và profile là hai API riêng; profile phải trả về tài khoản
  // tương ứng với token của phiên đang đăng nhập.
  final dio = ApiClient().dio;
  final profileApi = InterceptorsWrapper(
    onRequest: (options, handler) {
      if (options.path == '/listings' ||
          options.path == '/listings/recommended' ||
          options.path == '/home/banners' ||
          options.path == '/catalog/categories') {
        final isListing = options.path.startsWith('/listings');
        handler.resolve(
          Response(
            requestOptions: options,
            data: <String, dynamic>{
              'success': true,
              'data': [
                if (isListing)
                  {
                    'id': 'home-listing',
                    'title': 'Tin đăng thử nghiệm',
                    'price': '100000',
                    'status': 'AVAILABLE',
                    'images': <String>[],
                  },
              ],
              'pagination': {
                'page': 1,
                'totalItems': isListing ? 1 : 0,
                'totalPages': 1,
              },
            },
            statusCode: 200,
          ),
        );
        return;
      }
      if (options.path == '/users/me') {
        final authorization = options.headers['Authorization'] as String?;
        final account = AuthMockData.accounts.firstWhere(
          (account) =>
              authorization ==
              'Bearer ${AuthMockData.tokenPrefix}${account['email']}',
        );
        handler.resolve(
          Response(
            requestOptions: options,
            data: <String, dynamic>{'success': true, 'data': account},
            statusCode: 200,
          ),
        );
        return;
      }
      if (options.path == '/listings/mine') {
        handler.resolve(
          Response(
            requestOptions: options,
            data: <String, dynamic>{
              'success': true,
              'data': <dynamic>[],
              'pagination': {'page': 1, 'totalItems': 0, 'totalPages': 0},
            },
            statusCode: 200,
          ),
        );
        return;
      }
      handler.next(options);
    },
  );
  dio.interceptors.add(profileApi);
  addTearDown(() => dio.interceptors.remove(profileApi));
  final repo = MockAuthRepository(latency: Duration.zero);
  final bloc = AuthBloc(repo)..add(const AuthCheckRequested());
  await tester.runAsync(() => bloc.stream.first);
  final router = createAppRouter(bloc);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: bloc),
        // Không định vị trong test: nút khu vực hiện "Toàn quốc"
        BlocProvider(
          create: (_) => UserAreaCubit(
            locationRepository: MockLocationRepository(latency: Duration.zero),
          )..selectNationwide(),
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
  return (bloc, router, repo);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('khách xem trang chủ gọn, bấm lưu tin thì sang đăng nhập', (
    tester,
  ) async {
    // Như main.dart: trang mở bằng push (đăng nhập) cũng hiện trên URL
    GoRouter.optionURLReflectsImperativeAPIs = true;
    addTearDown(() => GoRouter.optionURLReflectsImperativeAPIs = false);
    final (_, router, _) = await _openApp(tester);
    router.go('/home');
    await _settle(tester);
    expect(find.text('Chào bạn 👋'), findsNothing);

    // Thẻ tin nằm dưới banner: cuộn tới nút lưu tin đầu tiên rồi bấm
    // Chỉ lấy nút trong thẻ tin (đầu trang cũng có nút Tin đã lưu cùng icon)
    final favorite = find
        .descendant(
          of: find.byType(AppListingCard, skipOffstage: false),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Icon &&
                (w.icon == AppIcons.favorite ||
                    w.icon == AppIcons.savedListing),
            skipOffstage: false,
          ),
          skipOffstage: false,
        )
        .first;
    await tester.ensureVisible(favorite);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(favorite);
    await _settle(tester);
    expect(
      router.routeInformationProvider.value.uri.toString(),
      '/login?from=%2Fhome',
    );
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets(
    'đăng nhập rồi đăng xuất: trang chủ và tài khoản theo người dùng của AuthBloc',
    (tester) async {
      final (bloc, router, repo) = await _openApp(tester);
      router.go('/home');
      await _settle(tester);
      expect(find.text('Chào bạn 👋'), findsNothing);

      final user = (await tester.runAsync(
        () => repo.login('minhanh@example.com', AuthMockData.password),
      ))!;
      bloc.add(LoggedIn(user));
      await _settle(tester);
      expect(router.routeInformationProvider.value.uri.path, '/home');
      expect(find.textContaining('Anh 👋'), findsNothing);

      // Trang tài khoản hiện đúng người đang đăng nhập
      router.go('/account');
      await _settle(tester);
      expect(find.text('Nguyễn Minh Anh'), findsOneWidget);
      expect(find.text('NM'), findsOneWidget);
      expect(find.text('@minhanh'), findsOneWidget);
      expect(find.text('Người theo dõi'), findsOneWidget);

      await tester.runAsync(() => repo.logout());
      bloc.add(const LoggedOut());
      await _settle(tester);
      router.go('/home');
      await _settle(tester);
      expect(find.text('Chào bạn 👋'), findsNothing);
      await tester.pump(const Duration(seconds: 2));
    },
  );

  testWidgets(
    'khách bấm tab cần tài khoản rồi quay lại: trang chủ giữ nguyên',
    (tester) async {
      GoRouter.optionURLReflectsImperativeAPIs = true;
      addTearDown(() => GoRouter.optionURLReflectsImperativeAPIs = false);
      final (_, router, _) = await _openApp(tester);
      router.go('/home');
      await _settle(tester);
      HomeCubit home() => tester
          .element(find.byType(HomeMobileView, skipOffstage: false))
          .read<HomeCubit>();
      final first = home();

      // Thanh tab chuyển nhánh bằng go: trang đăng nhập mở chồng lên trên
      router.go('/feeds');
      await _settle(tester);
      expect(
        router.routeInformationProvider.value.uri.toString(),
        '/login?from=%2Ffeeds',
      );
      router.pop();
      await _settle(tester);
      expect(router.routeInformationProvider.value.uri.path, '/home');
      expect(home(), same(first));
      await tester.pump(const Duration(seconds: 2));
    },
  );

  testWidgets('desktop: sang Tài khoản rồi về, trang chủ không dựng lại', (
    tester,
  ) async {
    final (bloc, router, repo) = await _openApp(tester);
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    final user = (await tester.runAsync(
      () => repo.login('minhanh@example.com', AuthMockData.password),
    ))!;
    bloc.add(LoggedIn(user));
    router.go('/home');
    await _settle(tester);

    HomeCubit home() => tester
        .element(find.byType(HomeDesktopView, skipOffstage: false))
        .read<HomeCubit>();
    final first = home();

    // Tài khoản có khung riêng trên desktop (menu trái): các tab vẫn giữ nguyên
    router.go('/account');
    await _settle(tester);
    router.go('/home');
    await _settle(tester);
    expect(home(), same(first));
    await tester.pump(const Duration(seconds: 2));
  });
}
