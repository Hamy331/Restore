import 'dart:typed_data';
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/feeds/models/feed_models.dart';
import 'package:restore/features/feeds/services/feed_video_service.dart';
import 'package:restore/features/feeds/widgets/feed_video_player.dart';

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

/// CDN không được gọi tới
Dio _noCdn() => Dio()
  ..interceptors.add(
    InterceptorsWrapper(
      onRequest: (request, _) => fail('không được gửi lên CDN'),
    ),
  );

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

Future<void> _pumpPlayer(WidgetTester tester, Widget player) =>
    tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Center(child: player)),
      ),
    );

void main() {
  testWidgets('with a server poster the video loads only when played', (
    tester,
  ) async {
    final controller = _DelayedVideo();
    var built = 0;
    await _pumpPlayer(
      tester,
      FeedVideoPlayer(
        url: _url,
        poster: 'assets/images/poster.jpg',
        controllerBuilder: (_) {
          built++;
          return controller;
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(built, 0, reason: 'chưa bấm phát thì không tải video');
    expect(find.byKey(const ValueKey('feed-video-poster')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('feed-video-play')));
    await tester.pump();
    expect(built, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    controller.ready.complete();
    await tester.pump();
    await tester.pump();
    expect(controller.playCalls, 1);
    expect(find.byKey(const ValueKey('feed-video-poster')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('without a poster the video is preloaded for its first frame', (
    tester,
  ) async {
    var built = 0;
    await _pumpPlayer(
      tester,
      FeedVideoPlayer(
        url: _url,
        controllerBuilder: (_) {
          built++;
          return _DelayedVideo();
        },
      ),
    );
    await tester.pump();
    expect(built, 1);
    expect(find.byKey(const ValueKey('feed-video-poster')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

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
    'without CDN upload the 60-second file goes through the server once',
    () async {
      final dio = Dio();
      final paths = <String>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            paths.add(request.path);
            if (request.path == '/media/videos/direct') {
              expect(request.data, {'extension': 'mp4'});
              handler.reject(
                DioException(
                  requestOptions: request,
                  response: Response(
                    requestOptions: request,
                    statusCode: 409,
                    data: {'code': 'DIRECT_UPLOAD_UNAVAILABLE'},
                  ),
                ),
              );
              return;
            }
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
        cdnDio: _noCdn(),
        duration: (_) async => const Duration(seconds: 60),
      );
      expect(
        await service.upload(
          XFile.fromData(Uint8List.fromList([1, 2, 3]), name: 'a.mp4'),
        ),
        _url,
      );
      expect(paths, ['/media/videos/direct', '/media/videos']);
    },
  );
  test(
    'with CDN upload the file goes straight to the CDN, then the server checks it',
    () async {
      const confirmedUrl =
          '/api/v1/media/feed-videos/seller_12345678-1234-1234-1234-123456789012.mov';
      final dio = Dio();
      final calls = <String>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            calls.add('${request.path} ${request.data}');
            handler.resolve(
              Response(
                requestOptions: request,
                statusCode: 201,
                data: {
                  'data': request.path == '/media/videos/direct'
                      ? {
                          'videoUrl': _url,
                          'uploadUrl': 'https://cdn.example/video/upload',
                          'fields': {'public_id': 'p', 'signature': 's'},
                        }
                      : {'videoUrl': confirmedUrl},
                },
              ),
            );
          },
        ),
      );
      final cdn = Dio();
      RequestOptions? sent;
      cdn.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            sent = request;
            handler.resolve(Response(requestOptions: request, statusCode: 200));
          },
        ),
      );
      final service = FeedVideoService(
        dio: dio,
        cdnDio: cdn,
        duration: (_) async => const Duration(seconds: 12),
      );
      expect(
        await service.upload(
          XFile.fromData(
            Uint8List.fromList([1, 2, 3]),
            name: 'IMG_0001.MOV',
            mimeType: 'video/quicktime',
          ),
        ),
        confirmedUrl,
        reason: 'dùng link máy chủ đã kiểm tra',
      );
      expect(calls, [
        '/media/videos/direct {extension: mov}',
        '/media/videos/direct/confirm {videoUrl: $_url}',
      ]);
      expect(sent!.uri.toString(), 'https://cdn.example/video/upload');
      expect(sent!.headers['Authorization'], isNull);
      final form = sent!.data as FormData;
      expect(
        {for (final field in form.fields) field.key: field.value},
        {'public_id': 'p', 'signature': 's'},
      );
      expect(form.files.single.key, 'file');
      expect(form.files.single.value.length, 3);
    },
  );
  test('a file the CDN refuses as too large shows the size message', () async {
    final dio = Dio();
    var confirmed = false;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          confirmed |= request.path.endsWith('/confirm');
          handler.resolve(
            Response(
              requestOptions: request,
              statusCode: 201,
              data: {
                'data': {
                  'videoUrl': _url,
                  'uploadUrl': 'https://cdn.example/video/upload',
                  'fields': <String, String>{},
                },
              },
            ),
          );
        },
      ),
    );
    final cdn = Dio();
    cdn.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) => handler.reject(
          DioException(
            requestOptions: request,
            response: Response(
              requestOptions: request,
              statusCode: 400,
              data: {
                'error': {'message': 'File size too large. Got 120000000.'},
              },
            ),
          ),
        ),
      ),
    );
    final service = FeedVideoService(
      dio: dio,
      cdnDio: cdn,
      duration: (_) async => const Duration(seconds: 12),
    );
    await expectLater(
      service.upload(
        XFile.fromData(Uint8List.fromList([1, 2, 3]), name: 'a.mp4'),
      ),
      throwsA(
        isA<FeedVideoException>().having(
          (e) => e.code,
          'code',
          'VIDEO_TOO_LARGE',
        ),
      ),
    );
    expect(confirmed, isFalse);
  });
  test('a Feed post reads its media list, or the old single video', () {
    const image =
        '/api/v1/media/feeds/u1_12345678-1234-1234-1234-123456789012.jpg';
    final post = FeedPost.fromJson({
      'id': 'p1',
      'author': {'id': 'u1', 'fullName': 'A'},
      'text': '',
      'createdAt': '2026-12-07T00:00:00Z',
      'media': [
        {'type': 'VIDEO', 'url': _url, 'posterUrl': '$_url/poster'},
        {'type': 'IMAGE', 'url': image},
        {'type': 'AUDIO', 'url': 'x'},
      ],
    });
    expect(post.media.map((m) => m.type), [
      FeedMediaType.video,
      FeedMediaType.image,
    ]);
    expect(post.media.first.url, _url);
    expect(post.media.first.poster, endsWith('$_url/poster'));
    // Ảnh bìa chỉ để hiện, không gửi lại khi đăng / sửa bài
    expect(post.media.first.toJson(), {'type': 'VIDEO', 'url': _url});
    expect(post.image, endsWith(image));
    expect(post.copyWith(likes: 3).media, post.media);

    final old = FeedPost.fromJson({
      'id': 'p2',
      'author': {'id': 'u1', 'fullName': 'A'},
      'text': '',
      'createdAt': '2026-12-07T00:00:00Z',
      'videoUrl': _url,
    });
    expect(old.media, [const FeedMedia.video(_url)]);
    expect(old.media.single.poster, isNull);
    expect(old.image, isNull);
  });
}
