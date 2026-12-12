// Dữ liệu giả cho test: tách từ lib/features/partners/repositories/partner_directory_repository.dart
import 'package:restore/data/models/partner_model.dart';
import 'package:restore/data/models/partner_policy.dart';
import '../listings/mock_favorite_store.dart';
import 'package:restore/features/partners/models/partners_overview.dart';
import 'package:restore/features/partners/repositories/partner_directory_repository.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/models/listing_filter.dart';
import 'package:restore/shared/models/paged_result.dart';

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
      partner('samsung', 'Sao Việt Mobile', 1200, 300),
      partner('apple', 'Táo Xanh Mobile', 980, 40),
      partner('xiaomi', 'Nhà Thông Minh 24h', 640, 20),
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
  Future<void> setFollowing(String partnerId, bool following) async {
    following ? followingIds.add(partnerId) : followingIds.remove(partnerId);
  }

  @override
  Future<void> setFavorite(String listingId, bool favorite) async {
    MockFavoriteStore.set(listingId, favorite);
  }
}
