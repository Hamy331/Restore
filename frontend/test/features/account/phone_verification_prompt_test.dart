import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/account/models/profile_models.dart';
import 'package:restore/features/account/widgets/phone_verification_prompt.dart';

import '../../support/fake_profile_repository.dart';

class _Profiles extends FakeProfileRepository {
  _Profiles({this.verified = false, this.fails = false});
  final bool verified, fails;
  int reads = 0;

  @override
  Future<ProfileData> getMe() async {
    reads++;
    if (fails) throw Exception('offline');
    return ProfileData(
      id: 'me',
      fullName: 'Người bán',
      username: 'nguoiban',
      followerCount: 0,
      followingCount: 0,
      ratingAverage: 0,
      phoneVerified: verified,
    );
  }
}

const _delegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

/// Trang có nút gọi [ensurePhoneVerified], ghi lại kết quả
Future<List<bool>> _pumpCheck(WidgetTester tester, _Profiles profiles) async {
  final results = <bool>[];
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: _delegates,
      supportedLocales: const [Locale('vi')],
      locale: const Locale('vi'),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => results.add(
              await ensurePhoneVerified(context, repository: profiles),
            ),
            child: const Text('Đăng tin'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Đăng tin'));
  await tester.pumpAndSettle();
  return results;
}

DioException _error(int status, Object? body) {
  final request = RequestOptions(path: '/conversations');
  return DioException(
    requestOptions: request,
    response: Response(requestOptions: request, statusCode: status, data: body),
  );
}

void main() {
  test('recognises the server refusal for an unverified phone', () {
    expect(
      ApiClient.isPhoneNotVerified(
        _error(403, {'success': false, 'code': 'PHONE_NOT_VERIFIED'}),
      ),
      isTrue,
    );
    expect(
      ApiClient.isPhoneNotVerified(_error(403, {'code': 'FORBIDDEN'})),
      isFalse,
    );
    expect(
      ApiClient.isPhoneNotVerified(_error(401, {'code': 'PHONE_NOT_VERIFIED'})),
      isFalse,
    );
    expect(ApiClient.isPhoneNotVerified(Exception('x')), isFalse);
  });

  testWidgets('a verified phone goes straight to posting', (tester) async {
    final results = await _pumpCheck(tester, _Profiles(verified: true));
    expect(results, [true]);
    expect(find.text('Xác minh số điện thoại'), findsNothing);
  });

  testWidgets('an unverified phone is asked to verify first', (tester) async {
    final results = await _pumpCheck(tester, _Profiles());
    expect(find.text('Xác minh số điện thoại'), findsOneWidget);
    expect(find.text('Xác minh ngay'), findsOneWidget);

    await tester.tap(find.text('Để sau'));
    await tester.pumpAndSettle();
    expect(results, [false], reason: 'không xác minh thì không vào đăng tin');
    expect(find.text('Xác minh số điện thoại'), findsNothing);
  });

  testWidgets('an offline profile check lets the server decide', (
    tester,
  ) async {
    final results = await _pumpCheck(tester, _Profiles(fails: true));
    expect(results, [true]);
    expect(find.text('Xác minh số điện thoại'), findsNothing);
  });

  testWidgets('a server refusal opens one prompt at a time', (tester) async {
    final events = StreamController<void>.broadcast();
    addTearDown(events.close);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('Chat')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      PhoneVerificationListener(
        router: router,
        events: events.stream,
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: _delegates,
          supportedLocales: const [Locale('vi')],
          locale: const Locale('vi'),
        ),
      ),
    );

    events
      ..add(null)
      ..add(null);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.tap(find.text('Để sau'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);

    // Lần chặn sau lại mời xác minh
    events.add(null);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
  });
}
