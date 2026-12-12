import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/features/ai/bloc/ai_assistant_cubit.dart';
import 'package:restore/features/ai/repositories/assistant_repository.dart';
import 'package:restore/features/ai/services/ai_features.dart';

/// Adapter Dio giả: trả [status] với body JSON [body] cho mọi request
class _Adapter implements HttpClientAdapter {
  _Adapter(this.status, this.body);

  final int status;
  final Object body;
  final paths = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    paths.add(options.path);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _dio(_Adapter adapter) =>
    Dio(BaseOptions(baseUrl: 'http://localhost'))..httpClientAdapter = adapter;

const _disabled = {
  'success': false,
  'code': 'AI_DISABLED',
  'error': 'Trợ lý AI đang tạm tắt.',
};

void main() {
  setUp(() => AiFeatures.flags.value = const AiFeatureFlags());
  tearDown(() async {
    // markDisabled tải lại công tắc mà không chờ: đợi nó xong để không ghi đè
    // công tắc của test sau
    await pumpEventQueue();
    AiFeatures.testDio = null;
    AiFeatures.flags.value = const AiFeatureFlags();
  });

  test('refresh reads the admin switches from /ai/features', () async {
    final adapter = _Adapter(200, {
      'success': true,
      'data': {'compose': false, 'assistant': true},
    });
    AiFeatures.testDio = _dio(adapter);
    await AiFeatures.refresh();
    expect(adapter.paths, ['/ai/features']);
    expect(
      AiFeatures.flags.value,
      const AiFeatureFlags(compose: false, assistant: true),
    );
  });

  test('refresh keeps the current switches when the request fails', () async {
    AiFeatures.flags.value = const AiFeatureFlags(compose: false);
    AiFeatures.testDio = _dio(_Adapter(500, {'error': 'x'}));
    await AiFeatures.refresh();
    expect(AiFeatures.flags.value, const AiFeatureFlags(compose: false));
  });

  test(
    'a disabled assistant mid-chat shows the server message and hides the assistant',
    () async {
      final adapter = _Adapter(503, _disabled);
      // /ai/features vẫn báo tắt sau khi tải lại
      AiFeatures.testDio = _dio(
        _Adapter(200, {
          'data': {'compose': true, 'assistant': false},
        }),
      );
      final cubit = AiAssistantCubit(
        repository: AssistantRepository(dio: _dio(adapter)),
      );
      addTearDown(cubit.close);

      await cubit.submitted('tìm iPhone cũ');

      expect(adapter.paths.single, endsWith('/messages/stream'));
      expect(cubit.state.error, 'Trợ lý AI đang tạm tắt.');
      expect(AiFeatures.flags.value.assistant, isFalse);
      expect(AiFeatures.flags.value.compose, isTrue);
    },
  );

  test(
    'other stream errors keep the server message without touching the switches',
    () async {
      final cubit = AiAssistantCubit(
        repository: AssistantRepository(
          dio: _dio(
            _Adapter(429, {
              'code': 'AI_RATE_LIMIT',
              'error': 'Bạn hỏi nhanh quá.',
            }),
          ),
        ),
      );
      addTearDown(cubit.close);
      await cubit.submitted('xin chào');
      expect(cubit.state.error, 'Bạn hỏi nhanh quá.');
      expect(AiFeatures.flags.value.assistant, isTrue);
    },
  );
}
