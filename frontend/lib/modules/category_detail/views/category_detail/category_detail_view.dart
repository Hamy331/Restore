import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/config/app_environment.dart';
import 'package:restore/core/ui/layouts/t_responsive_layout.dart';
import 'package:restore/data/models/category_model.dart';
import 'package:restore/modules/listings/repositories/category_repository.dart';
import 'package:restore/shared/models/listing_filter.dart';

import 'package:restore/modules/location/utils/listing_area.dart';

import '../../bloc/category_detail_cubit.dart';
import '../../bloc/category_detail_state.dart';
import '../../repositories/category_listings_repository.dart';
import 'category_detail_mobile_view.dart';

/// Route `/categories/:id`: tin đăng thuộc một danh mục.
/// [category] là danh mục vừa bấm (tuỳ chọn); thiếu thì trang tự tải.
/// Id [CategoryDetailState.allCategoriesId] là trang mọi danh mục: bỏ lọc
/// danh mục ở trang danh mục thì về đây, chip "Danh mục" mở bảng danh mục cha.
class CategoryDetailView extends StatefulWidget {
  final String categoryId;
  final CategoryModel? category;

  /// Danh mục con mở sẵn (`?sub=`), VD gợi ý "Điện thoại" trong ô tìm kiếm
  final String? subcategoryId;

  /// Mở từ trang tìm kiếm (`?from=search`): chạm ô tìm kiếm thì quay lại
  /// trang tìm kiếm đó thay vì mở thêm trang mới, như trang kết quả
  final bool fromSearch;

  /// Mở từ trang mọi danh mục (`?from=all`): quay lại hoặc bỏ lọc danh mục
  /// thì trở về trang đó
  final bool fromAll;

  /// Bộ lọc ban đầu (VD giữ giá, khu vực khi bỏ lọc danh mục); null là mặc
  /// định của trang
  final ListingFilter? filter;

  /// Nguồn tin của trang; null là theo môi trường (test truyền dữ liệu mẫu)
  final CategoryListingsRepository? repository;

  /// Danh mục cho bảng chọn danh mục; null là API
  final CategoryRepository? categoryRepository;

  const CategoryDetailView({
    super.key,
    required this.categoryId,
    this.category,
    this.subcategoryId,
    this.fromSearch = false,
    this.fromAll = false,
    this.filter,
    this.repository,
    this.categoryRepository,
  });

  static const String path = '/categories/:id';

  /// Đường dẫn mở trang của danh mục [categoryId]
  static String location(
    String categoryId, {
    String? subcategoryId,
    bool fromSearch = false,
    bool fromAll = false,
  }) {
    final query = {
      'sub': ?subcategoryId,
      if (fromSearch)
        'from': 'search'
      else if (fromAll)
        'from': 'all',
    };
    return Uri(
      path: '/categories/$categoryId',
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }

  /// Đường dẫn trang mọi danh mục
  static String allLocation({bool fromSearch = false}) =>
      location(CategoryDetailState.allCategoriesId, fromSearch: fromSearch);

  @override
  State<CategoryDetailView> createState() => _CategoryDetailViewState();
}

class _CategoryDetailViewState extends State<CategoryDetailView> {
  late final CategoryDetailCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = CategoryDetailCubit(
      repository:
          widget.repository ??
          (AppEnvironment.useMockData
              ? MockCategoryListingsRepository()
              : ApiCategoryListingsRepository()),
      categoryId: widget.categoryId,
      category: widget.category,
      filter:
          widget.filter ??
          CategoryDetailState.defaultFilterFor(
            widget.categoryId,
          ).withUserArea(context).withSubcategory(widget.subcategoryId),
    )..start();
  }

  @override
  void didUpdateWidget(CategoryDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.categoryId != oldWidget.categoryId) {
      _cubit.switchCategory(
        widget.categoryId,
        widget.category,
        widget.subcategoryId,
      );
    } else if (widget.subcategoryId != oldWidget.subcategoryId) {
      _cubit.selectSubcategory(widget.subcategoryId);
    }
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: TResponsiveLayout(
        mobile: CategoryDetailMobileView(
          fromSearch: widget.fromSearch,
          fromAll: widget.fromAll,
          categoryRepository: widget.categoryRepository,
        ),
        desktop: CategoryDetailMobileView(
          wide: true,
          fromSearch: widget.fromSearch,
          fromAll: widget.fromAll,
          categoryRepository: widget.categoryRepository,
        ),
      ),
    );
  }
}
