import 'package:dio/dio.dart'; // thư viện dio để gửi http request
import 'dart:convert'; // giải mã UTF-8 và json
import 'stream_adapter.dart' //Cấu hình streaming cho nền tảng thông thườn
    if (dart.library.js_interop) 'stream_adapter_web.dart'; //Cấu hình streaming cho web
import '../../../core/network/api_client.dart'; // Cấu hình kết nối API dùng chung
import '../models/assistant_reply.dart'; //Model chứa kết quả AI trả về
import '../services/assistant_stream_parser.dart'; // Đọc từng sự kiện SSE thành AssistantReply

// Cubit và test vẫn import AssistantStreamException từ file này
export '../services/assistant_stream_parser.dart' show AssistantStreamException;

/// Gọi API trợ lý: tạo request HTTP bằng Dio, gửi đi, trả dữ liệu đã giải mã cho Cubit.
class AssistantRepository {
  AssistantRepository({Dio? dio}) : _dio = dio ?? ApiClient().dio {
    configureAssistantStreaming(_dio);
  }
  final Dio _dio;

  /// Gửi câu hỏi [message] trong hội thoại [conversationId].
  /// Có [onEvent] thì dùng stream SSE (nhận trạng thái trong lúc chờ), không có
  /// thì gọi JSON một lần. [cancelToken] để Cubit hủy khi đóng cửa sổ chat.
  Future<AssistantReply> sendMessage(
    // nhận dữ liệu từ cubit, gửi http req len BE, nhận và giải mã dữ liệu trả về, trả về cho cubit
    String conversationId,
    String requestId,
    String message, {
    void Function(Map<String, dynamic>)? onEvent,
    CancelToken? cancelToken,
  }) async {
    if (onEvent != null) {
      final Response<ResponseBody> response;
      try {
        response = await _dio.post<ResponseBody>(
          '/ai/assistant/conversations/$conversationId/messages/stream',
          data: {'requestId': requestId, 'message': message},
          cancelToken: cancelToken,
          options: Options(
            responseType: ResponseType.stream,
            receiveTimeout: const Duration(seconds: 75),
            headers: {'Accept': 'text/event-stream'},
          ),
        );
      } on DioException catch (error) {
        throw await _streamFailure(error) ?? error;
      }
      // Phần đọc SSE nằm trong parser: repository chỉ lo gửi request
      return parseAssistantStream(
        response.data!.stream.cast<List<int>>(),
        onEvent,
      );
    }
    final response = await _dio.post<Map<String, dynamic>>(
      '/ai/assistant/conversations/$conversationId/messages',
      data: {'requestId': requestId, 'message': message},
      options: Options(receiveTimeout: const Duration(seconds: 75)),
    );
    return AssistantReply.fromJson(
      response.data!['data'] as Map<String, dynamic>,
    );
  }

  /// Lỗi trả trước khi stream bắt đầu (VD 503 AI_NOT_CONFIGURED, 429): body JSON
  /// nằm trong luồng byte nên đọc ra để lấy câu báo và mã lỗi
  static Future<AssistantStreamException?> _streamFailure(
    DioException error,
  ) async {
    final data = error.response?.data;
    Object? body = data;
    if (data is ResponseBody) {
      try {
        body = jsonDecode(
          await utf8.decodeStream(data.stream.cast<List<int>>()),
        );
      } catch (_) {
        return null;
      }
    }
    if (body is! Map || body['error'] is! String) return null;
    return AssistantStreamException(
      body['error'] as String,
      code: body['code'] is String ? body['code'] as String : null,
    );
  }

  Future<List<({String id, String title})>> listRecent({String? after}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/ai/assistant/conversations',
      queryParameters: {'after': ?after},
    );
    return [
      for (final row in r.data!['data'] as List)
        (id: row['id'] as String, title: row['title'] as String),
    ];
  }

  Future<List<AssistantTurn>> history(String id) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/ai/assistant/conversations/$id',
    );
    final turns = <AssistantTurn>[];
    for (final row in r.data!['data'] as List) {
      turns.add(
        AssistantTurn(
          id: row['requestId'] as String,
          input: row['input'] as String,
          reply: AssistantReply.fromJson(
            row['response'] as Map<String, dynamic>,
          ),
        ),
      );
    }
    return turns;
  }

  Future<void> remove(String conversationId) async {
    try {
      await _dio.delete<void>('/ai/assistant/conversations/$conversationId');
    } on DioException catch (error) {
      if (error.response?.statusCode != 404) rethrow;
    }
  }
}
