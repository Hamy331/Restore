import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/modules/feed/repositories/feed_post_repository.dart';
import 'package:restore/modules/feed/views/feeds/feeds_view.dart';
import 'package:restore/modules/feed/views/post_composer/post_composer_view.dart';
import 'package:restore/modules/feeds/widgets/feed_reach_observer.dart';

class _DeniedPosts extends MockFeedPostRepository {
  @override
  Future<bool> canPost() async => false;
}

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: Scaffold(body: child),
);
void main() {
  for (final composer in [false, true]) {
    testWidgets(
      'canPost false hides writing UI in ${composer ? 'composer' : 'legacy Feed'}',
      (tester) async {
        await tester.pumpWidget(
          _app(
            composer
                ? PostComposerView(repository: _DeniedPosts())
                : FeedsView(repository: _DeniedPosts()),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Shop Professional'), findsOneWidget);
        expect(
          find.textContaining('Bạn vẫn có thể xem, thích và bình luận.'),
          findsOneWidget,
        );
        expect(find.byType(TextField), findsNothing);
      },
    );
  }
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
