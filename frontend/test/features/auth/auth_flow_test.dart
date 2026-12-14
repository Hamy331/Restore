import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/data/models/enums/user_role.dart';
import 'package:restore/features/auth/utils/auth_route_guard.dart';
import 'package:restore/features/auth/bloc/auth/auth_bloc.dart';
import 'package:restore/features/auth/bloc/auth/auth_event.dart';
import 'package:restore/features/auth/bloc/auth/auth_state.dart';
import '../../fakes/auth/auth_mock_data.dart';
import 'package:restore/features/auth/repositories/auth_repository.dart';
import 'package:restore/data/models/user_model.dart';
import '../../fakes/auth/mock_auth_repository.dart';

/// Secure storage giả trong bộ nhớ (giống token_storage_test)
Map<String, String> _fakeSecureStorage() {
  final values = <String, String>{};
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
        (call) async {
          final args = Map<String, dynamic>.from(call.arguments as Map);
          final key = args['key'] as String?;
          switch (call.method) {
            case 'write':
              values[key!] = args['value'] as String;
            case 'read':
              return values[key];
            case 'delete':
              values.remove(key);
          }
          return null;
        },
      );
  return values;
}

/// Repository giả: người dùng lưu sẵn trên máy + kết quả hỏi máy chủ (chờ [server])
class _CachedSessionRepository implements AuthRepository {
  _CachedSessionRepository(this.cached, this.server);

  final UserModel? cached;
  final Completer<UserModel?> server;

  @override
  Future<UserModel?> cachedUser() async => cached;

  @override
  Future<UserModel?> restoreSession() => server.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const user = UserModel(
    id: 'u1',
    email: 'a@b.c',
    fullName: 'A',
    username: 'a',
  );

