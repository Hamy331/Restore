import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/core/theme/theme.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/auth/bloc/auth/auth_bloc.dart';
import 'package:restore/features/auth/repositories/auth_repository.dart';
import 'package:restore/features/auth/widgets/login_dialog.dart';

void main() {
  testWidgets('sign-up and forgot password open inside the login dialog', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 900);
    addTearDown(tester.view.reset);
    final repository = MockAuthRepository(latency: Duration.zero);

    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AuthBloc(repository),
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => LoginDialog(repository: repository),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Chào mừng trở lại'), findsOneWidget);

    // "Chưa có tài khoản? Đăng ký" nằm giữa hộp
    final dialog = tester.getRect(find.byType(Dialog));
    final prompt = tester.getRect(find.text('Chưa có tài khoản?'));
    final link = tester.getRect(find.widgetWithText(TextButton, 'Đăng ký'));
    final rowCenter = (prompt.left + link.right) / 2;
    expect((rowCenter - dialog.center.dx).abs(), lessThan(2));

    // Đăng ký: đổi bước trong hộp, không mở trang mới
    await tester.tap(find.widgetWithText(TextButton, 'Đăng ký'));
    await tester.pumpAndSettle();
    expect(find.text('Tạo tài khoản RoundStore'), findsOneWidget);
    expect(find.byType(Dialog), findsOneWidget);
    await tester.tap(find.byTooltip('Quay lại đăng nhập'));
    await tester.pumpAndSettle();
    expect(find.text('Chào mừng trở lại'), findsOneWidget);

    // Quên mật khẩu rồi quay lại bằng dòng "Đã nhớ mật khẩu? Đăng nhập"
    await tester.tap(find.text('Quên mật khẩu?'));
    await tester.pumpAndSettle();
    expect(find.text('Đặt lại mật khẩu'), findsOneWidget);
    expect(find.text('Đã nhớ mật khẩu?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Đăng nhập'));
    await tester.pumpAndSettle();
    expect(find.text('Chào mừng trở lại'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
