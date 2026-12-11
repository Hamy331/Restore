import 'package:equatable/equatable.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/models/listing_filter.dart';

import '../../models/partners_overview.dart';

enum PartnersDirectoryStatus {
  /// Đang tải trang lần đầu (hoặc thử lại sau lỗi)
  loading,
  ready,
  failure,
}

class PartnersDirectoryState extends Equatable {
  /// Cách sắp xếp lưới "Tất cả sản phẩm"
  static const List<ListingSort> sortOptions = [
    ListingSort.newest,
    ListingSort.priceLow,
    ListingSort.priceHigh,
  ];

  final PartnersDirectoryStatus status;

  final PartnersOverview overview;

  /// Bộ lọc lưới "Tất cả sản phẩm": danh mục (null là "Tất cả"), chỉ tin
  /// đang giảm giá và cách sắp xếp
  final String? categoryId;
  final ListingSort sort;

  /// Lưới "Tất cả sản phẩm"
  final List<ListingCardItem> products;

  /// Trang cuối đã tải của [products]
  final int page;
  final bool hasMore;
  final bool isLoadingMore;

  /// Đang tải lại riêng lưới sản phẩm (vừa đổi bộ lọc)
  final bool isLoadingProducts;

  const PartnersDirectoryState({
    this.status = PartnersDirectoryStatus.loading,
    this.overview = const PartnersOverview(),
    this.categoryId,
    this.sort = ListingSort.newest,
    this.products = const [],
    this.page = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isLoadingProducts = false,
  });

  /// Bộ lọc gửi API cho lưới sản phẩm
  ListingFilter get filter => ListingFilter(categoryId: categoryId, sort: sort);

  /// Các trường có thể null nhận hàm trả giá trị để xoá được về null
  PartnersDirectoryState copyWith({
    PartnersDirectoryStatus? status,
    PartnersOverview? overview,
    String? Function()? categoryId,
    ListingSort? sort,
    List<ListingCardItem>? products,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isLoadingProducts,
  }) => PartnersDirectoryState(
    status: status ?? this.status,
    overview: overview ?? this.overview,
    categoryId: categoryId == null ? this.categoryId : categoryId(),
    sort: sort ?? this.sort,
    products: products ?? this.products,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    isLoadingProducts: isLoadingProducts ?? this.isLoadingProducts,
  );

  @override
  List<Object?> get props => [
    status,
    overview,
    categoryId,
    sort,
    products,
    page,
    hasMore,
    isLoadingMore,
    isLoadingProducts,
  ];
}
