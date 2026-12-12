import 'package:restore/core/network/api_client.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/models/listing_filter.dart';
import 'package:restore/shared/models/paged_result.dart';

import '../models/partners_overview.dart';

/// Nguồn dữ liệu cho trang Đối Tác RoundStore
abstract class PartnerDirectoryRepository {
  /// Số tin tối đa mỗi lượt tải
  static const int pageSize = 10;

  factory PartnerDirectoryRepository() => ApiPartnerDirectoryRepository();

  /// Mọi khu của trang Đối Tác RoundStore trừ lưới "Tất cả sản phẩm"
  Future<PartnersOverview> getOverview();

  /// Tin của mọi Đối tác theo [filter], [page] bắt đầu từ 1.
  Future<PagedResult<ListingCardItem>> getListings(
    ListingFilter filter, {
    int page = 1,
  });

  /// Theo dõi / bỏ theo dõi Đối tác (theo dõi người dùng)
  Future<void> setFollowing(String partnerId, bool following);

  Future<void> setFavorite(String listingId, bool favorite);
}

/// Gọi backend:
/// - `GET /partners/overview` → `{ data: { stats, categories,
///   famousPartners, newPartners, newReleases: [tin + partner],
///   showcases: [{ partner, listings }] } }`
/// - `GET /listings?partnerOnly=true&categoryId=&sort=&page=&limit=`
/// - `POST /users/:id/follow`, `DELETE /users/:id/follow`
class ApiPartnerDirectoryRepository implements PartnerDirectoryRepository {
  ApiPartnerDirectoryRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  @override
  Future<PartnersOverview> getOverview() async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '/partners/overview',
    );
    final data = response.data?['data'];
    if (data is! Map) throw const FormatException('Missing response data');
    return PartnersOverview.fromJson(Map<String, dynamic>.from(data));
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
        'partnerOnly': true,
        'page': page,
        'limit': PartnerDirectoryRepository.pageSize,
      },
    );
    return PagedResult.fromJson(
      response.data ?? const {},
      ListingCardItem.fromJson,
      page: page,
      pageSize: PartnerDirectoryRepository.pageSize,
    );
  }

  @override
  Future<void> setFollowing(String partnerId, bool following) async {
    final path = '/users/$partnerId/follow';
    following
        ? await _apiClient.dio.post<void>(path)
        : await _apiClient.dio.delete<void>(path);
  }

  @override
  Future<void> setFavorite(String listingId, bool favorite) async {
    final path = '/listings/$listingId/favorite';
    favorite
        ? await _apiClient.dio.post<void>(path)
        : await _apiClient.dio.delete<void>(path);
  }
}
