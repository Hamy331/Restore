import 'package:dio/dio.dart';
import 'package:restore/core/network/api_client.dart';

import '../models/support_ticket.dart';

/// Lỗi API hỗ trợ kèm câu server trả về (nếu có)
class SupportException implements Exception {
  const SupportException([this.message]);
  final String? message;

  static SupportException from(Object error) => SupportException(
    error is DioException && error.response?.data is Map
        ? (error.response!.data as Map)['error']?.toString()
        : null,
  );
}

/// Yêu cầu hỗ trợ và tìm tài liệu hướng dẫn (`/content/...`)
class SupportRepository {
  SupportRepository({Dio? dio}) : _dio = dio ?? ApiClient().dio;

  final Dio _dio;

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } catch (error) {
      throw SupportException.from(error);
    }
  }

  /// Yêu cầu của tôi, cập nhật gần nhất trước
  Future<List<SupportTicket>> tickets() => _guard(() async {
    final response = await _dio.get<Map<String, dynamic>>('/content/tickets');
    return [
      for (final item in response.data!['data'] as List? ?? const [])
        if (item is Map)
          SupportTicket.fromJson(Map<String, dynamic>.from(item)),
    ];
  });

  /// Tìm trong trang đầu; yêu cầu vừa được trả lời luôn ở đầu danh sách
  Future<SupportTicket?> ticket(String id) async {
    for (final item in await tickets()) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<String> create(String subject, String content) => _guard(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/content/tickets',
      data: {'subject': subject, 'content': content},
    );
    final data = response.data?['data'];
    return data is Map ? '${data['id']}' : '';
  });

  Future<void> reply(String id, String content) => _guard(
    () => _dio.post<void>(
      '/content/tickets/${Uri.encodeComponent(id)}/reply',
      data: {'content': content},
    ),
  );

  Future<List<HelpArticle>> search(String query) => _guard(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/content/knowledge/search',
      queryParameters: {'q': query},
    );
    final data = response.data?['data'];
    final documents = data is Map ? data['documents'] : null;
    return [
      for (final item in documents as List? ?? const [])
        if (item is Map) HelpArticle.fromJson(Map<String, dynamic>.from(item)),
    ];
  });
}
