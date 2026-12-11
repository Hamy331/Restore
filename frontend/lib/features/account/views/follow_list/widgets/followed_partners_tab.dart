import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/routes/profile_path.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/feeds/widgets/feed_shared.dart';
import 'package:restore/features/partners/bloc/followed_partners/followed_partners_cubit.dart';
import 'package:restore/features/partners/bloc/followed_partners/followed_partners_state.dart';
import 'package:restore/features/partners/models/followed_partner.dart';
import 'package:restore/features/partners/repositories/partner_following_repository.dart';
import 'package:restore/features/partners/views/followed_partners/followed_partners_view.dart';
import 'package:restore/features/partners/views/partners_directory/partners_directory_view.dart';
import 'package:restore/features/partners/widgets/followed_partner_tile.dart';
import 'package:restore/features/partners/widgets/followed_partners_empty.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';
import 'package:restore/shared/widgets/loading/app_pull_to_refresh.dart';

/// Tab "Đối tác" ở trang Đang theo dõi (chỉ hồ sơ của mình): các Đối tác
/// đang theo dõi, lối vào trang tin mới của họ.
class FollowedPartnersTab extends StatelessWidget {
  const FollowedPartnersTab({super.key, required this.repository});

  final PartnerFollowingRepository repository;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => FollowedPartnersCubit(repository)..load(),
    child: const _FollowedPartnersList(),
  );
}

class _FollowedPartnersList extends StatelessWidget {
  const _FollowedPartnersList();

  /// Mở trang cá nhân Đối tác; quay lại thì tải lại để khớp trạng thái theo dõi
  Future<void> _openPartner(BuildContext context, FollowedPartner item) async {
    final cubit = context.read<FollowedPartnersCubit>();
    await context.push(
      profilePath(id: item.id, username: item.partner.username),
    );
    await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<FollowedPartnersCubit>();
    return BlocConsumer<FollowedPartnersCubit, FollowedPartnersState>(
      listenWhen: (_, state) => state.actionFailed,
      listener: (context, _) => feedNotice(context, l.feedActionError),
      builder: (context, state) {
        if (state.loading && state.partners.isEmpty) {
          return const Center(child: AppLoadingIndicator());
        }
        if (state.failed) {
          return Center(
            child: TextButton(onPressed: cubit.load, child: Text(l.retry)),
          );
        }
        if (state.partners.isEmpty) {
          return FollowedPartnersEmpty(
            onBrowse: () => context.push(PartnersDirectoryView.path),
          );
        }
        return AppPullToRefresh(
          onRefresh: cubit.load,
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (n.metrics.extentAfter < 300) cubit.load(more: true);
              return false;
            },
            child: ListView.builder(
              itemCount: state.partners.length + (state.hasMore ? 2 : 1),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _FeedEntry(
                    count: state.partners.fold(
                      0,
                      (sum, item) => sum + item.newListingCount,
                    ),
                    onTap: () => context.push(FollowedPartnersView.path),
                  );
                }
                if (index > state.partners.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: AppLoadingIndicator()),
                  );
                }
                final item = state.partners[index - 1];
                return FollowedPartnerTile(
                  key: ValueKey('followed-partner-tile-${item.id}'),
                  partner: item,
                  onTap: () => _openPartner(context, item),
                  onFollowTap: () => cubit.toggleFollow(item),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

/// Thẻ đầu tab: mở trang tin mới của các Đối tác đang theo dõi
class _FeedEntry extends StatelessWidget {
  const _FeedEntry({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Material(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          key: const ValueKey('followed-partners-feed'),
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    AppIcons.sparkle,
                    size: 18,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.followPartnersFeedCta,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        count > 0
                            ? l.followPartnersFeedNew(count)
                            : l.followPartnersLatestHint,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  AppIcons.chevronRight,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
