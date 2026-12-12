// Dữ liệu giả cho test: tách từ lib/features/category_detail/repositories/category_listings_repository.dart
import 'package:restore/data/models/category_model.dart';
import 'package:restore/features/category_detail/repositories/category_listings_repository.dart';
import '../home/home_mock_data.dart';
import '../listings/listing_mock_data.dart';
import '../listings/mock_favorite_store.dart';
import '../shared/listing_filter_mock_data.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/models/listing_filter.dart';
import 'package:restore/shared/models/paged_result.dart';

/// Đọc dữ liệu mẫu, có độ trễ giả lập để UI xử lý trạng thái tải
class MockCategoryListingsRepository implements CategoryListingsRepository {
  MockCategoryListingsRepository({
    this.latency = const Duration(milliseconds: 400),
  });

  final Duration latency;

  @override
  Future<CategoryModel> getCategory(String categoryId) async {
    await Future<void>.delayed(latency);
    final json = ListingMockData.categories.firstWhere(
      (category) => category['id'] == categoryId,
      orElse: () => throw StateError('Category $categoryId not found'),
    );
    return CategoryModel.fromJson(json);
  }

  @override
  Future<PagedResult<ListingCardItem>> getListings(
    ListingFilter filter, {
    int page = 1,
  }) async {
    await Future<void>.delayed(latency);

    final matches = <ListingCardItem>[];
    for (final json in HomeMockData.listings(DateTime.now())) {
      final item = ListingCardItem.fromJson(json);
      final listing = item.listing;
      if (!filter.matches(listing)) continue;
      matches.add(
        item.copyWith(isFavorite: MockFavoriteStore.contains(listing.id)),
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
    int byNewest(ListingCardItem a, ListingCardItem b) =>
        (b.listing.createdAt ?? epoch).compareTo(a.listing.createdAt ?? epoch);

    matches.sort(switch (filter.sort) {
      ListingSort.priceLow => byPrice,
      ListingSort.priceHigh => (a, b) => byPrice(a, b, desc: true),
      ListingSort.newest ||
      ListingSort.nearest ||
      ListingSort.relevance => byNewest,
    });

    const size = CategoryListingsRepository.pageSize;
    final start = (page - 1) * size;
    return PagedResult(
      items: matches.skip(start).take(size).toList(),
      page: page,
      hasMore: start + size < matches.length,
    );
  }

  @override
  Future<List<ListingCardItem>> getHotSale(String categoryId) async {
    await Future<void>.delayed(latency);
    return [
          for (final json in HomeMockData.listings(DateTime.now()))
            ListingCardItem.fromJson(json),
        ]
        .where(
          (item) => item.isFeatured && item.listing.categoryId == categoryId,
        )
        .map(
          (item) => item.copyWith(
            isFavorite: MockFavoriteStore.contains(item.listing.id),
          ),
        )
        .take(CategoryListingsRepository.pageSize)
        .toList();
  }

  @override
  Future<void> setFavorite(String listingId, bool favorite) async {
    MockFavoriteStore.set(listingId, favorite);
  }
}
