import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/data/models/user_model.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/auth/bloc/auth/auth_bloc.dart';
import 'package:restore/features/auth/bloc/auth/auth_state.dart';
import 'package:restore/features/auth/bloc/forms/auth_form_cubit.dart';
import 'package:restore/features/auth/bloc/forms/google_auth_cubit.dart';
import 'package:restore/features/auth/repositories/auth_repository.dart';
import 'package:restore/features/auth/widgets/auth_google_sign_in.dart';
import 'package:restore/features/auth/widgets/auth_primitives.dart';
import 'package:restore/services/google_sign_in_service.dart';
import 'package:restore/shared/widgets/app_button.dart';

const _user = UserModel(
  id: 'u-google',
  email: 'nguoi.moi@gmail.com',
  fullName: 'Người Mới',
  username: 'nguoi.moi',
);

/// Dịch vụ Google giả: trả kết quả đặt trước, đếm số lần được gọi
class _FakeGoogle implements GoogleSignInService {
  _FakeGoogle({this.supported = true});

  @override
  final bool supported;
  Future<String?> Function() onSignIn = () async => 'id-token';
  Future<String?> Function() onRedirect = () async => null;
  int signInCalls = 0;

  @override
  Future<String?> signIn() {
    signInCalls++;
    return onSignIn();
  }

  @override
  Future<String?> redirectResult() => onRedirect();
}

class _FakeRepository extends Fake implements AuthRepository {
  final tokens = <String>[];
  Future<UserModel> Function(String idToken)? onLogin;

  @override
  Future<UserModel> loginWithGoogle(String idToken) async {
    tokens.add(idToken);
    return onLogin?.call(idToken) ?? _user;
  }
}

void main() {
  late _FakeGoogle google;
  late _FakeRepository repository;
  late GoogleAuthCubit cubit;

  setUp(() {
    google = _FakeGoogle();
    repository = _FakeRepository();
    cubit = GoogleAuthCubit(repository, google);
  });

  tearDown(() => cubit.close());

  group('GoogleAuthCubit', () {
    test('opens Google in the same tap, then exchanges the token', () async {
      final states = <AuthFormState<UserModel>>[];
      final sub = cubit.stream.listen(states.add);
      final done = cubit.signIn();
      // Gọi Firebase trước mọi await (trình duyệt chỉ cho mở popup trong lượt bấm)
      expect(google.signInCalls, 1);
      await done;
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(repository.tokens, ['id-token']);
      expect(states.map((s) => s.status), [
        AuthFormStatus.loading,
        AuthFormStatus.success,
      ]);
      expect(states.last.result, _user);
    });

    test('closing the Google window goes back to idle quietly', () async {
      google.onSignIn = () async =>
          throw const GoogleSignInException('cancelled');
      await cubit.signIn();
      expect(cubit.state, const AuthFormState<UserModel>());
      expect(repository.tokens, isEmpty);
    });

    test('device errors keep their code', () async {
      google.onSignIn = () async =>
          throw const GoogleSignInException('popup-blocked');
      await cubit.signIn();
      expect(cubit.state.status, AuthFormStatus.failure);
      expect(cubit.state.error?.code, 'popup-blocked');
    });

    test('backend refusal keeps its code and message', () async {
      repository.onLogin = (_) async => throw const AuthException(
        'Tài khoản đã bị tạm ngưng hoặc vô hiệu hóa.',
        code: 'ACCOUNT_DISABLED',
      );
      await cubit.signIn();
      expect(cubit.state.status, AuthFormStatus.failure);
      expect(cubit.state.error?.code, 'ACCOUNT_DISABLED');
      expect(
        cubit.state.error?.message,
        'Tài khoản đã bị tạm ngưng hoặc vô hiệu hóa.',
      );
    });

    test(
      'mobile browser redirect keeps loading until the page leaves',
      () async {
        google.onSignIn = () async => null;
        await cubit.signIn();
        expect(cubit.state.status, AuthFormStatus.loading);
        expect(repository.tokens, isEmpty);
      },
    );

    test('a second tap while signing in is ignored', () async {
      final pending = Completer<String?>();
      google.onSignIn = () => pending.future;
      final first = cubit.signIn();
      await cubit.signIn();
      expect(google.signInCalls, 1);
      pending.complete('id-token');
      await first;
      expect(repository.tokens, ['id-token']);
    });

    test('returning from the Google page finishes the sign in', () async {
      google.onRedirect = () async => 'redirect-token';
      await cubit.resumeRedirect();
      expect(repository.tokens, ['redirect-token']);
      expect(cubit.state.status, AuthFormStatus.success);
    });

    test('no pending redirect leaves the page alone', () async {
      final states = <AuthFormState<UserModel>>[];
      final sub = cubit.stream.listen(states.add);
      await cubit.resumeRedirect();
      await sub.cancel();
      expect(states, isEmpty);
      expect(repository.tokens, isEmpty);
    });
  });

  group('AuthGoogleSignIn', () {
    Future<AuthBloc> pump(
      WidgetTester tester, {
      Locale locale = const Locale('vi'),
    }) async {
      final authBloc = AuthBloc(repository);
      addTearDown(authBloc.close);
      await tester.pumpWidget(
        BlocProvider.value(
          value: authBloc,
          child: MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('vi'), Locale('en')],
            locale: locale,
            home: Scaffold(
              body: Column(
                children: [
                  AppButton(
                    label: 'Đăng nhập',
                    onPressed: () {},
                    height: authActionButtonHeight,
                    borderRadius: authActionButtonRadius,
                  ),
                  AuthGoogleSignIn(repository: repository, service: google),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      return authBloc;
    }

    testWidgets('signing in with Google logs the app in', (tester) async {
      final authBloc = await pump(tester);
      final mainButton = tester.getRect(find.byType(ElevatedButton));
      final googleButton = tester.getRect(find.byType(OutlinedButton));
      expect(googleButton.size, mainButton.size);
      expect(googleButton.left, mainButton.left);
      await tester.tap(find.text('Tiếp tục với Google'));
      await tester.pump();
      await tester.pump();
      expect(repository.tokens, ['id-token']);
      expect(authBloc.state, const AuthAuthenticated(_user));
    });

    testWidgets('shows a loading label while waiting for Google', (
      tester,
    ) async {
      final pending = Completer<String?>();
      google.onSignIn = () => pending.future;
      await pump(tester, locale: const Locale('en'));
      await tester.tap(find.text('Continue with Google'));
      await tester.pump();
      expect(find.text('Signing in with Google…'), findsOneWidget);
      pending.complete(null);
    });

    testWidgets('explains a blocked popup', (tester) async {
      google.onSignIn = () async =>
          throw const GoogleSignInException('popup-blocked');
      await pump(tester, locale: const Locale('en'));
      await tester.tap(find.text('Continue with Google'));
      await tester.pump();
      expect(find.textContaining('blocked the Google sign-in'), findsOneWidget);
    });

    testWidgets('shows the backend message for unknown errors', (tester) async {
      repository.onLogin = (_) async => throw const AuthException(
        'Bạn thao tác quá nhanh.',
        code: 'RATE_LIMITED',
      );
      await pump(tester);
      await tester.tap(find.text('Tiếp tục với Google'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Bạn thao tác quá nhanh.'), findsOneWidget);
    });

    testWidgets('hidden where Google sign in is not supported', (tester) async {
      google = _FakeGoogle(supported: false);
      await pump(tester);
      expect(find.text('Tiếp tục với Google'), findsNothing);
      expect(find.text('hoặc'), findsNothing);
    });
  });
}
