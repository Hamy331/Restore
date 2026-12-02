import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_scroll.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/data/models/category_model.dart';
import 'package:restore/shared/utils/filter_categories.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/theme/app_header_palette.dart';
import 'package:restore/core/utils/formatters/distance_formatter.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/services/device_location_service.dart';
import 'package:restore/shared/widgets/filter/area_filter_panel.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/widgets/app_option_sheet.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';
import 'package:restore/shared/widgets/feedback_view.dart';
import 'package:restore/shared/widgets/app_load_error_view.dart';
import 'package:restore/shared/widgets/filter/app_listing_filter_sheet.dart';
import 'package:restore/shared/widgets/filter/app_listing_sort_sheet.dart';
import 'package:restore/shared/widgets/filter/listing_chip_filter_bar.dart';
import 'package:restore/shared/widgets/filter/listing_filter_labels.dart';
import 'package:restore/shared/widgets/glass/app_pinned_header_surface.dart';
import 'package:restore/shared/widgets/listing/app_listing_card.dart';
import 'package:restore/shared/widgets/listing/app_listing_sliver_grid.dart';
import 'package:restore/shared/widgets/loading/app_load_more.dart';
import 'package:restore/shared/widgets/loading/app_pull_to_refresh.dart';

import '../../bloc/nearby_cubit.dart';
import '../../bloc/nearby_state.dart';
import 'widgets/nearby_location_notice.dart';
import 'widgets/nearby_search_bar.dart';
import 'widgets/nearby_skeleton.dart';
import 'widgets/nearby_top_bar.dart';

class NearbyMobileView extends StatefulWidget {
  const NearbyMobileView({super.key});

  @override
  State<NearbyMobileView> createState() => _NearbyMobileViewState();
}

class _NearbyMobileViewState extends State<NearbyMobileView> {
  static const double _sidePadding = 16;
  static const double _contentRadius = 24;

  /// Ô địa điểm (48) + khoảng cách + hàng chip lọc (40) + lề trên dưới
  static const double _searchHeaderHeight = 8 + 48 + 10 + 40 + 12;

  /// Danh mục để hiện chip danh mục đang lọc và bộ lọc riêng của nó
  List<CategoryModel> _categories = const [];

  final _scrollController = ScrollController();
  final _topBarKey = GlobalKey();

