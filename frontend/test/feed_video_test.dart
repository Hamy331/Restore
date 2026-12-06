import 'dart:typed_data';
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/modules/feeds/models/feed_models.dart';
import 'package:restore/modules/feeds/services/feed_video_service.dart';
import 'package:restore/modules/feeds/widgets/feed_video_player.dart';

const _url =
    '/api/v1/media/feed-videos/seller_12345678-1234-1234-1234-123456789012.mp4';

class _LargeFile extends XFile {
  _LargeFile() : super('large.mp4');
  @override
  Future<int> length() async => FeedVideoService.maxBytes + 1;
  @override
  Future<Uint8List> readAsBytes() =>
      throw StateError('must not read oversized file');
}

class _DelayedVideo extends VideoPlayerController {
  _DelayedVideo()
    : super.networkUrl(Uri.parse('https://example.test/video.mp4'));
  final ready = Completer<void>();
  int playCalls = 0;
  @override
  Future<void> initialize() async {
    await ready.future;
    value = const VideoPlayerValue(
      duration: Duration(seconds: 10),
      size: Size(640, 360),
      isInitialized: true,
    );
  }

  @override
  Future<void> play() async {
    playCalls++;
    value = value.copyWith(isPlaying: true);
  }

  @override
  Future<void> pause() async {
    value = value.copyWith(isPlaying: false);
  }
}

void main() {
  for (final background in [true, false]) {
    testWidgets(
      'finishing video initialization does not autoplay after ${background ? 'backgrounding' : 'hiding the route'}',
      (tester) async {
        final controller = _DelayedVideo();
        final visible = ValueNotifier(true);
        addTearDown(visible.dispose);
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ValueListenableBuilder<bool>(
                valueListenable: visible,
                builder: (_, enabled, _) => TickerMode(
                  enabled: enabled,
                  child: FeedVideoPlayer(
                    url: _url,
                    controllerBuilder: (_) => controller,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('feed-video-play')));
        await tester.pump();
        if (background) {
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.inactive,
          );
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.hidden,
          );
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.paused,
          );
        } else {
          visible.value = false;
          await tester.pump();
        }
        controller.ready.complete();
        await tester.pump();
        await tester.pump();
        expect(controller.playCalls, 0);
        if (background) {
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.hidden,
          );
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.inactive,
          );
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          );
        } else {
          visible.value = true;
        }
        await tester.pumpAndSettle();
        expect(controller.playCalls, 0);
        await tester.tap(find.byTooltip('Phát video'));
        await tester.pump();
        expect(controller.playCalls, 1);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
  test(
    'video upload rejects size and duration before sending file bytes',
    () async {
      final dio = Dio();
      var requests = 0;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            requests++;
            handler.reject(DioException(requestOptions: request));
          },
        ),
      );
      var durationReads = 0;
      final service = FeedVideoService(
        dio: dio,
        duration: (_) async {
          durationReads++;
          return const Duration(seconds: 61);
        },
      );
      await expectLater(
        service.upload(_LargeFile()),
        throwsA(
          isA<FeedVideoException>().having(
            (e) => e.code,
            'code',
            'VIDEO_TOO_LARGE',
          ),
        ),
      );
      expect(durationReads, 0);
      await expectLater(
        service.upload(
          XFile.fromData(Uint8List.fromList([1, 2, 3]), name: 'a.mp4'),
        ),
        throwsA(
          isA<FeedVideoException>().having(
            (e) => e.code,
            'code',
            'VIDEO_TOO_LONG',
          ),
        ),
      );
      expect(requests, 0);
    },
  );
  test(
    '60-second file is uploaded once and returns verified server URL',
    () async {
      final dio = Dio();
      var requests = 0;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            requests++;
            expect(request.path, '/media/videos');
            expect(request.contentType, 'application/octet-stream');
            handler.resolve(
              Response(
                requestOptions: request,
                statusCode: 201,
                data: {
                  'data': {'videoUrl': _url},
                },
              ),
            );
          },
        ),
      );
      final service = FeedVideoService(
        dio: dio,
        duration: (_) async => const Duration(seconds: 60),
      );
      expect(
        await service.upload(
          XFile.fromData(Uint8List.fromList([1, 2, 3]), name: 'a.mp4'),
        ),
        _url,
      );
      expect(requests, 1);
    },
  );
  test('a Feed post reads its video path and keeps it on copy', () {
    final post = FeedPost.fromJson({
      'id': 'p1',
      'author': {'id': 'u1', 'fullName': 'A'},
      'text': '',
      'createdAt': '2026-12-07T00:00:00Z',
      'videoUrl': _url,
    });
    expect(post.video, _url);
    expect(post.image, isNull);
    expect(post.copyWith(likes: 3).video, _url);
  });
}
