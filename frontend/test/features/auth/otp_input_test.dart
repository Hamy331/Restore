import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/auth/repositories/auth_repository.dart';
import 'package:restore/features/auth/utils/auth_error_text.dart';
import 'package:restore/features/auth/widgets/otp_input.dart';

Future<List<String>> _pump(WidgetTester tester) async {
  final values = <String>[];
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: OtpInput(onChanged: values.add),
        ),
      ),
    ),
  );
  return values;
}

String _box(WidgetTester tester, int index) {
  final text = tester.widget<Text>(
    find.descendant(
      of: find.byKey(ValueKey('otp-box-$index')),
      matching: find.byType(Text),
    ),
  );
  return text.data ?? '';
}

Future<AppLocalizations> _l10n(WidgetTester tester, String locale) async {
  late AppLocalizations l10n;
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('vi')],
      locale: Locale(locale),
      home: Builder(
        builder: (context) {
          l10n = AppLocalizations.of(context)!;
          return const SizedBox();
        },
      ),
    ),
  );
  return l10n;
}

void main() {
  testWidgets('digits typed one by one land in order', (tester) async {
    final values = await _pump(tester);
    final field = find.byKey(const ValueKey('otp-field'));
    await tester.tap(field);
    var code = '';
    for (final digit in '433612'.split('')) {
      code += digit;
      await tester.enterText(field, code);
      await tester.pump();
    }
    expect(values.last, '433612');
    expect([for (var i = 0; i < 6; i++) _box(tester, i)].join(), '433612');
  });

  testWidgets('a pasted code fills every box and drops non-digits', (
    tester,
  ) async {
    final values = await _pump(tester);
    final field = find.byKey(const ValueKey('otp-field'));
    await tester.enterText(field, '12-34 56789');
    await tester.pump();
    expect(values.last, '123456');
    expect(_box(tester, 5), '6');
  });

  testWidgets('deleting removes the last digit only', (tester) async {
    final values = await _pump(tester);
    final field = find.byKey(const ValueKey('otp-field'));
    await tester.enterText(field, '4336');
    await tester.pump();
    await tester.enterText(field, '433');
    await tester.pump();
    expect(values.last, '433');
    expect(_box(tester, 3), '');
  });

  testWidgets('auth errors follow the app language', (tester) async {
    const error = AuthException(
      'Mã OTP đã hết hạn. Vui lòng yêu cầu mã mới.',
      code: 'OTP_EXPIRED',
    );
    const unknown = AuthException('Lỗi lạ từ máy chủ.', code: 'SOMETHING_NEW');

    final en = await _l10n(tester, 'en');
    expect(authErrorOf(en, error), en.authErrOtpExpired);
    expect(authErrorOf(en, unknown), en.commonActionFailed);

    final vi = await _l10n(tester, 'vi');
    expect(authErrorOf(vi, error), vi.authErrOtpExpired);
    expect(authErrorOf(vi, unknown), 'Lỗi lạ từ máy chủ.');
  });

  testWidgets('OTP wait and email delivery errors have their own text', (
    tester,
  ) async {
    const wait = AuthException(
      'Vui lòng chờ 42 giây.',
      code: 'OTP_RATE_LIMITED',
    );
    const failed = AuthException('x', code: 'EMAIL_DELIVERY_FAILED');
    const sandbox = AuthException('x', code: 'EMAIL_PROVIDER_RESTRICTED');

    final en = await _l10n(tester, 'en');
    expect(authErrorOf(en, wait), en.authErrOtpWait);
    expect(authErrorOf(en, failed), en.authErrEmailDelivery);
    expect(authErrorOf(en, sandbox), en.authErrEmailDelivery);

    final vi = await _l10n(tester, 'vi');
    expect(authErrorOf(vi, wait), vi.authErrOtpWait);
    expect(authErrorOf(vi, failed), vi.authErrEmailDelivery);
  });
}
