import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/l10n/app_localizations.dart';

import '../../bloc/public_profile/public_profile_cubit.dart';
import '../../bloc/public_profile/public_profile_state.dart';
import '../../models/profile_models.dart';
import '../../repositories/profile_repository.dart';
import '../public_profile/profile_about.dart';
import '../public_profile/profile_reviews.dart';
import '../public_profile/seller_profile_summary.dart';
import 'widgets/profile_summary_card.dart';

/// Trang đánh giá của một người bán (`/users/:id/reviews`, và "Đánh giá của
/// tôi" ở tài khoản): thẻ hồ sơ, rồi các tab Đánh giá / Giới thiệu. Điện
/// thoại và desktop dùng chung bố cục, desktop giới hạn bề ngang ở giữa trang.
class SellerReviewsView extends StatelessWidget {
  const SellerReviewsView({
    super.key,
    required this.userId,
    this.tab = SellerReviewsTab.reviews,
    this.repository,
  });

  final String userId;

  /// Tab mở sẵn
  final SellerReviewsTab tab;
  final ProfileRepository? repository;

  static const path = 'reviews';

  /// Đường dẫn trang đánh giá của [userId], mở sẵn tab [tab]
  static String location(
    String userId, {
    SellerReviewsTab tab = SellerReviewsTab.reviews,
  }) =>
      '/users/$userId/reviews'
      '${tab == SellerReviewsTab.reviews ? '' : '?tab=${tab.name}'}';

  /// Đọc tab từ `?tab=` của đường dẫn
  static SellerReviewsTab tabOf(String? name) =>
      SellerReviewsTab.values.firstWhere(
        (t) => t.name == name,
        orElse: () => SellerReviewsTab.reviews,
      );

  @override
  Widget build(BuildContext context) => BlocProvider(
    key: ValueKey(userId),
    create: (_) =>
        PublicProfileCubit(repository ?? ApiProfileRepository(), userId)
          ..load(),
    child: _SellerReviewsPage(tab: tab),
  );
}

/// Các tab của trang đánh giá, theo thứ tự hiển thị
enum SellerReviewsTab { reviews, about }

class _SellerReviewsPage extends StatelessWidget {
  const _SellerReviewsPage({required this.tab});
  final SellerReviewsTab tab;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return BlocBuilder<PublicProfileCubit, PublicProfileState>(
      buildWhen: (a, b) => a.profile != b.profile || a.failed != b.failed,
      builder: (context, state) {
        final p = state.profile;
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            leading: IconButton(
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              icon: const Icon(Icons.close),
              onPressed: () =>
                  context.canPop() ? context.pop() : context.go('/account'),
            ),
            centerTitle: true,
            title: Text(l.reviews),
          ),
          body: p == null
              ? Center(
                  child: state.failed
                      ? TextButton(
                          onPressed: context.read<PublicProfileCubit>().load,
                          child: Text(l.retry),
                        )
                      : const CircularProgressIndicator(),
                )
              : _ReviewsBody(profile: p, initial: tab),
        );
      },
    );
  }
}

class _ReviewsBody extends StatefulWidget {
  const _ReviewsBody({required this.profile, required this.initial});
  final ProfileData profile;
  final SellerReviewsTab initial;

  @override
  State<_ReviewsBody> createState() => _ReviewsBodyState();
}

class _ReviewsBodyState extends State<_ReviewsBody>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(
    length: 2,
    initialIndex: widget.initial.index,
    vsync: this,
  );

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!, p = widget.profile;
    final tabBar = TabBar(
      controller: _tabs,
      indicatorSize: TabBarIndicatorSize.tab,
      indicatorColor: storefrontOrange,
      labelColor: storefrontOrange,
      unselectedLabelColor: Colors.black87,
      labelStyle: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
      unselectedLabelStyle: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
      tabs: [
        Tab(text: l.reviews),
        Tab(text: l.profAbout),
      ],
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: NestedScrollView(
          headerSliverBuilder: (_, _) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: ProfileSummaryCard(
                      key: const ValueKey('reviews-summary-card'),
                      profile: p,
                    ),
                  ),
                ),
              ),
            ),
            SliverPersistentHeader(pinned: true, delegate: _TabsHeader(tabBar)),
          ],
          body: TabBarView(
            controller: _tabs,
            children: [
              ProfileReviews(profile: p),
              ProfileAbout(
                profile: p,
                followerCount: p.followerCount,
                onFollowers: () =>
                    context.push('/users/${p.id}/follows?tab=followers'),
                onFollowing: () =>
                    context.push('/users/${p.id}/follows?tab=following'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabsHeader extends SliverPersistentHeaderDelegate {
  _TabsHeader(this.bar);
  final TabBar bar;

  @override
  double get minExtent => bar.preferredSize.height + 1;

  @override
  double get maxExtent => minExtent;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      ColoredBox(
        color: Colors.white,
        child: Column(
          children: [
            bar,
            const Divider(height: 1, color: Color(0xffeeeeee)),
          ],
        ),
      );

  @override
  bool shouldRebuild(_TabsHeader old) => old.bar != bar;
}
