import 'package:restore/core/network/api_client.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/models/paged_result.dart';

/// Nguồn dữ liệu trang Tin đã lưu
abstract class SavedListingsRepository {
  static const int pageSize = 20;

  factory SavedListingsRepository() => ApiSavedListingsRepository();

  /// Nguồn cho trang Xem gần đây (cùng giao diện với Tin đã lưu)
  factory SavedListingsRepository.recentlyViewed() => ApiSavedListingsRepository(path: '/listings/recently-viewed');

  /// Trang [page] (từ 1) của các tin đã lưu, mới lưu trước
  Future<PagedResult<ListingCardItem>> getPage({int page = 1});

  Future<void> setFavorite(String listingId, bool favorite);
}
/// Gọi backend:
/// - `GET [path]?page=&limit=` → `{ data: [Listing + isFavorite], meta }`, chỉ tin còn
///   hiển thị: `/listings/favorites` (mới lưu trước) hoặc `/listings/recently-viewed`
///   (30 tin vừa xem, mới xem trước; backend ghi khi mở `GET /listings/:id`)
/// - `PUT|DELETE /listings/:id/favorite`
class ApiSavedListingsRepository implements SavedListingsRepository {
  ApiSavedListingsRepository({
    ApiClient? apiClient,
    this.path = '/listings/favorites',
  }) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;
  final String path;

  @override
  Future<PagedResult<ListingCardItem>> getPage({int page = 1}) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      path,
      queryParameters: {
        'page': page,
        'limit': SavedListingsRepository.pageSize,
      },
    );
    return PagedResult.fromJson(
      response.data ?? const {},
      ListingCardItem.fromJson,
      page: page,
      pageSize: SavedListingsRepository.pageSize,
    );
  }

  @override
  Future<void> setFavorite(String listingId, bool favorite) async {
    final path = '/listings/${Uri.encodeComponent(listingId)}/favorite';
    favorite
        ? await _apiClient.dio.put<void>(path)
        : await _apiClient.dio.delete<void>(path);
  }
}
