import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/feeds/widgets/feed_reach_observer.dart';

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: Scaffold(body: child),
);
void main() {
  testWidgets(
    'prefetched Feed cards count reach only after entering the scroll viewport',
    (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      var impressions = 0;
      await tester.pumpWidget(
        _app(
          Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              height: 200,
              child: ListView(
                controller: scroll,
                scrollCacheExtent: const ScrollCacheExtent.pixels(1000),
                children: [
                  const SizedBox(height: 300),
                  FeedReachObserver(
                    onVisible: () => impressions++,
                    child: const SizedBox(height: 100, child: Text('post')),
                  ),
                  const SizedBox(height: 1000),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(impressions, 0);
      scroll.jumpTo(200);
      await tester.pumpAndSettle();
      expect(impressions, greaterThan(0));
    },
  );
}
