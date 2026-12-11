import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/features/auth/repositories/auth_repository.dart';

/// Trả lời request theo đường dẫn; `null` = lỗi mạng
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.reply);

  final (int, Map<String, dynamic>)? Function(RequestOptions) reply;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final result = reply(options);
    if (result == null) throw const SocketExceptionLike();
    return ResponseBody.fromString(
      jsonEncode(result.$2),
      result.$1,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class SocketExceptionLike implements Exception {
  const SocketExceptionLike();
}

const _user = {'id': 'u1', 'email': 'a@b.c', 'fullName': 'A', 'username': 'a'};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Map<String, String> stored;
  late ApiClient client;
  late List<void> expiredEvents;

  setUp(() {
    stored = {
      'access_token': 'old-access',
      'refresh_token': 'old-refresh',
      'session_user': jsonEncode(_user),
    };
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          (call) async {
            final args = Map<String, dynamic>.from(call.arguments as Map);
            final key = args['key'] as String;
            switch (call.method) {
              case 'write':
                stored[key] = args['value'] as String;
              case 'read':
                return stored[key];
              case 'delete':
                stored.remove(key);
            }
            return null;
          },
        );
    client = ApiClient();
    final adapter = client.dio.httpClientAdapter;
    final refreshAdapter = client.refreshDio.httpClientAdapter;
    expiredEvents = [];
    final sub = client.sessionExpired.listen(expiredEvents.add);
    addTearDown(() {
      client.dio.httpClientAdapter = adapter;
      client.refreshDio.httpClientAdapter = refreshAdapter;
      sub.cancel();
    });
  });

  /// Máy chủ trả [status] cho /auth/refresh; [before] chạy trước khi trả (VD tab khác đổi token)
  void refreshReplies(int? status, {void Function()? before}) {
    client.refreshDio.httpClientAdapter = _FakeAdapter((_) {
      before?.call();
      return status == null ? null : (status, {'success': false});
    });
  }

  test(
    'changing the password keeps this device signed in with the new session',
    () async {
      final sent = <Object?>[];
      client.dio.httpClientAdapter = _FakeAdapter((options) {
        sent.add(options.data);
        return options.path == '/auth/change-password'
            ? (
                200,
                {
                  'success': true,
                  'data': {
                    'accessToken': 'next-access',
                    'refreshToken': 'next-refresh',
                    'expiresIn': 900,
                  },
                },
              )
            : null;
      });
      final repository = ApiAuthRepository(apiClient: client);
      await repository.changePassword(
        currentPassword: 'Old12345',
        newPassword: 'New12345',
      );
      expect(stored['access_token'], 'next-access');
      expect(stored['refresh_token'], 'next-refresh');
      expect(stored['session_user'], jsonEncode(_user));
      // Đặt mật khẩu đầu tiên (tài khoản Google): không gửi currentPassword
      await repository.changePassword(newPassword: 'First1234');
      expect(sent, [
        {'currentPassword': 'Old12345', 'newPassword': 'New12345'},
        {'newPassword': 'First1234'},
      ]);
    },
  );

  test(
    'a wrong current password keeps the session and reports its code',
    () async {
      client.dio.httpClientAdapter = _FakeAdapter(
        (_) => (
          400,
          {
            'success': false,
            'error': 'Mật khẩu hiện tại không đúng.',
            'code': 'WRONG_PASSWORD',
            'field': 'currentPassword',
          },
        ),
      );
      await expectLater(
        ApiAuthRepository(
          apiClient: client,
        ).changePassword(currentPassword: 'Wrong123', newPassword: 'New12345'),
        throwsA(
          isA<AuthException>().having((e) => e.code, 'code', 'WRONG_PASSWORD'),
        ),
      );
      expect(stored['refresh_token'], 'old-refresh');
    },
  );

  test('too many refresh calls (429) keep the session', () async {
    refreshReplies(429);
    expect(await client.refreshSession(), isFalse);
    expect(stored['refresh_token'], 'old-refresh');
    await pumpEventQueue();
    expect(expiredEvents, isEmpty);
  });

  test(
    'another tab rotating the token first does not sign this tab out',
    () async {
      // Tab kia đổi token xong ngay trước khi máy chủ từ chối token cũ của tab này
      refreshReplies(
        401,
        before: () {
          stored['access_token'] = 'new-access';
          stored['refresh_token'] = 'new-refresh';
        },
      );
      expect(await client.refreshSession(), isTrue);
      expect(stored['refresh_token'], 'new-refresh');
      await pumpEventQueue();
      expect(expiredEvents, isEmpty);
    },
  );

  test('a rejected refresh token still signs out', () async {
    refreshReplies(401);
    expect(await client.refreshSession(), isFalse);
    expect(stored.containsKey('refresh_token'), isFalse);
    await pumpEventQueue();
    expect(expiredEvents, hasLength(1));
  });

  test(
    'opening the app offline with an expired access token keeps the user signed in',
    () async {
      client.dio.httpClientAdapter = _FakeAdapter(
        (options) =>
            options.path == '/auth/me' ? (401, {'success': false}) : null,
      );
      refreshReplies(null);
      final user = await ApiAuthRepository(apiClient: client).restoreSession();
      expect(user?.id, 'u1');
      expect(stored['refresh_token'], 'old-refresh');
    },
  );

  test('opening the app with a revoked session signs out', () async {
    client.dio.httpClientAdapter = _FakeAdapter(
      (options) =>
          options.path == '/auth/me' ? (401, {'success': false}) : null,
    );
    refreshReplies(401);
    expect(await ApiAuthRepository(apiClient: client).restoreSession(), isNull);
    expect(stored.containsKey('refresh_token'), isFalse);
  });
}
