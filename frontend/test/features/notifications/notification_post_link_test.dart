import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/core/routes/app_link.dart';
import 'package:restore/core/routes/app_router.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/auth/bloc/auth/auth_bloc.dart';
import 'package:restore/features/auth/bloc/auth/auth_event.dart';
import 'package:restore/features/auth/data/auth_mock_data.dart';
import 'package:restore/features/auth/repositories/auth_repository.dart';
import 'package:restore/features/location/bloc/user_area/user_area_cubit.dart';
import 'package:restore/features/location/repositories/location_repository.dart';

Response<dynamic> _ok(RequestOptions options, Object? data) => Response(
  requestOptions: options,
  data: <String, dynamic>{'success': true, 'data': data},
  statusCode: 200,
);

Map<String, dynamic> _post(String id) => {
  'id': id,
  'text': 'Bài viết có bình luận',
  'createdAt': '2026-12-01T08:00:00.000Z',
  'author': {'id': 'u-author', 'fullName': 'Chủ bài'},
  'commentCount': 1,
};

/// Thông báo "có người bình luận bài của bạn" như backend gửi
Map<String, dynamic> _commentNotification(String postId) => {
  'id': 'n-1',
  'type': 'FEED_POST_COMMENTED',
  'title': 'Bài viết của bạn có bình luận mới',
  'body': 'Người mua đã bình luận: "Còn hàng không bạn?"',
  'link': '/feeds?post=$postId',
  'data': {
    'postId': postId,
    'commentId': 'c-1',
    'commentText': 'Còn hàng không bạn?',
    'userId': 'u-buyer',
    'userName': 'Người mua',
  },
  'readAt': null,
  'createdAt': '2026-12-01T09:00:00.000Z',
};

