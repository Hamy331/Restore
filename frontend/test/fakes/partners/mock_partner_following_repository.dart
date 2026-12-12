// Dữ liệu giả cho test: tách từ lib/features/partners/repositories/partner_following_repository.dart
import '../listings/mock_favorite_store.dart';
import 'package:restore/features/partners/models/followed_partner.dart';
import 'package:restore/features/partners/repositories/partner_following_repository.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/models/paged_result.dart';
import 'mock_partner_directory_repository.dart';

/// Dùng chung tập Đối tác mẫu và tập đang theo dõi với trang Đối Tác RoundStore
class MockPartnerFollowingRepository implements PartnerFollowingRepository {
  MockPartnerFollowingRepository({
    this.latency = const Duration(milliseconds: 300),
  });

  final Duration latency;

  PagedResult<T> _empty<T>(int page) =>
      PagedResult(items: const [], page: page, hasMore: false);

  @override
  Future<PagedResult<FollowedPartner>> followedPartners({int page = 1}) async {
    await Future<void>.delayed(latency);
    final followed = [
      for (final partner in MockPartnerDirectoryRepository.samplePartners)
        if (partner.isFollowing) FollowedPartner(partner: partner),
    ];
    return PagedResult(
      items: page == 1 ? followed : const [],
      page: page,
      hasMore: false,
      totalItems: followed.length,
    );
  }

  @override
  Future<PagedResult<ListingCardItem>> followedListings({int page = 1}) async {
    await Future<void>.delayed(latency);
    return _empty(page);
  }

  @override
  Future<List<PartnerSuggestion>> suggestions({int limit = 10}) async {
    await Future<void>.delayed(latency);
    return [
      for (final partner in MockPartnerDirectoryRepository.samplePartners)
        if (!partner.isFollowing) PartnerSuggestion(partner: partner),
    ].take(limit).toList();
  }

  @override
  Future<PagedResult<ListingCardItem>> partnerListings(
    String partnerId, {
    int page = 1,
  }) async {
    await Future<void>.delayed(latency);
    return _empty(page);
  }

  @override
  Future<void> setFollowing(String partnerId, bool following) async {
    following
        ? MockPartnerDirectoryRepository.followingIds.add(partnerId)
        : MockPartnerDirectoryRepository.followingIds.remove(partnerId);
  }

  @override
  Future<void> setFavorite(String listingId, bool favorite) async =>
      MockFavoriteStore.set(listingId, favorite);
}
