import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/feeds/widgets/feed_image_viewer.dart';
import 'package:restore/shared/widgets/app_local_image.dart';

void main() {
  testWidgets('a feed image opens full screen and centered', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const path = 'assets/images/banners/banner-black-friday.jpg';

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('vi')],
        locale: const Locale('vi'),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () =>
                  showFeedImage(context, path, heroTag: 'feed-image-p1'),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Ảnh chiếm cả màn hình (ảnh tự co vừa khung), không phải ô nhỏ ở góc trên
    final image = find.byType(AppLocalImage).last;
    expect(tester.getSize(image), const Size(390, 844));
    expect(tester.getCenter(image), const Offset(195, 422));
  });
}