  group('authRouteRedirect', () {
    test('đang kiểm tra phiên: giữ ở /splash và nhớ trang định vào', () {
      expect(
        authRouteRedirect(const AuthChecking(), Uri.parse('/account')),
        '/splash?from=%2Faccount',
      );
      expect(
        authRouteRedirect(const AuthChecking(), Uri.parse('/splash')),
        isNull,
      );
    });

    test('mở app vào Home hoặc trang có thể xem từ liên kết', () {
      const signedIn = AuthAuthenticated(user);
      expect(authRouteRedirect(signedIn, Uri.parse('/splash')), '/home');
      expect(
        authRouteRedirect(signedIn, Uri.parse('/splash?from=%2Faccount')),
        '/account',
      );
      expect(
        authRouteRedirect(const AuthUnauthenticated(), Uri.parse('/splash')),
        '/home',
      );
      expect(
        authRouteRedirect(
          const AuthUnauthenticated(),
          Uri.parse('/splash?from=%2Faccount'),
        ),
        '/home',
      );
      expect(
        authRouteRedirect(
          const AuthUnauthenticated(),
          Uri.parse('/splash?from=%2Flistings%2Fx1'),
        ),
        '/listings/x1',
      );
    });

    test(
      'chưa đăng nhập vào trang cần tài khoản: sang /login, xong quay lại',
      () {
        const guest = AuthUnauthenticated();
        expect(authRouteRedirect(guest, Uri.parse('/home')), isNull);
        expect(
          authRouteRedirect(guest, Uri.parse('/account')),
          '/login?from=%2Faccount',
        );
        expect(
          authRouteRedirect(
            const AuthAuthenticated(user),
            Uri.parse('/login?from=%2Faccount'),
          ),
          '/account',
        );
        expect(
          authRouteRedirect(
            const AuthAuthenticated(user),
            Uri.parse('/register'),
          ),
          '/home',
        );
      },
    );

    test('desktop: khách đang xem trang thì đăng nhập trong hộp tại chỗ', () {
      const guest = AuthUnauthenticated();
      final listing = Uri.parse('/listings/x1');
      String? target(String current, String next) =>
          loginDialogTarget(guest, Uri.parse(current), Uri.parse(next));

      // Vào trang cần tài khoản: mở hộp, đăng nhập xong mới sang trang đó
      expect(target('/home', '/trusted-shops'), '/trusted-shops');
      // Trang tự gọi /login?from=chính nó: đăng nhập xong ở lại
      expect(
        target('/listings/x1', loginPath(from: '/listings/x1')),
        '/listings/x1',
      );
      expect(target('/home', '/login'), '/home');
      // Trang công khai, cùng trang, hoặc đang ở trang auth: đi bình thường
      expect(target('/home', '/listings/x1'), isNull);
      expect(target('/account', '/account'), isNull);
      expect(target('/register', '/login'), isNull);
      expect(target('/splash', '/account'), isNull);
      expect(
        loginDialogTarget(
          const AuthAuthenticated(user),
          listing,
          Uri.parse('/trusted-shops'),
        ),
        isNull,
      );
    });

    test('quay lại từ /login: về trang đang xem, không có thì về Home', () {
      String back(String from) =>
          loginBackPath(Uri.parse(loginPath(from: from)));
      expect(back('/listings/x1'), '/listings/x1');
      expect(back('/create-listing/category'), '/home');
      expect(back('//evil.com'), '/home');
      expect(loginBackPath(Uri.parse('/login')), '/home');
    });

    test(
      'tự đăng xuất: ở lại trang công khai, trang cần tài khoản về Home',
      () {
        const loggedOut = AuthUnauthenticated(loggedOut: true);
        expect(authRouteRedirect(loggedOut, Uri.parse('/listings/x1')), isNull);
        expect(authRouteRedirect(loggedOut, Uri.parse('/account')), '/home');
        // Hết phiên thì vẫn mời đăng nhập lại rồi quay về đúng trang
        expect(
          authRouteRedirect(
            const AuthUnauthenticated(sessionExpired: true),
            Uri.parse('/account'),
          ),
          '/login?from=%2Faccount',
        );
      },
    );

    test('desktop không có trang /login: hiện trang đang xem rồi mở hộp', () {
      ({String page, String target}) fallback(String login) =>
          desktopLoginFallback(Uri.parse(login));
      expect(fallback('/login'), (page: '/home', target: '/home'));
      expect(fallback(loginPath(from: '/listings/x1')), (
        page: '/listings/x1',
        target: '/listings/x1',
      ));
      expect(fallback(loginPath(from: '/account')), (
        page: '/home',
        target: '/account',
      ));
      expect(fallback('/login?from=//evil.com'), (
        page: '/home',
        target: '/home',
      ));
    });

    test('bỏ from trỏ ra ngoài app hoặc về trang auth', () {
      const signedIn = AuthAuthenticated(user);
      expect(
        authRouteRedirect(signedIn, Uri.parse('/login?from=//evil.com')),
        '/home',
      );
      expect(
        authRouteRedirect(signedIn, Uri.parse('/login?from=%2Fregister')),
        '/home',
      );
    });
  });

  group('người dùng lưu sẵn trên máy', () {
    const fresh = UserModel(
      id: 'u1',
      email: 'a@b.c',
      fullName: 'A Mới',
      username: 'a',
    );

    test(
      'mở app vào ngay bằng người dùng đã lưu, rồi cập nhật từ máy chủ',
      () async {
        final server = Completer<UserModel?>();
        final bloc = AuthBloc(_CachedSessionRepository(user, server))
          ..add(const AuthCheckRequested());
        final states = <AuthState>[];
        final sub = bloc.stream.listen(states.add);
        await pumpEventQueue();
        // Chưa có phản hồi máy chủ mà đã vào app
        expect(states, [const AuthAuthenticated(user)]);
        server.complete(fresh);
        await pumpEventQueue();
        expect(states, [
          const AuthAuthenticated(user),
          const AuthAuthenticated(fresh),
        ]);
        await sub.cancel();
        await bloc.close();
      },
    );

    test(
      'máy chủ từ chối phiên đã lưu thì về đăng nhập, báo hết hạn',
      () async {
        final bloc = AuthBloc(
          _CachedSessionRepository(user, Completer()..complete(null)),
        )..add(const AuthCheckRequested());
        await expectLater(
          bloc.stream,
          emitsInOrder([
            const AuthAuthenticated(user),
            const AuthUnauthenticated(sessionExpired: true),
          ]),
        );
        await bloc.close();
      },
    );

    test('chưa từng đăng nhập thì không có người dùng lưu sẵn', () async {
      final bloc = AuthBloc(
        _CachedSessionRepository(null, Completer()..complete(null)),
      )..add(const AuthCheckRequested());
      await expectLater(bloc.stream, emits(const AuthUnauthenticated()));
      await bloc.close();
    });
  });

