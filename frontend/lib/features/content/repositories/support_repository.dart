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
abstract class SupportRepository {
  factory SupportRepository() => ApiSupportRepository();

  /// Yêu cầu của tôi, cập nhật gần nhất trước
  Future<List<SupportTicket>> tickets();

  /// Một yêu cầu của tôi; null nếu không có
  Future<SupportTicket?> ticket(String id);

  /// Gửi yêu cầu mới kèm tối đa 5 ảnh đã tải lên (purpose support), trả về id
  Future<String> create(
    String subject,
    String content, {
    List<String> images = const [],
  });

  Future<void> reply(String id, String content);

  Future<List<HelpArticle>> search(String query);
}

class ApiSupportRepository implements SupportRepository {
  ApiSupportRepository({Dio? dio}) : _dio = dio ?? ApiClient().dio;

  final Dio _dio;

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } catch (error) {
      throw SupportException.from(error);
    }
  }

  @override
  Future<List<SupportTicket>> tickets() => _guard(() async {
    final response = await _dio.get<Map<String, dynamic>>('/content/tickets');
    return [
      for (final item in response.data!['data'] as List? ?? const [])
        if (item is Map)
          SupportTicket.fromJson(Map<String, dynamic>.from(item)),
    ];
  });

  /// Backend chưa có API lấy một yêu cầu: tìm trong trang đầu (20 yêu cầu
  /// cập nhật gần nhất), yêu cầu vừa được trả lời luôn nằm ở đầu
  @override
  Future<SupportTicket?> ticket(String id) async {
    for (final item in await tickets()) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<String> create(
    String subject,
    String content, {
    List<String> images = const [],
  }) => _guard(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/content/tickets',
      data: {
        'subject': subject,
        'content': content,
        if (images.isNotEmpty) 'images': images,
      },
    );
    final data = response.data?['data'];
    return data is Map ? '${data['id']}' : '';
  });

  @override
  Future<void> reply(String id, String content) => _guard(
    () => _dio.post<void>(
      '/content/tickets/${Uri.encodeComponent(id)}/reply',
      data: {'content': content},
    ),
  );

  @override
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
