import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_scroll.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/routes/profile_path.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/widgets/feedback_view.dart';
import 'package:restore/shared/widgets/app_load_error_view.dart';
import 'package:restore/shared/widgets/listing/app_listing_card.dart';
import 'package:restore/shared/widgets/listing/app_listing_sliver_grid.dart';
import 'package:restore/shared/widgets/loading/app_load_more.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';
import 'package:restore/shared/widgets/loading/app_pull_to_refresh.dart';

import '../../bloc/following_feed/following_feed_cubit.dart';
import '../../bloc/following_feed/following_feed_state.dart';
import '../../models/followed_partner.dart';
import '../../widgets/followed_partners_empty.dart';
import '../../widgets/followed_partners_strip.dart';
import '../../widgets/partner_section_header.dart';
import '../partners_directory/partners_directory_view.dart';

class FollowedPartnersMobileView extends StatelessWidget {
  const FollowedPartnersMobileView({super.key});

  /// Mở trang cá nhân Đối tác; quay lại thì tải lại để khớp trạng thái theo dõi
  Future<void> _openPartner(BuildContext context, FollowedPartner item) async {
    final cubit = context.read<FollowingFeedCubit>();
    await context.push(
      profilePath(id: item.id, username: item.partner.username),
    );
    await cubit.load(showLoading: false);
  }

  Future<void> _openListing(BuildContext context, ListingCardItem item) async {
    final cubit = context.read<FollowingFeedCubit>();
    final id = item.listing.id;
    final favorite = await context.push<bool>(
      '/listings/$id',
      extra: item.listing,
    );
    if (favorite != null) cubit.syncFavorite(id, favorite);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<FollowingFeedCubit>();
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(l.followPartnersFeedTitle),
      ),
      body: BlocBuilder<FollowingFeedCubit, FollowingFeedState>(
        builder: (context, state) {
          switch (state.status) {
            case FollowingFeedStatus.loading:
              return const Center(child: AppLoadingIndicator());
            case FollowingFeedStatus.failure:
              return AppLoadErrorView(
                title: l.followPartnersLoadError,
                onRetry: cubit.load,
              );
            case FollowingFeedStatus.ready:
              break;
          }
          if (state.partners.isEmpty) {
            return FollowedPartnersEmpty(
              onBrowse: () => context.push(PartnersDirectoryView.path),
            );
          }
          return AppPullToRefresh(
            onRefresh: () => cubit.load(showLoading: false),
            child: AppLoadMoreListener(
              onLoadMore: cubit.loadMore,
              child: CustomScrollView(
                // Dựng sẵn và tải ảnh trước khoảng 1,5 màn hình phía dưới
                scrollCacheExtent: AppScroll.prefetchCacheExtent,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: PartnerSectionHeader(
                      title: l.followPartnersCount(state.partnerTotal),
                      subtitle: l.followPartnersStripHint,
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 8)),
                  SliverToBoxAdapter(
                    child: FollowedPartnersStrip(
                      partners: state.partners,
                      onPartnerTap: (item) => _openPartner(context, item),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 18)),
                  SliverToBoxAdapter(
                    child: PartnerSectionHeader(
                      title: l.followPartnersLatest,
                      subtitle: l.followPartnersLatestHint,
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),
                  if (state.listings.isEmpty)
                    SliverToBoxAdapter(
                      child: FeedbackView(
                        icon: AppIcons.searchEmpty,
                        title: l.followPartnersListingsEmpty,
                        message: l.followPartnersListingsEmptyHint,
                      ),
                    )
                  else ...[
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: AppListingSliverGrid(
                        items: state.listings,
                        itemBuilder: (_, item) => AppListingCard(
                          item: item,
                          onTap: () => _openListing(context, item),
                          onFavoriteTap: () => cubit.toggleFavorite(item),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: AppLoadMoreFooter(
                        isLoading: state.isLoadingMore,
                        hasMore: state.hasMore,
                        endText: l.followPartnersEnd,
                      ),
                    ),
                  ],
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: MediaQuery.paddingOf(context).bottom + 16,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
