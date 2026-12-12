// Dữ liệu giả cho test: tách từ lib/features/saved_listings/repositories/saved_listings_repository.dart
import '../home/home_mock_data.dart';
import '../listings/mock_favorite_store.dart';
import 'package:restore/features/saved_listings/repositories/saved_listings_repository.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/models/paged_result.dart';

/// Tin mẫu trang chủ có id nằm trong MockFavoriteStore
class MockSavedListingsRepository implements SavedListingsRepository {
  MockSavedListingsRepository({
    this.latency = const Duration(milliseconds: 300),
  });

  final Duration latency;

  @override
  Future<PagedResult<ListingCardItem>> getPage({int page = 1}) async {
    await Future<void>.delayed(latency);
    final saved = [
      for (final json in HomeMockData.listings(DateTime.now()))
        if (MockFavoriteStore.contains('${json['id']}'))
          ListingCardItem.fromJson(json).copyWith(isFavorite: true),
    ];
    const size = SavedListingsRepository.pageSize;
    final start = (page - 1) * size;
    return PagedResult(
      items: saved.skip(start).take(size).toList(),
      page: page,
      hasMore: start + size < saved.length,
    );
  }

  @override
  Future<void> setFavorite(String listingId, bool favorite) async =>
      MockFavoriteStore.set(listingId, favorite);
}

/// Trang Xem gần đây khi chạy dữ liệu mẫu: 4 tin mẫu đầu tiên
class MockRecentlyViewedRepository extends MockSavedListingsRepository {
  MockRecentlyViewedRepository({super.latency});

  @override
  Future<PagedResult<ListingCardItem>> getPage({int page = 1}) async {
    await Future<void>.delayed(latency);
    return PagedResult(
      items: [
        for (final json in HomeMockData.listings(DateTime.now()).take(4))
          ListingCardItem.fromJson(
            json,
          ).copyWith(isFavorite: MockFavoriteStore.contains('${json['id']}')),
      ],
      page: 1,
      hasMore: false,
    );
  }
}
