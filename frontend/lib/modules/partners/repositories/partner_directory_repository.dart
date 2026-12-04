import 'package:restore/core/config/app_environment.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/data/models/partner_model.dart';
import 'package:restore/data/models/partner_policy.dart';
import 'package:restore/data/models/running_poster_model.dart';
import 'package:restore/modules/listings/data/mock_favorite_store.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/models/listing_filter.dart';
import 'package:restore/shared/models/paged_result.dart';

import '../models/partners_overview.dart';

/// Nguồn dữ liệu cho trang Đối Tác RoundStore và poster Đối tác đang chạy
abstract class PartnerDirectoryRepository {
  /// Số tin tối đa mỗi lượt tải
  static const int pageSize = 10;

  factory PartnerDirectoryRepository() => AppEnvironment.useMockData
      ? MockPartnerDirectoryRepository()
      : ApiPartnerDirectoryRepository();

  /// Mọi khu của trang Đối Tác RoundStore trừ lưới "Tất cả sản phẩm"
  Future<PartnersOverview> getOverview();

  /// Tin của mọi Đối tác theo [filter], [page] bắt đầu từ 1.
  Future<PagedResult<ListingCardItem>> getListings(
    ListingFilter filter, {
    int page = 1,
  });

  /// Poster Đối tác đang chạy cho banner trang chủ (sau banner admin)
  Future<List<RunningPosterModel>> runningPosters();

  /// Theo dõi / bỏ theo dõi Đối tác (theo dõi người dùng)
  Future<void> setFollowing(String partnerId, bool following);

  Future<void> setFavorite(String listingId, bool favorite);
}

/// Gọi backend:
/// - `GET /partners/overview` → `{ data: { stats, categories, posters,
///   famousPartners, newPartners, newReleases: [tin + partner],
///   showcases: [{ partner, listings }] } }`
/// - `GET /listings?partnerOnly=true&categoryId=&sort=&page=&limit=`
/// - `GET /partners/posters`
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
  Future<List<RunningPosterModel>> runningPosters() async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '/partners/posters',
    );
    return RunningPosterModel.listFromJson(response.data?['data']);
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

/// Dữ liệu mẫu tối giản để xem giao diện khi chạy không có backend
class MockPartnerDirectoryRepository implements PartnerDirectoryRepository {
  MockPartnerDirectoryRepository({
    this.latency = const Duration(milliseconds: 300),
  });

  final Duration latency;

  static final Set<String> followingIds = {};

  static List<PartnerModel> get samplePartners {
    final now = DateTime.now();
    PartnerModel partner(String key, String name, int followers, int days) =>
        PartnerModel(
          id: 'partner-$key',
          fullName: name,
          username: key,
          avatarUrl: 'assets/images/shops/$key.png',
          followerCount: followers,
          listingCount: 3,
          ratingAverage: 4.8,
          ratingCount: 120,
          isFollowing: followingIds.contains('partner-$key'),
          partnerPolicy: const PartnerPolicy(
            warrantyMonths: 12,
            returnDays: 15,
          ),
          partnerSince: now.subtract(Duration(days: days)),
        );
    return [
      partner('samsung', 'Samsung Official Store', 1200, 300),
      partner('apple', 'Apple Store Việt Nam', 980, 40),
      partner('xiaomi', 'Xiaomi Store', 640, 20),
    ];
  }

  @override
  Future<PartnersOverview> getOverview() async {
    await Future<void>.delayed(latency);
    final partners = samplePartners;
    return PartnersOverview(
      partnerCount: partners.length,
      famousPartners: partners,
      newPartners: [
        for (final partner in partners)
          if (DateTime.now().difference(partner.partnerSince!).inDays <= 180)
            partner,
      ],
    );
  }

  @override
  Future<PagedResult<ListingCardItem>> getListings(
    ListingFilter filter, {
    int page = 1,
  }) async {
    await Future<void>.delayed(latency);
    return PagedResult(items: const [], page: page, hasMore: false);
  }

  @override
  Future<List<RunningPosterModel>> runningPosters() async => const [];

  @override
  Future<void> setFollowing(String partnerId, bool following) async {
    following ? followingIds.add(partnerId) : followingIds.remove(partnerId);
  }

  @override
  Future<void> setFavorite(String listingId, bool favorite) async {
    MockFavoriteStore.set(listingId, favorite);
  }
}
