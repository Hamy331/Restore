import 'package:restore/core/network/api_client.dart';

import '../../account/repositories/account_listings_repository.dart';
import '../../listings/models/posting_quota.dart';
import '../../listings/repositories/listings_repository.dart';
import '../../listings/repositories/posting_quota_repository.dart';
import '../models/listing_promotion.dart';
import '../models/promotion_hub.dart';

/// Nguồn dữ liệu trang quảng bá một tin. Lỗi 409 khi đẩy tin / lên Spotlight
/// ném [ListingBoostException] (BOOST_TOO_SOON, FEATURE_ALREADY_ACTIVE,
/// NOT_ENOUGH_CREDITS, LISTING_NOT_BOOSTABLE / LISTING_NOT_FEATURABLE).
abstract class PromotionRepository {
  factory PromotionRepository() => ApiPromotionRepository();

  /// Trang Boost: tin đang hiển thị kèm quảng bá đang chạy
  Future<PromotionHub> hub();

  Future<ListingPromotion> overview(String listingId);

  /// Tin của mình đang ở trang mấy của danh mục; null khi tin không hiển thị
  Future<ListingPlacement?> placement(String listingId);

  /// Gia hạn tin thêm [days] ngày bằng xu (lỗi ném
  /// `AccountListingActionException`, VD NOT_ENOUGH_CREDITS, EXTEND_TOO_LONG)
  Future<void> extend(String listingId, int days);

  /// Giá gia hạn theo chuyên mục và số xu trong ví (cho sheet gia hạn)
  Future<PostingQuota> postingQuota();

  /// Đẩy tin lên đầu 24 giờ
  Future<BoostResult> boost(String listingId, {int days = 1});

  /// Mua gói Spotlight [packageId], trả về hạn kết thúc
  Future<DateTime?> feature(String listingId, String packageId);
}

/// Gọi backend:
/// - `GET /listings/promotions`, `GET /listings/:id/promotion`,
///   `GET /listings/:id/placement`
/// - `POST /listings/:id/boost`, `POST /listings/:id/feature { packageId }`
/// - `POST /listings/:id/extend { days }`, `GET /listings/posting-quota`
class ApiPromotionRepository implements PromotionRepository {
  ApiPromotionRepository({ApiClient? apiClient, ListingsRepository? listings})
    : _apiClient = apiClient ?? ApiClient(),
      _listings = listings ?? ApiListingsRepository(apiClient: apiClient) {
    _account = ApiAccountListingsRepository(
      _listings,
      ApiPostingQuotaRepository(apiClient: apiClient),
    );
  }

  final ApiClient _apiClient;
  final ListingsRepository _listings;
  late final AccountListingsRepository _account;

  @override
  Future<PromotionHub> hub() async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '/listings/promotions',
    );
    final data = response.data?['data'];
    if (data is! Map) throw const FormatException('Missing promotions data');
    return PromotionHub.fromJson(Map<String, dynamic>.from(data));
  }

  @override
  Future<void> extend(String listingId, int days) =>
      _account.extend(listingId, days);

  @override
  Future<PostingQuota> postingQuota() => _account.postingQuota();

  @override
  Future<ListingPromotion> overview(String listingId) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '/listings/${Uri.encodeComponent(listingId)}/promotion',
    );
    final data = response.data?['data'];
    if (data is! Map) throw const FormatException('Missing promotion data');
    return ListingPromotion.fromJson(Map<String, dynamic>.from(data));
  }

  @override
  Future<ListingPlacement?> placement(String listingId) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '/listings/${Uri.encodeComponent(listingId)}/placement',
    );
    final data = response.data?['data'];
    return data is Map
        ? ListingPlacement.fromJson(Map<String, dynamic>.from(data))
        : null;
  }

  @override
  Future<BoostResult> boost(String listingId, {int days = 1}) =>
      _listings.boost(listingId, days: days);

  @override
  Future<DateTime?> feature(String listingId, String packageId) =>
      _listings.feature(listingId, packageId);
}
