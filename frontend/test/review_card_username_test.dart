import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/account/views/public_profile/profile_reviews.dart';

void main() {
  Map review(Map author) => {
    'id': 'r1',
    'stars': 5,
    'comment': 'Good',
    'tags': const [],
    'fromSeller': false,
    'createdAt': '2026-12-01T10:00:00Z',
    'author': author,
    'trade': {'title': 'Case', 'price': '332500', 'image': null},
  };

  Future<void> pump(WidgetTester tester, Map author) => tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(body: ReviewCard(row: review(author), isOwner: true)),
    ),
  );

  testWidgets('review card shows the author @username under the name', (
    tester,
  ) async {
    await pump(tester, {
      'id': 'u1',
      'fullName': 'User chuyên táo',
      'username': 'userchuyentao',
    });
    expect(find.text('User chuyên táo'), findsOneWidget);
    expect(find.text('@userchuyentao'), findsOneWidget);
  });

  testWidgets('review card without a username shows only the name', (
    tester,
  ) async {
    await pump(tester, {'id': 'u1', 'fullName': 'Lan Store'});
    expect(find.text('Lan Store'), findsOneWidget);
    expect(find.textContaining('@'), findsNothing);
  });
}
