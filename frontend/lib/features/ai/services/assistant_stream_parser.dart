import 'dart:convert';

import '../models/assistant_reply.dart';

/// Lỗi khi hỏi trợ lý qua stream: câu báo cho người dùng và mã lỗi máy chủ
/// nếu có (VD `AI_NOT_CONFIGURED`, `AI_RATE_LIMIT`).
class AssistantStreamException implements Exception {
  const AssistantStreamException(this.message, {this.code});
  final String message;

  /// Mã lỗi máy chủ nếu có (VD AI_NOT_CONFIGURED)
  final String? code;
}

/// Đọc câu trả lời SSE (Server-Sent Events) của trợ lý từ luồng byte [bytes].
///
/// Máy chủ gửi từng dòng `data: <json>`, mỗi JSON có `type`:
/// - `status`, `delta`, `reset`: tiến trình, chuyển cho [onEvent] để Cubit cập
///   nhật màn hình (VD "Đang tìm tin...")
/// - `done`: câu trả lời cuối đã kiểm tra và lưu, trả về [AssistantReply]
/// - `error`: lỗi giữa chừng, ném [AssistantStreamException]
///
/// Luồng kết thúc mà chưa có `done` (mất mạng, máy chủ cắt) thì cũng ném
/// [AssistantStreamException] để app cho thử lại.
Future<AssistantReply> parseAssistantStream(
  Stream<List<int>> bytes,
  void Function(Map<String, dynamic>) onEvent,
) async {
  // utf8.decoder ghép đúng chữ có dấu dù byte bị chia nhỏ;
  // LineSplitter tách thành từng dòng
  final lines = bytes.transform(utf8.decoder).transform(const LineSplitter());
  await for (final line in lines) {
    // Dòng trống (ngăn cách sự kiện) và dòng chú thích bỏ qua
    if (!line.startsWith('data:')) continue;
    final event = jsonDecode(line.substring(5)) as Map<String, dynamic>;
    switch (event['type']) {
      case 'done':
        return AssistantReply.fromJson(event['reply'] as Map<String, dynamic>);
      case 'error':
        throw AssistantStreamException(
          event['message'] as String? ?? 'AI chưa thể trả lời.',
        );
      default:
        onEvent(event);
    }
  }
  throw const AssistantStreamException(
    'Câu trả lời bị ngắt. Bạn có thể thử lại.',
  );
}
