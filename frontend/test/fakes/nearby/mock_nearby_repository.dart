// Dữ liệu giả cho test: tách từ lib/features/nearby/repositories/nearby_repository.dart
import '../listings/mock_favorite_store.dart';
import 'nearby_mock_data.dart';
import 'package:restore/features/nearby/models/nearby_origin.dart';
import 'package:restore/features/nearby/repositories/nearby_repository.dart';
import '../shared/listing_filter_mock_data.dart';
import 'package:restore/shared/models/geo_point.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/models/listing_filter.dart';
import 'package:restore/shared/models/paged_result.dart';

/// Đọc dữ liệu mẫu, có độ trễ giả lập để UI xử lý trạng thái tải
class MockNearbyRepository implements NearbyRepository {
  MockNearbyRepository({this.latency = const Duration(milliseconds: 500)});

  final Duration latency;

  @override
  Future<NearbyOrigin?> getDefaultOrigin() async =>
      NearbyOrigin.fromJson(NearbyMockData.defaultOrigin);

  @override
  Future<PagedResult<ListingCardItem>> getNearby(
    GeoPoint origin,
    ListingFilter filter, {
    int page = 1,
  }) async {
    await Future<void>.delayed(latency);
    final radius = filter.radiusKm ?? double.infinity;

    final matches = <ListingCardItem>[];
    for (final json in NearbyMockData.listings(DateTime.now(), origin)) {
      final item = ListingCardItem.fromJson(json);
      final listing = item.listing;
      final distance = listing.geoPoint?.distanceTo(origin);
      if (distance == null || distance > radius) continue;
      if (!filter.matches(listing)) continue;
      matches.add(
        item.copyWith(
          distanceKm: distance,
          isFavorite: MockFavoriteStore.contains(listing.id),
        ),
      );
    }

    // Tin không có giá xếp cuối khi sắp theo giá
    int byPrice(ListingCardItem a, ListingCardItem b, {bool desc = false}) {
      final pa = a.listing.price;
      final pb = b.listing.price;
      if (pa == null || pb == null) {
        return pa == null ? (pb == null ? 0 : 1) : -1;
      }
      return desc ? pb.compareTo(pa) : pa.compareTo(pb);
    }

    final epoch = DateTime.fromMillisecondsSinceEpoch(0);
    matches.sort(switch (filter.sort) {
      ListingSort.nearest ||
      ListingSort.relevance => (a, b) => a.distanceKm!.compareTo(b.distanceKm!),
      ListingSort.newest => (a, b) => (b.listing.createdAt ?? epoch).compareTo(
        a.listing.createdAt ?? epoch,
      ),
      ListingSort.priceLow => byPrice,
      ListingSort.priceHigh => (a, b) => byPrice(a, b, desc: true),
    });

    const size = NearbyRepository.pageSize;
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
