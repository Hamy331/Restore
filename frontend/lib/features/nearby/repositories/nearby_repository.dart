import 'package:dio/dio.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/shared/models/geo_point.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/models/listing_filter.dart';
import 'package:restore/shared/models/paged_result.dart';

import '../models/nearby_origin.dart';

/// Nguồn dữ liệu cho trang Gần bạn
abstract class NearbyRepository {
  /// Số tin tối đa mỗi lượt tải
  static const int pageSize = 10;

  /// Khu vực mặc định của tài khoản (địa chỉ đã lưu mới dùng gần nhất), dùng
  /// khi chưa lấy được GPS; null khi tài khoản chưa có địa chỉ nào
  Future<NearbyOrigin?> getDefaultOrigin();

  /// Tin quanh [origin] theo [filter] (bán kính, danh mục, giá, tình trạng,
  /// kiểu giao dịch, sắp xếp),
  /// [page] bắt đầu từ 1. Mỗi tin có sẵn `distanceKm` tính từ [origin].
  Future<PagedResult<ListingCardItem>> getNearby(
    GeoPoint origin,
    ListingFilter filter, {
    int page = 1,
  });

  Future<void> setFavorite(String listingId, bool favorite);
}
/// Gọi backend:
/// - `GET /users/me/location` → `{ data: { label, latitude, longitude } }`,
///   `{ data: null }` khi chưa có địa chỉ đã lưu
/// - `GET /listings?filter=nearby&latitude=&longitude=&radiusKm=&categoryId=
///   &minPrice=&maxPrice=&condition=&page=&limit=`
///   → `{ data: [Listing + areaLabel, distanceKm, isFavorite], meta: { hasMore } }`
///   (backend luôn xếp gần nhất trước)
class ApiNearbyRepository implements NearbyRepository {
  ApiNearbyRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  @override
  Future<NearbyOrigin?> getDefaultOrigin() async {
    final Map<String, dynamic> json;
    try {
      json = await _get('/users/me/location');
    } on DioException catch (error) {
      // Server cũ chưa có route này: coi như chưa có khu vực mặc định
      if (error.response?.statusCode == 404) return null;
      rethrow;
    }
    final data = json['data'];
    if (data is! Map) return null;
    return NearbyOrigin.fromJson(Map<String, dynamic>.from(data));
  }

  @override
  Future<PagedResult<ListingCardItem>> getNearby(
    GeoPoint origin,
    ListingFilter filter, {
    int page = 1,
  }) async {
    final json = await _get(
      '/listings',
      query: {
        ...filter.toQuery(),
        'filter': 'nearby',
        ...origin.toJson(),
        'page': page,
        'limit': NearbyRepository.pageSize,
      },
    );
    return PagedResult.fromJson(
      json,
      ListingCardItem.fromJson,
      page: page,
      pageSize: NearbyRepository.pageSize,
    );
  }

  @override
  Future<void> setFavorite(String listingId, bool favorite) async {
    final path = '/listings/$listingId/favorite';
    favorite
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
}
