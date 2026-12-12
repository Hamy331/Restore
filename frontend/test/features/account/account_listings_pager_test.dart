import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/account/views/account/widgets/account_listings.dart';

Widget _wrap(Widget child) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('pager shows first, last and pages around the current one', (
    tester,
  ) async {
    int? picked;
    await tester.pumpWidget(
      _wrap(
        AccountListingsPager(page: 5, pageCount: 9, onPage: (p) => picked = p),
      ),
    );

    for (final page in [1, 4, 5, 6, 9]) {
      expect(find.byKey(ValueKey('account-listings-page-$page')), findsOne);
    }
    for (final page in [2, 3, 7, 8]) {
      expect(find.byKey(ValueKey('account-listings-page-$page')), findsNothing);
    }
    expect(find.text('…'), findsNWidgets(2));

    await tester.tap(find.byKey(const ValueKey('account-listings-page-9')));
    expect(picked, 9);
    await tester.tap(find.byTooltip('Trang trước'));
    expect(picked, 4);
  });

  testWidgets('pager hides itself when everything fits on one page', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(AccountListingsPager(page: 1, pageCount: 1, onPage: (_) {})),
    );
    expect(find.byKey(const ValueKey('account-listings-pager')), findsNothing);
  });
}
