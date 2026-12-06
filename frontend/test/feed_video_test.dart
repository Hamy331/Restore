import 'dart:typed_data';
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:restore/modules/listings/widgets/listing_video_player.dart';
import 'package:restore/data/models/listing_model.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/modules/listings/bloc/create_listing/create_listing_bloc.dart';
import 'package:restore/modules/listings/models/listing_draft.dart';
import 'package:restore/modules/listings/repositories/category_repository.dart';
import 'package:restore/modules/listings/repositories/listings_repository.dart';
import 'package:restore/modules/listings/repositories/posting_quota_repository.dart';
import 'package:restore/modules/listings/services/listing_video_service.dart';
import 'package:restore/modules/listings/views/item_details/widgets/listing_video_section.dart';
import 'package:restore/modules/professional/views/professional/professional_view.dart';

const _url =
    '/api/v1/media/listing-videos/seller_12345678-1234-1234-1234-123456789012.mp4';

class _LargeFile extends XFile {
  _LargeFile() : super('large.mp4');
  @override
  Future<int> length() async => ListingVideoService.maxBytes + 1;
  @override
  Future<Uint8List> readAsBytes() =>
      throw StateError('must not read oversized file');
}

class _PersonalVideo extends ListingVideoService {
  @override
  Future<bool> canAttach() async => false;
  @override
  Future<XFile?> pick() => throw StateError('must not open gallery');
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
                  child: ListingVideoPlayer(
                    url: _url,
                    controllerBuilder: (_) => controller,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('listing-video-play')));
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
      final service = ListingVideoService(
        dio: dio,
        duration: (_) async {
          durationReads++;
          return const Duration(seconds: 61);
        },
      );
      await expectLater(
        service.upload(_LargeFile()),
        throwsA(
          isA<ListingVideoException>().having(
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
          isA<ListingVideoException>().having(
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
      final service = ListingVideoService(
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
  test('video survives draft, pending revision and explicit removal', () {
    final model = ListingModel.fromJson({
      'id': 'a',
      'title': 'Tủ gỗ',
      'videoUrl': _url,
      'pendingEdit': {'status': 'PENDING', 'videoUrl': null},
    }, apiBaseUrl: 'https://example.test/api/v1');
    expect(model.videoUrl, 'https://example.test$_url');
    expect(model.pendingEdit!.content.videoUrl, isNull);
    final draft = ListingDraft.fromListing(model);
    expect(draft.videoUrl, model.videoUrl);
    expect(
      draft
          .copyWith(videoUrl: () => null)
          .toPayload(category: null)['videoUrl'],
      isNull,
    );
    expect(draft.sameContentAs(draft.copyWith(videoUrl: () => null)), isFalse);
  });
  testWidgets('Personal is directed to Professional before picking a video', (
    tester,
  ) async {
    final bloc = CreateListingBloc(
      listingsRepository: MockListingsRepository(),
      categoryRepository: MockCategoryRepository(),
      postingQuotaRepository: MockPostingQuotaRepository(),
    );
    addTearDown(bloc.close);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: ListingVideoSection(
              videoUrl: null,
              service: _PersonalVideo(),
            ),
          ),
        ),
        GoRoute(
          path: ProfessionalView.path,
          builder: (_, _) =>
              const Scaffold(body: Text('professional-video-destination')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('listing-video-add')));
    await tester.pumpAndSettle();
    expect(find.text('professional-video-destination'), findsOneWidget);
    expect(bloc.state.draft.videoUrl, isNull);
  });
}
