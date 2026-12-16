import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:restore/features/ai/services/assistant_stream_parser.dart';

/// Luồng byte giả: mỗi sự kiện thành một dòng `data: <json>` như máy chủ gửi
Stream<List<int>> _sse(List<Map<String, Object?>> events) =>
    Stream.fromIterable([
      for (final event in events) utf8.encode('data: ${jsonEncode(event)}\n\n'),
    ]);

void main() {
  test('progress events go to onEvent, done returns the reply', () async {
    final seen = <Object?>[];
    final reply = await parseAssistantStream(
      Stream.fromIterable([
        utf8.encode(': comment\n\n'),
        ...await _sse([
          {'type': 'status', 'stage': 'searching_listings'},
          {'type': 'status', 'stage': 'reading_listings'},
          {
            'type': 'done',
            'reply': {'text': 'Xong', 'listings': [], 'sources': []},
          },
        ]).toList(),
      ]),
      (event) => seen.add(event['type']),
    );
    expect(seen, ['status', 'status']);
    expect(reply.text, 'Xong');
  });

  test('an error event throws the server message', () async {
    await expectLater(
      parseAssistantStream(
        _sse([
          {
            'type': 'error',
            'code': 'AI_UNAVAILABLE',
            'message': 'Thử lại nhé.',
          },
        ]),
        (_) {},
      ),
      throwsA(
        isA<AssistantStreamException>().having(
          (e) => e.message,
          'message',
          'Thử lại nhé.',
        ),
      ),
    );
  });

  test('a stream that ends without done is reported as interrupted', () async {
    await expectLater(
      parseAssistantStream(
        _sse([
          {'type': 'status', 'stage': 'thinking'},
        ]),
        (_) {},
      ),
      throwsA(isA<AssistantStreamException>()),
    );
  });
}