  group('MockAuthRepository + AuthBloc', () {
    late Map<String, String> storage;
    setUp(() => storage = _fakeSecureStorage());

    test('đăng nhập xong mở lại app vẫn còn phiên (luôn ghi nhớ)', () async {
      final repository = MockAuthRepository(latency: Duration.zero);
      final signedIn = await repository.login(
        'MinhAnh@example.com',
        AuthMockData.password,
      );
      expect(signedIn.fullName, 'Nguyễn Minh Anh');
      expect(storage, isNotEmpty);
      // Người dùng được lưu cùng phiên, đọc lại không cần mạng
      expect((await repository.cachedUser())?.id, 'user_me');

      // "Mở lại app": bloc mới, repository mới, cùng storage
      final bloc = AuthBloc(MockAuthRepository(latency: Duration.zero))
        ..add(const AuthCheckRequested());
      await expectLater(
        bloc.stream,
        emits(
          isA<AuthAuthenticated>().having((s) => s.user.id, 'id', 'user_me'),
        ),
      );
      await bloc.close();
    });

    test('sai mật khẩu báo lỗi, đăng xuất xóa phiên', () async {
      final repository = MockAuthRepository(latency: Duration.zero);
      await expectLater(
        repository.login('minhanh@example.com', 'sai'),
        throwsA(isA<AuthException>()),
      );
      final admin = await repository.login(
        'admin@restore.vn',
        AuthMockData.password,
      );
      expect(admin.role, UserRole.admin);
      await repository.logout();
      expect(storage, isEmpty);
      expect(await repository.restoreSession(), isNull);
      expect(await repository.cachedUser(), isNull);
    });

    test('đăng ký, xác minh OTP thì đăng nhập luôn', () async {
      final repository = MockAuthRepository(latency: Duration.zero);
      await repository.register(
        email: 'new@restore.vn',
        password: AuthMockData.password,
        username: 'new_user',
        fullName: 'Người Mới',
      );
      await expectLater(
        repository.login('new@restore.vn', AuthMockData.password),
        throwsA(
          isA<AuthException>().having(
            (e) => e.code,
            'code',
            'EMAIL_NOT_VERIFIED',
          ),
        ),
      );
      final verified = await repository.verifyRegistrationOtp(
        'new@restore.vn',
        AuthMockData.otp,
      );
      expect(verified.fullName, 'Người Mới');
      expect((await repository.restoreSession())?.email, 'new@restore.vn');
    });

    test('ApiClient báo hết phiên thì AuthBloc về chưa đăng nhập', () async {
      final expired = StreamController<void>();
      final bloc = AuthBloc(
        MockAuthRepository(latency: Duration.zero),
        sessionExpired: expired.stream,
      )..add(const LoggedIn(user));
      await expectLater(bloc.stream, emits(isA<AuthAuthenticated>()));
      expired.add(null);
      await expectLater(
        bloc.stream,
        emits(const AuthUnauthenticated(sessionExpired: true)),
      );
      await bloc.close();
      await expired.close();
    });
  });
}
