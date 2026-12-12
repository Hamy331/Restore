// Dữ liệu giả cho test: tách từ lib/features/hot_sale/repositories/hot_sale_repository.dart
import '../home/home_mock_data.dart';
import 'package:restore/features/hot_sale/repositories/hot_sale_repository.dart';
import '../listings/mock_favorite_store.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/models/paged_result.dart';

/// Đọc dữ liệu mẫu: tin có isFeatured trong dữ liệu trang chủ
class MockHotSaleRepository implements HotSaleRepository {
  MockHotSaleRepository({this.latency = const Duration(milliseconds: 400)});

  final Duration latency;

  @override
  Future<PagedResult<ListingCardItem>> getPage({int page = 1}) async {
    await Future<void>.delayed(latency);
    final all = [
      for (final json in HomeMockData.listings(DateTime.now()))
        ListingCardItem.fromJson(json),
    ].where((item) => item.isFeatured).toList();
    const size = HotSaleRepository.pageSize;
    final start = (page - 1) * size;
    return PagedResult(
      items: [
        for (final item in all.skip(start).take(size))
          item.copyWith(
            isFavorite: MockFavoriteStore.contains(item.listing.id),
          ),
      ],
      page: page,
      hasMore: start + size < all.length,
    );
  }

  @override
  Future<void> setFavorite(String listingId, bool favorite) async {
    MockFavoriteStore.set(listingId, favorite);
  }
}
