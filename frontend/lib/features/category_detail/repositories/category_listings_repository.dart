import 'package:restore/core/network/api_client.dart';
import 'package:restore/data/models/category_model.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/models/listing_filter.dart';
import 'package:restore/shared/models/paged_result.dart';

/// Nguồn dữ liệu cho trang chi tiết danh mục
abstract class CategoryListingsRepository {
  /// Số tin tối đa mỗi lượt tải
  static const int pageSize = 10;

  /// Thông tin danh mục, dùng khi mở trang bằng đường dẫn (chưa có sẵn
  /// danh mục từ trang trước)
  Future<CategoryModel> getCategory(String categoryId);

  /// Tin thuộc danh mục theo [filter] (đã chứa categoryId), [page] bắt đầu
  /// từ 1
  Future<PagedResult<ListingCardItem>> getListings(
    ListingFilter filter, {
    int page = 1,
  });

  /// Tin Hot sale (đang có tin ưu tiên) của danh mục, tối đa [pageSize]
  Future<List<ListingCardItem>> getHotSale(String categoryId);

  Future<void> setFavorite(String listingId, bool favorite);
}
/// Gọi backend:
/// - `GET /catalog/categories/:id` → `{ data: Category }`
/// - `GET /listings/recommended?categoryId=&limit=` → `{ data: [Listing] }`
///   (Hot sale)
/// - `GET /listings?categoryId=&deal=&sort=&minPrice=&maxPrice=&condition=
///   &page=&limit=`
///   → `{ data: [Listing + areaLabel, distanceKm, isFavorite], meta: { hasMore } }`
class ApiCategoryListingsRepository implements CategoryListingsRepository {
  ApiCategoryListingsRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  @override
  Future<CategoryModel> getCategory(String categoryId) async {
    // Backend chỉ có API danh sách danh mục, nên lấy danh sách rồi tìm theo
    // id (mở trang bằng đường dẫn / tải lại trang trên web)
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '/catalog/categories',
    );
    final data = response.data?['data'];
    final list = data is List
        ? data
        : data is Map
        ? (data['items'] ?? data['categories']) as List? ?? const []
        : const [];
    for (final item in list) {
      if (item is Map && '${item['id']}' == categoryId) {
        return CategoryModel.fromJson(Map<String, dynamic>.from(item));
      }
    }
    throw StateError('Category $categoryId not found');
  }

  @override
  Future<PagedResult<ListingCardItem>> getListings(
    ListingFilter filter, {
    int page = 1,
  }) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '/listings',
      queryParameters: {
        ...filter.toQuery(),
        'page': page,
        'limit': CategoryListingsRepository.pageSize,
      },
    );
    return PagedResult.fromJson(
      response.data ?? const {},
      ListingCardItem.fromJson,
      page: page,
      pageSize: CategoryListingsRepository.pageSize,
    );
  }

  @override
  Future<List<ListingCardItem>> getHotSale(String categoryId) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '/listings/recommended',
      queryParameters: {
        'categoryId': categoryId,
        'limit': CategoryListingsRepository.pageSize,
      },
    );
    final data = response.data?['data'];
    if (data is! List) return const [];
    return [
      for (final json in data.whereType<Map>())
        ListingCardItem.fromJson(Map<String, dynamic>.from(json)),
    ];
  }

  @override
  Future<void> setFavorite(String listingId, bool favorite) async {
    final path = '/listings/$listingId/favorite';
    favorite
        ? await _apiClient.dio.post<void>(path)
        : await _apiClient.dio.delete<void>(path);
  }
}