  /// Ô tìm kiếm đã ghim chưa, để dải thanh trạng thái đổi màu theo
  final _searchPinned = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    loadFilterCategories().then((categories) {
      if (mounted) setState(() => _categories = categories);
    });
    _scrollController.addListener(_updateSearchPinned);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchPinned.dispose();
    super.dispose();
  }

  void _updateSearchPinned() {
    final topBarHeight = _topBarKey.currentContext?.size?.height;
    if (topBarHeight == null) return;
    _searchPinned.value = _scrollController.offset >= topBarHeight;
  }

  String _distance(double km) => DistanceFormatter.format(
    km,
    AppLocalizations.of(context)!,
    locale: Localizations.localeOf(context).toLanguageTag(),
  );

  /// Sheet Bộ lọc đầy đủ, có thêm nhóm Khoảng cách
  Future<void> _openFilters() async {
    final cubit = context.read<NearbyCubit>();
    final filter = await showListingFilterSheet(
      context,
      filter: cubit.state.filter,
      defaults: NearbyState.defaultFilter,
      radiusOptions: NearbyState.radiusOptions,
    );
    if (filter != null) cubit.applyFilter(filter);
  }

  void _back() => context.canPop() ? context.pop() : context.go('/home');

  Future<void> _pickRadius() async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<NearbyCubit>();
    final radius = await showAppOptionSheet<double>(
      context,
      title: l10n.nearbyRadiusTitle,
      icon: AppIcons.nearby,
      selected: cubit.state.filter.radiusKm,
      options: [
        for (final km in NearbyState.radiusOptions)
          AppSheetOption(km, l10n.nearbyRadiusOption(_distance(km))),
      ],
    );
    if (radius != null) cubit.setRadius(radius);
  }

  Future<void> _pickSort(BuildContext anchor) async {
    final cubit = context.read<NearbyCubit>();
    final sort = await showListingSortSheet(
      anchor,
      selected: cubit.state.filter.sort,
      options: NearbyState.sortOptions,
    );
    if (sort != null) cubit.setSort(sort);
  }

  /// Chọn khu vực khác để xem tin quanh đó, hoặc quay về vị trí GPS
  Future<void> _pickArea() async {
    final cubit = context.read<NearbyCubit>();
    final result = await showAreaPicker(context, allowNationwide: false);
    if (result == null || !mounted) return;
    final area = result.area;
    area == null ? cubit.relocate() : cubit.setArea(area);
  }

  /// Mở trang chi tiết; quay lại mà trạng thái lưu tin đã đổi thì cập nhật thẻ
  Future<void> _openDetail(ListingCardItem item) async {
    final id = item.listing.id;
    final favorite = await context.push<bool>(
      '/listings/$id',
      extra: item.listing,
    );
    if (favorite == null || !mounted) return;
    context.read<NearbyCubit>().syncFavorite(id, favorite);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NearbyCubit>();
    final padding = MediaQuery.paddingOf(context);
    // Web desktop: tiêu đề trang là khối trắng ([AppPageHeader]) nên ô địa
    // điểm và hàng lọc cũng nền trắng, không còn dải xanh nối xuống nội dung
    final isDesktop = isDesktopLayout(context);
    final headerColor = isDesktop ? AppColors.surface : AppHeaderPalette.bottom;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          // Thanh trạng thái cùng màu đầu trang, chuyển trắng khi ô tìm
          // kiếm đã ghim để hai phần liền nhau
          ValueListenableBuilder<bool>(
            valueListenable: _searchPinned,
            builder: (context, pinned, _) => AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: padding.top,
              width: double.infinity,
              color: pinned ? AppColors.surface : AppHeaderPalette.top,
            ),
          ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: BlocBuilder<NearbyCubit, NearbyState>(
                builder: (context, state) => AppPullToRefresh.inline(
                  onRefresh: cubit.refresh,
                  builder: (context, refreshIndicator) => AppLoadMoreListener(
                    onLoadMore: cubit.loadMore,
                    child: CustomScrollView(
                      // Dựng sẵn và tải ảnh trước khoảng 1,5 màn hình phía dưới
                      scrollCacheExtent: AppScroll.prefetchCacheExtent,
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(
                          child: NearbyTopBar(
                            key: _topBarKey,
                            onBack: _back,
                            onRelocate: cubit.relocate,
                            isLocating:
                                state.status == NearbyStatus.locating ||
                                state.isRelocating,
                          ),
                        ),
                        SliverPersistentHeader(
                          pinned: true,
                          delegate: AppPinnedHeaderDelegate(
                            height: _searchHeaderHeight,
                            color: headerColor,
                            child: _searchHeader(state),
                          ),
                        ),
                        // Viên loading kéo để làm mới mở ra ngay dưới phần ghim
                        SliverToBoxAdapter(
                          child: ColoredBox(
                            color: headerColor,
                            child: refreshIndicator,
                          ),
                        ),
                        // Mép trên bo cong của phần nội dung trắng; desktop
                        // chỉ cần khoảng cách vì phía trên đã trắng
                        SliverToBoxAdapter(
                          child: isDesktop
                              ? const SizedBox(height: _contentRadius)
                              : ColoredBox(
                                  color: headerColor,
                                  child: Container(
                                    height: _contentRadius,
                                    decoration: const BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(_contentRadius),
                                      ),
                                    ),
                                  ),
                                ),
                        ),
                        ..._content(state),
                        SliverToBoxAdapter(
                          child: SizedBox(height: padding.bottom + 16),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchHeader(NearbyState state) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<NearbyCubit>();
    final origin = state.origin;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
            child: NearbySearchBar(
              locationLabel: origin == null
                  ? (state.status == NearbyStatus.noLocation
                        ? l10n.nearbyChooseArea
                        : null)
                  : origin.label ?? l10n.nearbyCurrentLocation,
              onTap: _pickArea,
            ),
          ),
          const SizedBox(height: 10),
          // Thanh lọc như trang danh mục, thêm chip bán kính và sắp xếp;
          // không có hàng Khu vực vì trang lọc theo vị trí
          ListingChipFilterBar(
            filter: state.filter,
            defaults: NearbyState.defaultFilter,
            category: _categories
                .where((item) => item.id == state.filter.categoryId)
                .firstOrNull,
            onChanged: cubit.applyFilter,
            onFilters: _openFilters,
            onClearAll: cubit.clearFilters,
            showArea: false,
            extraChips: [
              ListingBarChip(
                label: l10n.nearbyRadiusChip(
                  _distance(
                    state.filter.radiusKm ??
                        NearbyState.defaultFilter.radiusKm ??
                        0,
                  ),
                ),
                leading: AppIcons.nearby,
                dropdown: true,
                onTap: (_) => _pickRadius(),
              ),
              ListingBarChip(
                label: state.filter.sort.label(l10n),
                dropdown: true,
                onTap: _pickSort,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Chưa có GPS lẫn khu vực mặc định: nêu lý do, cho chọn khu vực hoặc bật
  /// lại vị trí (mở Cài đặt khi quyền đã bị chặn)
  Widget _noLocation(DeviceLocationError? error) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<NearbyCubit>();
    final blocked =
        cubit.canOpenLocationSettings &&
        error == DeviceLocationError.permissionDeniedForever;
    final reason = error == null
        ? null
        : NearbyLocationNotice.messageFor(error, l10n);
    return FeedbackView(
      icon: AppIcons.locationUnknown,
      title: l10n.nearbyNoLocationTitle,
      message: [?reason, l10n.nearbyNoLocationBody].join('\n'),
      action: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton(
            onPressed: _pickArea,
            child: Text(l10n.nearbyChooseArea),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: blocked ? cubit.openLocationSettings : cubit.relocate,
            child: Text(
              blocked ? l10n.nearbyOpenSettings : l10n.nearbyUseMyLocation,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _content(NearbyState state) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<NearbyCubit>();
    final locationError = state.origin?.locationError;

    final notice = locationError == null
        ? null
        : SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              _sidePadding,
              0,
              _sidePadding,
              14,
            ),
            sliver: SliverToBoxAdapter(
              child: NearbyLocationNotice(
                error: locationError,
                onUseLocation: cubit.relocate,
                onOpenSettings: cubit.openLocationSettings,
                canOpenSettings: cubit.canOpenLocationSettings,
              ),
            ),
          );

    switch (state.status) {
      case NearbyStatus.locating:
      case NearbyStatus.loading:
        return [?notice, const SliverToBoxAdapter(child: NearbySkeleton())];
      case NearbyStatus.failure:
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: AppLoadErrorView(
              title: l10n.nearbyLoadErrorTitle,
              onRetry: cubit.retry,
            ),
          ),
        ];
      case NearbyStatus.noLocation:
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: _noLocation(state.locationError),
          ),
        ];
      case NearbyStatus.ready:
        break;
    }

    if (state.items.isEmpty) {
      final wider = state.widerRadius;
      return [
        ?notice,
        SliverFillRemaining(
          hasScrollBody: false,
          child: FeedbackView(
            icon: AppIcons.nearby,
            title: l10n.nearbyEmptyTitle,
            message: l10n.nearbyEmptyBody,
            action: wider == null
                ? null
                : FilledButton(
                    onPressed: () => cubit.setRadius(wider),
                    child: Text(l10n.nearbyExpandRadius(_distance(wider))),
                  ),
          ),
        ),
      ];
    }

    return [
      ?notice,
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
        sliver: AppListingSliverGrid(
          items: state.items,
          itemBuilder: (_, item) => AppListingCard(
            item: item,
            showDistance: true,
            onTap: () => _openDetail(item),
            onFavoriteTap: () => cubit.toggleFavorite(item),
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: AppLoadMoreFooter(
          isLoading: state.isLoadingMore,
          hasMore: state.hasMore,
          endText: l10n.nearbyEndOfList,
        ),
      ),
    ];
  }
}
