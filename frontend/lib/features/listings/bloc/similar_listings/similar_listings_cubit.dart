import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/features/category_detail/repositories/category_listings_repository.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/models/listing_filter.dart';
import 'similar_listings_state.dart';

class SimilarListingsCubit extends Cubit<SimilarListingsState> {
  SimilarListingsCubit(
    String listingId, {
    CategoryListingsRepository? repository,
  }) : _repository = repository ?? ApiCategoryListingsRepository(),
       _seen = {listingId},
       super(const SimilarListingsState());
  final CategoryListingsRepository _repository;
  static const _limit = 20, _batchSize = 6;
  final Set<String> _seen;
  final _items = <ListingCardItem>[];
  final _saving = <String>{};
  int _nextPage = 1;
  bool _hasMore = true;

  Future<void> load(String categoryId) async {
    if (state.loading ||
        state.visible >= _limit ||
        (!_hasMore && state.visible >= _items.length)) {
      return;
    }
    final target = (state.visible + _batchSize).clamp(0, _limit);
    emit(
      SimilarListingsState(
        items: state.items,
        visible: state.visible,
        loading: true,
      ),
    );
    try {
      while (_hasMore && _items.length < target) {
        final page = await _repository.getListings(
          ListingFilter(categoryId: categoryId),
          page: _nextPage,
        );
        if (isClosed) return;
        for (final item in page.items) {
          if (_seen.add(item.listing.id)) _items.add(item);
          if (_items.length == _limit) break;
        }
        _nextPage++;
        _hasMore = page.hasMore && page.items.isNotEmpty;
      }
      emit(
        SimilarListingsState(
          items: List.unmodifiable(_items),
          visible: target.clamp(0, _items.length),
        ),
      );
    } catch (_) {
      if (!isClosed) {
        emit(
          SimilarListingsState(
            items: List.unmodifiable(_items),
            visible: state.visible,
            failed: true,
          ),
        );
      }
    }
  }

  void updateFavorite(String id, bool favorite) {
    final index = _items.indexWhere((item) => item.listing.id == id);
    if (index < 0 || isClosed) return;
    _items[index] = _items[index].copyWith(isFavorite: favorite);
    emit(
      SimilarListingsState(
        items: List.unmodifiable(_items),
        visible: state.visible,
        loading: state.loading,
        failed: state.failed,
      ),
    );
  }

  Future<void> toggleFavorite(ListingCardItem item) async {
    final id = item.listing.id;
    if (!_saving.add(id)) return;
    updateFavorite(id, !item.isFavorite);
    try {
      await _repository.setFavorite(id, !item.isFavorite);
    } catch (_) {
      updateFavorite(id, item.isFavorite);
    } finally {
      _saving.remove(id);
    }
  }
}
