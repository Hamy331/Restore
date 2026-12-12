import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/feeds/models/feed_models.dart';
import 'package:restore/features/feeds/widgets/feed_media_grid.dart';
import 'package:restore/features/feeds/widgets/feed_video_player.dart';

/// Lưới ảnh / video của bài Bảng tin: số ô, ô "+N" và mở trình xem đúng vị trí
void main() {
  List<FeedMedia> photos(int count) => [
    for (var i = 0; i < count; i++) FeedMedia.image('assets/images/p$i.jpg'),
  ];

  Future<void> pumpGrid(WidgetTester tester, List<FeedMedia> media) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(8),
            child: FeedMediaGrid(media: media),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Finder arrow(String direction) => find.descendant(
    of: find.byKey(ValueKey('feed-viewer-$direction')),
    matching: find.byType(IconButton),
  );

  Finder tile(int index) => find.byKey(ValueKey('feed-media-$index'));

  for (final (count, shown) in [(1, 1), (2, 2), (3, 3), (4, 4), (7, 4)]) {
    testWidgets('$count photos show $shown tiles', (tester) async {
      await pumpGrid(tester, photos(count));
      for (var i = 0; i < 6; i++) {
        expect(tile(i), i < shown ? findsOneWidget : findsNothing);
      }
      expect(find.text('+3'), count == 7 ? findsOneWidget : findsNothing);
    });
  }

  testWidgets('large tile on top, the rest share one row below', (
    tester,
  ) async {
    await pumpGrid(tester, photos(4));
    final top = tester.getRect(tile(0));
    final below = [for (var i = 1; i <= 3; i++) tester.getRect(tile(i))];
    expect(top.width, closeTo(384, 0.5));
    for (final rect in below) {
      expect(rect.top, greaterThan(top.bottom));
      expect(rect.width, closeTo(below.first.width, 0.5));
      expect(rect.height, closeTo(rect.width, 0.5), reason: 'ô vuông');
    }
  });

  testWidgets('two photos sit side by side as squares', (tester) async {
    await pumpGrid(tester, photos(2));
    final left = tester.getRect(tile(0)), right = tester.getRect(tile(1));
    expect(left.top, right.top);
    expect(left.height, closeTo(left.width, 0.5));
  });

  testWidgets('tapping a tile opens the viewer at that photo', (tester) async {
    await pumpGrid(tester, photos(6));
    await tester.tap(find.text('+2'));
    await tester.pumpAndSettle();
    expect(find.text('4/6'), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('5/6'), findsOneWidget);
    // Mũi tên hai bên (chuột / bàn phím)
    await tester.tap(arrow('next'));
    await tester.pumpAndSettle();
    expect(find.text('6/6'), findsOneWidget);
    expect(find.byKey(const ValueKey('feed-viewer-next')), findsNothing);
    await tester.tap(arrow('previous'));
    await tester.pumpAndSettle();
    expect(find.text('5/6'), findsOneWidget);
    await tester.tap(find.byTooltip('Đóng'));
    await tester.pumpAndSettle();
    expect(find.byType(FeedMediaViewer), findsNothing);
  });

  testWidgets('a video tile shows a play button, not a text button', (
    tester,
  ) async {
    await pumpGrid(tester, [
      FeedMedia.image('assets/images/a.jpg'),
      const FeedMedia.video('/api/v1/media/feed-videos/u_1.mp4'),
    ]);
    expect(find.byTooltip('Phát video'), findsOneWidget);
    expect(find.text('Phát video'), findsNothing);
  });

  testWidgets('video tiles show the server poster when there is one', (
    tester,
  ) async {
    await pumpGrid(tester, [
      const FeedMedia.video(
        '/api/v1/media/feed-videos/u_1.mp4',
        poster: 'assets/images/poster1.jpg',
      ),
      const FeedMedia.video(
        '/api/v1/media/feed-videos/u_2.mp4',
        poster: 'assets/images/poster2.jpg',
      ),
    ]);
    final posters = find.byKey(const ValueKey('feed-video-poster'));
    expect(posters, findsNWidgets(2));
    expect(
      tester
          .widgetList<FeedVideoPlayer>(find.byType(FeedVideoPlayer))
          .map((player) => player.poster),
      ['assets/images/poster1.jpg', 'assets/images/poster2.jpg'],
    );
  });

  testWidgets('a video moves to the large tile and plays in the post', (
    tester,
  ) async {
    await pumpGrid(tester, [
      FeedMedia.image('assets/images/a.jpg'),
      FeedMedia.image('assets/images/b.jpg'),
      const FeedMedia.video('/api/v1/media/feed-videos/u_1.mp4'),
      FeedMedia.image('assets/images/c.jpg'),
    ]);
    final large = find.descendant(
      of: tile(0),
      matching: find.byType(FeedVideoPlayer),
    );
    expect(tester.widget<FeedVideoPlayer>(large).compact, isFalse);
    // Phủ kín ô lớn, không để dải đen trên / dưới
    expect(tester.widget<FeedVideoPlayer>(large).fill, isTrue);
    expect(tester.getSize(large), tester.getSize(tile(0)));
    expect(find.byType(FeedVideoPlayer), findsOneWidget);
    // Ô dưới giữ thứ tự người đăng; trình xem mở đúng ảnh theo thứ tự gốc
    await tester.tap(tile(2));
    await tester.pumpAndSettle();
    expect(find.text('2/4'), findsOneWidget);
  });
}
