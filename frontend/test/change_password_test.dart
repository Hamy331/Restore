import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/account/views/change_password/change_password_view.dart';
import 'package:restore/features/auth/repositories/auth_repository.dart';

/// Ghi lại lần gọi đổi mật khẩu; [error] khác null thì ném lỗi đó
class _FakeAuthRepository extends Fake implements AuthRepository {
  final calls = <(String?, String)>[];
  AuthException? error;

  @override
  Future<void> changePassword({
    String? currentPassword,
    required String newPassword,
  }) async {
    calls.add((currentPassword, newPassword));
    if (error != null) throw error!;
  }
}

/// Trang gốc có nút mở trang đổi mật khẩu, giữ kết quả trả về khi đóng
Future<List<bool?>> _pump(
  WidgetTester tester,
  _FakeAuthRepository repository, {
  bool first = false,
}) async {
  final results = <bool?>[];
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => Scaffold(
          body: TextButton(
            onPressed: () async => results.add(
              await context.push<bool>(
                ChangePasswordView.location(hasPassword: !first),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
      GoRoute(
        path: ChangePasswordView.path,
        builder: (_, state) => ChangePasswordView(
          firstPassword: state.uri.queryParameters['first'] == '1',
          repository: repository,
        ),
      ),
    ],
  );
  await tester.pumpWidget(
    MaterialApp.router(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return results;
}

Finder _field(String key) => find.byKey(ValueKey('change-password-$key'));

Future<void> _fill(
  WidgetTester tester, {
  String? current,
  required String next,
  required String confirm,
}) async {
  if (current != null) await tester.enterText(_field('current'), current);
  await tester.enterText(_field('new'), next);
  await tester.enterText(_field('confirm'), confirm);
}

Future<void> _submit(WidgetTester tester) async {
  await tester.tap(_field('submit'));
  await tester.pumpAndSettle();
}

/// Chờ toast báo thành công tự đóng (hẹn giờ 3 giây)
Future<void> _waitToast(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('checks the three fields before calling the server', (
    tester,
  ) async {
    final repository = _FakeAuthRepository();
    await _pump(tester, repository);
    expect(find.text('Đổi mật khẩu'), findsOneWidget);
    expect(_field('current'), findsOneWidget);

    await _submit(tester);
    expect(find.text('Vui lòng nhập mật khẩu hiện tại.'), findsOneWidget);
    expect(
      find.text('Mật khẩu cần 8-72 ký tự, có chữ hoa, chữ thường và chữ số.'),
      findsOneWidget,
    );

    await _fill(
      tester,
      current: 'Current123',
      next: 'Current123',
      confirm: 'Current123',
    );
    await _submit(tester);
    expect(
      find.text('Mật khẩu mới phải khác mật khẩu hiện tại.'),
      findsOneWidget,
    );

    await _fill(
      tester,
      current: 'Current123',
      next: 'Changed123',
      confirm: 'Changed124',
    );
    await _submit(tester);
    expect(find.text('Mật khẩu nhập lại chưa khớp.'), findsOneWidget);
    expect(repository.calls, isEmpty);
  });

  testWidgets('shows a wrong current password under its field', (tester) async {
    final repository = _FakeAuthRepository()
      ..error = const AuthException(
        'Mật khẩu hiện tại không đúng.',
        code: 'WRONG_PASSWORD',
        field: 'currentPassword',
      );
    final results = await _pump(tester, repository);
    await _fill(
      tester,
      current: 'Wrong1234',
      next: 'Changed123',
      confirm: 'Changed123',
    );
    await _submit(tester);
    expect(repository.calls, [('Wrong1234', 'Changed123')]);
    expect(find.text('Mật khẩu hiện tại không đúng.'), findsOneWidget);
    // Trang vẫn mở để nhập lại
    expect(_field('submit'), findsOneWidget);
    expect(results, isEmpty);
  });

  testWidgets('saves the new password and closes with true', (tester) async {
    final repository = _FakeAuthRepository();
    final results = await _pump(tester, repository);
    await _fill(
      tester,
      current: 'Current123',
      next: 'Changed123',
      confirm: 'Changed123',
    );
    await _submit(tester);
    expect(repository.calls, [('Current123', 'Changed123')]);
    expect(results, [true]);
    expect(_field('submit'), findsNothing);
    expect(
      find.text('Đã đổi mật khẩu. Các thiết bị khác đã được đăng xuất.'),
      findsOneWidget,
    );
    await _waitToast(tester);
  });

  testWidgets('a Google-only account sets a first password without the '
      'current one', (tester) async {
    final repository = _FakeAuthRepository();
    final results = await _pump(tester, repository, first: true);
    expect(find.text('Đặt mật khẩu'), findsOneWidget);
    expect(_field('current'), findsNothing);

    await _fill(tester, next: 'FirstPass1', confirm: 'FirstPass1');
    await _submit(tester);
    expect(repository.calls, [(null, 'FirstPass1')]);
    expect(results, [true]);
    expect(
      find.text(
        'Đã đặt mật khẩu. Giờ bạn có thể đăng nhập bằng email và mật khẩu.',
      ),
      findsOneWidget,
    );
    await _waitToast(tester);
  });

  testWidgets('shows the server wait time when rate limited', (tester) async {
    final repository = _FakeAuthRepository()
      ..error = const AuthException(
        'Bạn đã nhập sai mật khẩu quá nhiều lần. Vui lòng thử lại sau 15 phút.',
        code: 'RATE_LIMITED',
      );
    await _pump(tester, repository);
    await _fill(
      tester,
      current: 'Current123',
      next: 'Changed123',
      confirm: 'Changed123',
    );
    await _submit(tester);
    expect(find.byKey(const ValueKey('change-password-error')), findsOneWidget);
    expect(find.textContaining('15 phút'), findsOneWidget);
  });
}
