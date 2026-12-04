import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/models/listing_filter.dart';

import 'package:restore/data/models/partner_model.dart';
import '../../repositories/partner_directory_repository.dart';
import 'partners_directory_state.dart';

/// Trang Đối Tác RoundStore: poster Đối tác, các khu Đối tác / sản phẩm nổi bật và
/// lưới mọi sản phẩm của các Đối tác
class PartnersDirectoryCubit extends Cubit<PartnersDirectoryState> {
  PartnersDirectoryCubit({required PartnerDirectoryRepository repository})
    : _repository = repository,
      super(const PartnersDirectoryState());

  final PartnerDirectoryRepository _repository;

  /// Tăng mỗi lần tải lại để bỏ kết quả của lần tải cũ về muộn
  /// (VD bấm đổi bộ lọc liên tục)
  int _requestId = 0;

  @override
  void emit(PartnersDirectoryState state) {
    // Bỏ qua kết quả về muộn sau khi trang đã đóng
    if (!isClosed) super.emit(state);
  }

  Future<void> start() => _reload();

  /// Kéo để làm mới: giữ nội dung cũ tới khi có dữ liệu mới
  Future<void> refresh() => _reload(showLoading: false);

  Future<void> retry() => _reload();

  /// Chọn danh mục của lưới sản phẩm, null là "Tất cả"
  Future<void> selectCategory(String? categoryId) {
    if (categoryId == state.categoryId) return Future.value();
    return _reloadProducts(state.copyWith(categoryId: () => categoryId));
  }

  Future<void> setSort(ListingSort sort) {
    if (sort == state.sort) return Future.value();
    return _reloadProducts(state.copyWith(sort: sort));
  }

  /// Đổi bộ lọc chỉ tải lại lưới sản phẩm, giữ các khu phía trên. Lỗi thì
  /// giữ danh sách và bộ lọc cũ.
  Future<void> _reloadProducts(PartnersDirectoryState next) async {
    final previous = state;
    final requestId = ++_requestId;
    emit(next.copyWith(isLoadingProducts: true, isLoadingMore: false));
    try {
      final result = await _repository.getListings(state.filter);
      if (requestId != _requestId) return;
      emit(
        state.copyWith(
          products: result.items,
          page: result.page,
          hasMore: result.hasMore,
          isLoadingProducts: false,
        ),
      );
    } catch (_) {
      if (requestId == _requestId) {
        emit(
          state.copyWith(
            categoryId: () => previous.categoryId,
            sort: previous.sort,
            isLoadingProducts: false,
          ),
        );
      }
    }
  }

  /// Tải trang tiếp theo của lưới sản phẩm; tự bỏ qua khi đang tải hoặc đã hết
  Future<void> loadMore() async {
    if (state.status != PartnersDirectoryStatus.ready ||
        state.isLoadingProducts ||
        !state.hasMore ||
        state.isLoadingMore) {
      return;
    }
    final requestId = _requestId;
    emit(state.copyWith(isLoadingMore: true));
    try {
      final result = await _repository.getListings(
        state.filter,
        page: state.page + 1,
      );
      if (requestId != _requestId) return;
      emit(
        state.copyWith(
          products: [...state.products, ...result.items],
          page: result.page,
          hasMore: result.hasMore,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      if (requestId == _requestId) emit(state.copyWith(isLoadingMore: false));
    }
  }

  /// Theo dõi / bỏ theo dõi ngay trên UI, lỗi API thì trả lại như cũ
  Future<void> toggleFollow(PartnerModel item) async {
    final id = item.id;
    final following = !item.isFollowing;
    syncFollowing(id, following);
    try {
      await _repository.setFollowing(id, following);
    } catch (_) {
      syncFollowing(id, !following);
    }
  }

  /// Cập nhật thẻ Đối tác sau khi theo dõi / bỏ theo dõi ở trang cá nhân
  void syncFollowing(String partnerId, bool following) => emit(
    state.copyWith(
      overview: state.overview.withFollowing(partnerId, following),
    ),
  );

  /// Đổi trạng thái lưu tin ngay trên UI, lỗi API thì trả lại như cũ
  Future<void> toggleFavorite(ListingCardItem item) async {
    final id = item.listing.id;
    final favorite = !item.isFavorite;
    syncFavorite(id, favorite);
    try {
      await _repository.setFavorite(id, favorite);
    } catch (_) {
      syncFavorite(id, !favorite);
    }
  }

  /// Cập nhật thẻ tin ở mọi khu và lưới phía dưới
  void syncFavorite(String listingId, bool favorite) => emit(
    state.copyWith(
      overview: state.overview.withFavorite(listingId, favorite),
      products: [
        for (final item in state.products)
          item.listing.id == listingId
              ? item.copyWith(isFavorite: favorite)
              : item,
      ],
    ),
  );

  /// Tải lại các khu phía trên và trang đầu của lưới sản phẩm theo bộ lọc
  /// đang chọn. [showLoading] false khi kéo để làm mới.
  Future<void> _reload({bool showLoading = true}) async {
    final requestId = ++_requestId;
    if (showLoading) {
      emit(
        state.copyWith(
          status: PartnersDirectoryStatus.loading,
          isLoadingMore: false,
          isLoadingProducts: false,
        ),
      );
    }
    try {
      final (overview, result) = await (
        _repository.getOverview(),
        _repository.getListings(state.filter),
      ).wait;
      if (requestId != _requestId) return;
      emit(
        state.copyWith(
          status: PartnersDirectoryStatus.ready,
          overview: overview,
          products: result.items,
          page: result.page,
          hasMore: result.hasMore,
          isLoadingMore: false,
          isLoadingProducts: false,
        ),
      );
    } catch (_) {
      if (requestId != _requestId) return;
      // Làm mới thất bại thì giữ nội dung đang có
      if (showLoading || state.status != PartnersDirectoryStatus.ready) {
        emit(state.copyWith(status: PartnersDirectoryStatus.failure));
      }
    }
  }
}
