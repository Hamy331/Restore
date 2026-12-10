import 'package:dio/dio.dart';
import 'package:restore/core/config/app_environment.dart';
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
  factory SupportRepository() => AppEnvironment.useMockData
      ? MockSupportRepository()
      : ApiSupportRepository();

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

/// Dữ liệu giả khi bật USE_MOCK_DATA: một yêu cầu đang xử lý, một đã giải quyết
class MockSupportRepository implements SupportRepository {
  MockSupportRepository() {
    final now = DateTime.now();
    _items = [
      SupportTicket(
        id: 'mock-1',
        subject: 'Đã thanh toán VNPAY nhưng chưa nhận xu',
        resolved: false,
        updatedAt: now.subtract(const Duration(hours: 1)),
        messages: [
          SupportMessage(
            id: 'm1',
            isAdmin: false,
            content:
                'Mình nạp 100 xu lúc 9:40 sáng nay qua VNPAY, ngân hàng đã '
                'trừ tiền nhưng ví vẫn chưa cộng.',
            createdAt: now.subtract(const Duration(hours: 2)),
          ),
          SupportMessage(
            id: 'm2',
            isAdmin: true,
            content:
                'Chào bạn, RoundStore đã nhận yêu cầu. Bạn gửi giúp mã đơn nạp '
                'và mã giao dịch VNPAY để đội hỗ trợ đối chiếu nhé.',
            createdAt: now.subtract(const Duration(hours: 1)),
          ),
        ],
      ),
      SupportTicket(
        id: 'mock-2',
        subject: 'Không sửa được ảnh bìa',
        resolved: true,
        updatedAt: now.subtract(const Duration(days: 7)),
        messages: [
          SupportMessage(
            id: 'm3',
            isAdmin: false,
            content: 'Mình bấm đổi ảnh bìa nhưng không lưu được.',
            createdAt: now.subtract(const Duration(days: 8)),
          ),
          SupportMessage(
            id: 'm4',
            isAdmin: true,
            content: 'Ảnh bìa chỉ dành cho tài khoản chuyên nghiệp còn hạn.',
            createdAt: now.subtract(const Duration(days: 7)),
          ),
        ],
      ),
    ];
  }

  late List<SupportTicket> _items;
  var _next = 3;

  @override
  Future<List<SupportTicket>> tickets() async => List.of(_items);

  @override
  Future<SupportTicket?> ticket(String id) async {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<String> create(
    String subject,
    String content, {
    List<String> images = const [],
  }) async {
    final now = DateTime.now();
    final id = 'mock-${_next++}';
    _items = [
      SupportTicket(
        id: id,
        subject: subject,
        resolved: false,
        updatedAt: now,
        messages: [
          SupportMessage(
            id: '$id-1',
            isAdmin: false,
            content: content,
            createdAt: now,
            images: images,
          ),
        ],
      ),
      ..._items,
    ];
    return id;
  }

  @override
  Future<void> reply(String id, String content) async {
    final now = DateTime.now();
    _items = [
      for (final item in _items)
        item.id == id && !item.resolved
            ? SupportTicket(
                id: item.id,
                subject: item.subject,
                resolved: false,
                updatedAt: now,
                messages: [
                  ...item.messages,
                  SupportMessage(
                    id: '$id-${item.messages.length + 1}',
                    isAdmin: false,
                    content: content,
                    createdAt: now,
                  ),
                ],
              )
            : item,
    ];
  }

  @override
  Future<List<HelpArticle>> search(String query) async => const [
    HelpArticle(
      title: 'Nạp xu qua VNPAY',
      content:
          'Mở Ví xu, chọn gói nạp rồi thanh toán trên trang VNPAY bằng thẻ '
          'ATM, thẻ quốc tế hoặc VNPAY-QR. Xu được cộng ngay khi VNPAY xác nhận.',
    ),
  ];
}
