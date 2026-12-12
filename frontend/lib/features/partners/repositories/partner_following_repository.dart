import 'package:restore/core/network/api_client.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/models/paged_result.dart';

import '../models/followed_partner.dart';

/// Đối tác mình đang theo dõi, tin mới của các Đối tác đó và gợi ý theo dõi.
abstract class PartnerFollowingRepository {
  static const int pageSize = 20;

  factory PartnerFollowingRepository() => ApiPartnerFollowingRepository();

  /// Đối tác đang theo dõi, theo dõi gần nhất trước. [page] từ 1.
  Future<PagedResult<FollowedPartner>> followedPartners({int page = 1});

  /// Tin mới nhất của các Đối tác đang theo dõi
  Future<PagedResult<ListingCardItem>> followedListings({int page = 1});

  /// Đối tác gợi ý theo dõi, hợp sở thích trước
  Future<List<PartnerSuggestion>> suggestions({int limit = 10});

  /// Tin mới nhất của một Đối tác (lọc theo Đối tác ở trang Đang theo dõi)
  Future<PagedResult<ListingCardItem>> partnerListings(
    String partnerId, {
    int page = 1,
  });

  Future<void> setFollowing(String partnerId, bool following);

  Future<void> setFavorite(String listingId, bool favorite);
}
/// Gọi backend:
/// - `GET /partners/following?page=&limit=` → `{ data: [thẻ Đối tác +
///   followedAt + newListingCount], pagination }`
/// - `GET /partners/following/listings?page=&limit=` → thẻ tin như trang chủ
/// - `GET /partners/following/suggestions?limit=` → `{ data: [thẻ Đối tác +
///   reason + previews] }`
/// - `GET /listings?ownerId=&page=&limit=` → tin mới nhất của một Đối tác
/// - `POST|DELETE /users/:id/follow`, `POST|DELETE /listings/:id/favorite`
class ApiPartnerFollowingRepository implements PartnerFollowingRepository {
  ApiPartnerFollowingRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<PagedResult<T>> _get<T>(
    String path,
    int page,
    T Function(Map<String, dynamic>) fromJson, {
    Map<String, dynamic> query = const {},
  }) async {
    const size = PartnerFollowingRepository.pageSize;
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      path,
      queryParameters: {...query, 'page': page, 'limit': size},
    );
    return PagedResult.fromJson(
      response.data ?? const {},
      fromJson,
      page: page,
      pageSize: size,
    );
  }

  @override
  Future<PagedResult<FollowedPartner>> followedPartners({int page = 1}) =>
      _get('/partners/following', page, FollowedPartner.fromJson);

  @override
  Future<PagedResult<ListingCardItem>> followedListings({int page = 1}) =>
      _get('/partners/following/listings', page, ListingCardItem.fromJson);

  @override
  Future<List<PartnerSuggestion>> suggestions({int limit = 10}) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '/partners/following/suggestions',
      queryParameters: {'limit': limit},
    );
    return [
      for (final json in response.data?['data'] as List? ?? const [])
        PartnerSuggestion.fromJson(Map<String, dynamic>.from(json as Map)),
    ];
  }

  @override
  Future<PagedResult<ListingCardItem>> partnerListings(
    String partnerId, {
    int page = 1,
  }) => _get(
    '/listings',
    page,
    ListingCardItem.fromJson,
    query: {'ownerId': partnerId},
  );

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
