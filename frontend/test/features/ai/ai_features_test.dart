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

void main() {
  setUp(() => AiFeatures.flags.value = const AiFeatureFlags());
  tearDown(() {
    AiFeatures.testDio = null;
    AiFeatures.flags.value = const AiFeatureFlags();
  });

  test('refresh reads the server AI state from /ai/features', () async {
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

  test('refresh keeps the current state when the request fails', () async {
    AiFeatures.flags.value = const AiFeatureFlags(compose: false);
    AiFeatures.testDio = _dio(_Adapter(500, {'error': 'x'}));
    await AiFeatures.refresh();
    expect(AiFeatures.flags.value, const AiFeatureFlags(compose: false));
  });

  test(
    'stream errors show the server message without touching the AI state',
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
      await cubit.sendMessage('xin chào');
      expect(cubit.state.error, 'Bạn hỏi nhanh quá.');
      expect(AiFeatures.flags.value.assistant, isTrue);
    },
  );
}
