import 'package:restore/core/network/api_client.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/models/listing_filter.dart';
import 'package:restore/shared/models/paged_result.dart';

import '../models/search_history_entry.dart';
import '../models/search_user_item.dart';

/// Nguồn dữ liệu cho trang tìm kiếm và trang kết quả
abstract class SearchRepository {
  /// Số tin tối đa mỗi lượt tải
  static const int pageSize = 10;

  /// Số từ khoá gợi ý tối đa khi đang gõ
  static const int suggestionLimit = 8;

  /// Từ khoá gợi ý tìm nhanh khi chưa gõ gì
  Future<List<String>> getTrending();

  /// Từ khoá gợi ý theo nội dung đang gõ
  Future<List<String>> getSuggestions(String query);

  /// Lịch sử tìm kiếm, mới nhất trước
  Future<List<SearchHistoryEntry>> getHistory();
  Future<void> deleteHistory(String id);
  Future<void> clearHistory();

  /// Tin khớp [query] theo [filter], [page] bắt đầu từ 1.
  /// Server tự lưu [query] vào lịch sử khi tải trang đầu.
  Future<PagedResult<ListingCardItem>> search(
    String query,
    ListingFilter filter, {
    int page = 1,
  });

  Future<void> setFavorite(String listingId, bool favorite);

  /// Số người dùng mỗi lượt tải ở trang kết quả
  static const int accountPageSize = 20;

  /// Số người dùng gợi ý khi đang gõ
  static const int accountSuggestionLimit = 2;

  /// Người dùng có tên hiển thị hoặc username khớp [query]
  Future<PagedResult<SearchUserItem>> searchUsers(
    String query, {
    int page = 1,
    int limit = accountPageSize,
  });

  /// Theo dõi / bỏ theo dõi ngay trên dòng kết quả
  Future<void> setUserFollowing(String userId, bool following);
}

/// Gọi backend:
/// - `GET /search/trending` → `{ data: [string] }`
/// - `GET /search/suggestions?q=&limit=` → `{ data: [string] }`
/// - `GET /search/history` → `{ data: [{ id, keyword, searchedAt }] }`
/// - `DELETE /search/history/:id`, `DELETE /search/history`
/// - `GET /listings/search?q=&deal=&sort=&categoryId=&minPrice=&maxPrice=
///   &condition=&page=&limit=`
///   → `{ data: [Listing + areaLabel, distanceKm, isFavorite], meta: { hasMore } }`
/// - `GET /search/users?q=&page=&limit=` → `{ data: [SearchUserItem], meta }`
/// - `POST|DELETE /users/:id/follow`
class ApiSearchRepository implements SearchRepository {
  ApiSearchRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  @override
  Future<List<String>> getTrending() async =>
      _strings(await _get('/search/trending'));

  @override
  Future<List<String>> getSuggestions(String query) async => _strings(
    await _get(
      '/search/suggestions',
      query: {'q': query, 'limit': SearchRepository.suggestionLimit},
    ),
  );

  @override
  Future<List<SearchHistoryEntry>> getHistory() async {
    final data = (await _get('/search/history'))['data'];
    if (data is! List) throw const FormatException('Missing response data');
    return [
      for (final item in data)
        SearchHistoryEntry.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  @override
  Future<void> deleteHistory(String id) =>
      _apiClient.dio.delete<void>('/search/history/$id');

  @override
  Future<void> clearHistory() => _apiClient.dio.delete<void>('/search/history');

  @override
  Future<PagedResult<ListingCardItem>> search(
    String query,
    ListingFilter filter, {
    int page = 1,
  }) async {
    final json = await _get(
      '/listings/search',
      query: {
        'q': query,
        ...filter.toQuery(),
        'page': page,
        'limit': SearchRepository.pageSize,
      },
    );
    return PagedResult.fromJson(
      json,
      ListingCardItem.fromJson,
      page: page,
      pageSize: SearchRepository.pageSize,
    );
  }

  @override
  Future<void> setFavorite(String listingId, bool favorite) async {
    final path = '/listings/$listingId/favorite';
    favorite
        ? await _apiClient.dio.post<void>(path)
        : await _apiClient.dio.delete<void>(path);
  }

  @override
  Future<PagedResult<SearchUserItem>> searchUsers(
    String query, {
    int page = 1,
    int limit = SearchRepository.accountPageSize,
  }) async => PagedResult.fromJson(
    await _get(
      '/search/users',
      query: {'q': query, 'page': page, 'limit': limit},
    ),
    SearchUserItem.fromJson,
    page: page,
    pageSize: limit,
  );

  @override
  Future<void> setUserFollowing(String userId, bool following) =>
      _setFollowing('/users/$userId/follow', following);

  Future<void> _setFollowing(String path, bool following) async {
    following
        ? await _apiClient.dio.post<void>(path)
        : await _apiClient.dio.delete<void>(path);
  }

  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      path,
      queryParameters: query,
    );
    return response.data ?? const {};
  }

  List<String> _strings(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! List) throw const FormatException('Missing response data');
    return [for (final item in data) '$item'];
  }
}
