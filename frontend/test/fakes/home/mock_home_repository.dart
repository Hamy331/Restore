// Dữ liệu giả cho test: tách từ lib/features/home/repositories/home_repository.dart
import 'home_mock_data.dart';
import 'package:restore/features/home/models/home_banner.dart';
import 'package:restore/features/home/models/home_listing_filter.dart';
import 'package:restore/features/home/repositories/home_repository.dart';
import '../listings/mock_favorite_store.dart';
import 'package:restore/shared/models/geo_point.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/models/paged_result.dart';

/// Đọc dữ liệu mẫu, có độ trễ giả lập để UI xử lý trạng thái tải
class MockHomeRepository implements HomeRepository {
  MockHomeRepository({this.latency = const Duration(milliseconds: 500)});

  final Duration latency;

  List<ListingCardItem> _items() => [
    for (final json in HomeMockData.listings(DateTime.now()))
      ListingCardItem.fromJson(
        json,
      ).copyWith(isFavorite: MockFavoriteStore.contains('${json['id']}')),
  ];

  @override
  Future<List<HomeBanner>> getBanners() async {
    await Future<void>.delayed(latency);
    return HomeMockData.banners.map(HomeBanner.fromJson).toList();
  }

  @override
  Future<List<ListingCardItem>> getRecommended() async {
    await Future<void>.delayed(latency);
    return _items()
        .where((item) => item.isFeatured)
        .take(HomeRepository.pageSize)
        .toList();
  }

  @override
  Future<PagedResult<ListingCardItem>> getLatest(
    HomeListingFilter filter, {
    int page = 1,
    GeoPoint? origin,
  }) async {
    await Future<void>.delayed(latency);
    final matches = _items().where((item) {
      return switch (filter) {
        HomeListingFilter.forYou || HomeListingFilter.newest => true,
        HomeListingFilter.nearby => (item.distanceKm ?? double.infinity) <= 5,
        HomeListingFilter.partner => item.listing.isPartner,
        HomeListingFilter.free => item.listing.isFree,
        // Dữ liệu mẫu không có danh sách theo dõi
        HomeListingFilter.following => false,
      };
    }).toList();
    if (filter == HomeListingFilter.nearby) {
      matches.sort((a, b) => a.distanceKm!.compareTo(b.distanceKm!));
    }
    if (filter == HomeListingFilter.newest) {
      matches.sort(
        (a, b) => (b.listing.createdAt?.millisecondsSinceEpoch ?? 0).compareTo(
          a.listing.createdAt?.millisecondsSinceEpoch ?? 0,
        ),
      );
    }
    const size = HomeRepository.pageSize;
    final start = (page - 1) * size;
    return PagedResult(
      items: matches.skip(start).take(size).toList(),
      page: page,
      hasMore: start + size < matches.length,
    );
  }

  @override
  Future<void> setFavorite(String listingId, bool favorite) async {
    MockFavoriteStore.set(listingId, favorite);
  }
}
