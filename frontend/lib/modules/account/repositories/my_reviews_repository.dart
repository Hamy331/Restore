import 'package:restore/core/network/api_client.dart';

import '../models/my_review_item.dart';

/// Bộ lọc trang Đánh giá của tôi: chờ đánh giá, đã gửi, mọi giao dịch
/// (trang Lịch sử giao dịch). Tên trùng giá trị `status` của API.
enum MyReviewStatus { pending, submitted, all }

/// Giao dịch để đánh giá và đánh giá mình đã gửi (`GET /users/me/reviews`)
abstract class MyReviewsRepository {
  Future<({List<MyReviewItem> items, bool hasMore})> fetch(
    MyReviewStatus status,
    int page,
  );
}

class ApiMyReviewsRepository implements MyReviewsRepository {
  ApiMyReviewsRepository({ApiClient? apiClient})
    : _client = apiClient ?? ApiClient();
  final ApiClient _client;

  @override
  Future<({List<MyReviewItem> items, bool hasMore})> fetch(
    MyReviewStatus status,
    int page,
  ) async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/users/me/reviews',
      queryParameters: {'status': status.name, 'page': page},
    );
    final data = response.data!['data'] as Map<String, dynamic>;
    return (
      items: (data['items'] as List)
          .cast<Map<String, dynamic>>()
          .map(MyReviewItem.fromJson)
          .toList(),
      hasMore: data['hasMore'] == true,
    );
  }
}