/// Mở app đã đăng nhập; trang thông báo có một thông báo bình luận trỏ tới
/// [linkPostId], API bảng tin chỉ có bài [postId] (khác nhau = bài đã bị xoá)
Future<GoRouter> _openApp(
  WidgetTester tester, {
  String? postId,
  String linkPostId = 'p-1',
}) async {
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
  final onError = FlutterError.onError;
  FlutterError.onError = (details) {
    if (details.exceptionAsString().contains('RenderFlex overflowed')) return;
    onError?.call(details);
  };
  addTearDown(() => FlutterError.onError = onError);
  final dio = ApiClient().dio;
  final api = InterceptorsWrapper(
    onRequest: (options, handler) {
      final path = options.path;
      if (path == '/users/me') {
        final authorization = options.headers['Authorization'] as String?;
        final account = AuthMockData.accounts.firstWhere(
          (account) =>
              authorization ==
              'Bearer ${AuthMockData.tokenPrefix}${account['email']}',
        );
        return handler.resolve(_ok(options, account));
      }
      if (path == '/feeds') {
        return handler.resolve(
          _ok(options, {'items': <dynamic>[], 'nextCursor': null}),
        );
      }
      if (path.startsWith('/feeds/') && path.endsWith('/comments')) {
        return handler.resolve(
          _ok(options, {
            'items': [
              {
                'id': 'c-1',
                'text': 'Còn hàng không bạn?',
                'createdAt': '2026-12-01T09:00:00.000Z',
                'author': {'id': 'u-buyer', 'fullName': 'Người mua'},
              },
            ],
            'nextCursor': null,
          }),
        );
      }
      if (path.startsWith('/feeds/') && path.endsWith('/reach')) {
        return handler.resolve(_ok(options, null));
      }
      if (path.startsWith('/feeds/')) {
        final id = path.substring('/feeds/'.length);
        if (id == postId) return handler.resolve(_ok(options, _post(id)));
        return handler.reject(
          DioException(
            requestOptions: options,
            response: Response(requestOptions: options, statusCode: 404),
            type: DioExceptionType.badResponse,
          ),
        );
      }
      if (path == '/notifications' && options.method == 'GET') {
        return handler.resolve(
          Response(
            requestOptions: options,
            data: <String, dynamic>{
              'success': true,
              'data': [_commentNotification(linkPostId)],
              'pagination': {'page': 1, 'totalItems': 1, 'totalPages': 1},
            },
            statusCode: 200,
          ),
        );
      }
      if (path.startsWith('/notifications') ||
          path.startsWith('/listings') ||
          path.startsWith('/home') ||
          path.startsWith('/catalog')) {
        return handler.resolve(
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
      }
      handler.next(options);
    },
  );
  dio.interceptors.add(api);
  addTearDown(() => dio.interceptors.remove(api));
  final repo = MockAuthRepository(latency: Duration.zero);
  final bloc = AuthBloc(repo)..add(const AuthCheckRequested());
  await tester.runAsync(() => bloc.stream.first);
  final user = (await tester.runAsync(
    () => repo.login('minhanh@example.com', AuthMockData.password),
  ))!;
  bloc.add(LoggedIn(user));
  final router = createAppRouter(bloc);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: bloc),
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
  return router;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 15; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

const _title = 'Bài viết của bạn có bình luận mới';
const _comment = 'Còn hàng không bạn?';

/// Từ trang chủ mở chuông thông báo
Future<void> _openNotifications(GoRouter router, WidgetTester tester) async {
  router.push('/notifications');
  await _settle(tester);
  expect(find.text(_title), findsOneWidget);
}

/// Đóng bảng bình luận bằng cách bấm lớp nền phía trên
Future<void> _closeSheet(WidgetTester tester) async {
  await tester.tapAt(const Offset(20, 40));
  await _settle(tester);
  expect(find.byType(DraggableScrollableSheet), findsNothing);
}

void main() {
  testWidgets(
    'bấm thông báo bình luận thì mở bài cùng bình luận, không văng lỗi',
    (tester) async {
      final router = await _openApp(tester, postId: 'p-1');
      router.go('/home');
      await _settle(tester);
      await _openNotifications(router, tester);

      await tester.tap(find.text(_title));
      await _settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(ErrorWidget), findsNothing);
      expect(router.routeInformationProvider.value.uri.path, '/feeds');
      expect(find.byType(DraggableScrollableSheet), findsOneWidget);
      expect(find.text(_comment), findsOneWidget);

      // Đóng bình luận rồi bấm lại đúng thông báo đó: vẫn mở lại bài
      await _closeSheet(tester);
      expect(router.routeInformationProvider.value.uri.toString(), '/feeds');
      await _openNotifications(router, tester);
      await tester.tap(find.text(_title));
      await _settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.text(_comment), findsOneWidget);
    },
  );

  testWidgets('bài đã bị xoá thì báo bài không còn, không văng lỗi', (
    tester,
  ) async {
    final router = await _openApp(tester, linkPostId: 'gone');
    router.go('/home');
    await _settle(tester);
    await _openNotifications(router, tester);

    await tester.tap(find.text(_title));
    await _settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(DraggableScrollableSheet), findsNothing);
    expect(find.text('Bài viết không còn hiển thị.'), findsOneWidget);
    // Chờ toast tự đóng để không còn Timer treo khi test kết thúc
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('mở link bài từ banner push khi đang ở trang chủ', (
    tester,
  ) async {
    final router = await _openApp(tester, postId: 'p-1');
    router.go('/home');
    await _settle(tester);

    await openAppLink(router, '/feeds?post=p-1');
    await _settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.text(_comment), findsOneWidget);
  });

  testWidgets('link ngoài các tab chính vẫn push để Back quay lại', (
    tester,
  ) async {
    final router = await _openApp(tester, postId: 'p-1');
    router.go('/home');
    await _settle(tester);
    await _openNotifications(router, tester);

    unawaited(openAppLink(router, '/notifications'));
    await _settle(tester);

    expect(tester.takeException(), isNull);
    expect(router.canPop(), isTrue);
  });
}
