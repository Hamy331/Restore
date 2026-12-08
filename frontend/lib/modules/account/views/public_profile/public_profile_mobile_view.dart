import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_dimesions.dart';
import 'package:restore/core/routes/profile_path.dart';
import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/modules/auth/bloc/auth/auth_context.dart';
import 'package:restore/modules/chat/repositories/chat_repository.dart';
import 'package:restore/modules/content/views/report_user_sheet.dart';
import 'package:restore/modules/feeds/bloc/feeds/feeds_cubit.dart';
import 'package:restore/modules/feeds/widgets/feed_post_list.dart';
import 'package:restore/modules/partners/widgets/partner_info_sheet.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';

import '../../bloc/public_profile/public_profile_cubit.dart';
import '../../bloc/public_profile/public_profile_state.dart';
import '../../models/profile_models.dart';
import '../../widgets/profile_posts.dart';
import '../reviews/seller_reviews_view.dart';
import 'partner_poster_strip.dart';
import 'seller_listings.dart';
import 'seller_profile_summary.dart';

/// Trang hồ sơ của người khác: đầu trang (bìa + thẻ hồ sơ), poster của Đối
/// tác rồi hai tab Tin đăng / Bài viết ghim khi cuộn. Đánh giá, giới thiệu,
/// liên hệ nằm ở trang riêng ([SellerReviewsView]).
class PublicProfileMobileView extends StatefulWidget {
  const PublicProfileMobileView({super.key});
  @override
  State<PublicProfileMobileView> createState() =>
      _PublicProfileMobileViewState();
}

class _PublicProfileMobileViewState extends State<PublicProfileMobileView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);
  bool _chatBusy = false;

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _notice(String text) => TSnackBarHelper.showNotice(context, text);

  Future<void> _chat(ProfileData profile) async {
    if (_chatBusy) return;
    setState(() => _chatBusy = true);
    try {
      final id = await ApiChatRepository().startConversation(profile.id);
      if (mounted) await context.push('/messages/$id');
    } catch (_) {
      if (mounted) _notice(AppLocalizations.of(context)!.productActionFailed);
    } finally {
      if (mounted) setState(() => _chatBusy = false);
    }
  }

  /// Sao chép liên kết trang cá nhân (web: kèm tên miền đang chạy)
  Future<void> _share(ProfileData p) async {
    final l = AppLocalizations.of(context)!;
    final path = profilePath(id: p.id, username: p.username);
    final base = Uri.base;
    final url = base.scheme == 'http' || base.scheme == 'https'
        ? '${base.origin}$path'
        : path;
    await Clipboard.setData(ClipboardData(text: url));
    if (mounted) _notice(l.profProfileLinkCopied);
  }

  /// Sheet giải thích các nhãn người bán, kèm cam kết của Đối tác này
  void _badges(ProfileData p) => showPartnerInfoSheet(
    context,
    name: storefrontName(p),
    policy: p.storefront.isPartner ? p.storefront.partnerPolicy : null,
    partnerSince: p.storefront.partnerSince,
  );

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return BlocConsumer<PublicProfileCubit, PublicProfileState>(
      listenWhen: (_, s) => s.actionFailed,
      listener: (_, _) => _notice(l.feedActionError),
      builder: (context, state) {
        final p = state.profile;
        // Desktop: cùng bố cục với điện thoại nhưng rộng hơn; Nhắn tin nằm
        // trong thẻ hồ sơ thay cho thanh nút dưới đáy
        final wide = isDesktopLayout(context);
        // Điện thoại: ảnh bìa lên tận mép trên, nút quay lại nổi trên bìa thay
        // cho thanh tiêu đề
        final coverHeader = p != null && !wide;
        final contact = p != null && context.currentUser?.id != p.id;
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: coverHeader
              ? null
              : AppBar(
                  backgroundColor: Colors.white,
                  surfaceTintColor: Colors.transparent,
                  centerTitle: true,
                  leading: BackButton(onPressed: _close),
                  title: Text(
                    p == null ? '' : storefrontName(p),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
          body: p == null
              ? _LoadState(
                  failed: state.failed,
                  onRetry: context.read<PublicProfileCubit>().load,
                )
              : _body(p, wide: wide, coverHeader: coverHeader),
          bottomNavigationBar: contact && !wide
              ? _ChatBar(onChat: _chatBusy ? null : () => _chat(p))
              : null,
        );
      },
    );
  }

  Widget _body(ProfileData p, {required bool wide, required bool coverHeader}) {
    final own = context.currentUser?.id == p.id;
    final s = p.storefront;
    final summary = SellerProfileSummary(
      profile: p,
      following: p.followsSeller,
      onFollow: own ? null : context.read<PublicProfileCubit>().toggleFollow,
      onChat: wide && !own && !_chatBusy ? () => _chat(p) : null,
      // Bấm số sao mở tab Đánh giá; bấm khung hồ sơ hoặc "trên RoundStore"
      // mở Giới thiệu
      onReviews: () => context.push(SellerReviewsView.location(p.id)),
      onBack: coverHeader ? _close : null,
      onShare: () => _share(p),
      onAbout: () => context.push(
        SellerReviewsView.location(p.id, tab: SellerReviewsTab.about),
      ),
      onBadges: s.isProfessional || s.isPartner ? () => _badges(p) : null,
      onReport: own
          ? null
          : () => reportUser(context, userId: p.id, username: p.username),
    );
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: wide ? AppDimesions.desktopContentWidth : 720),
        child: NestedScrollView(
          headerSliverBuilder: (_, _) => [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  summary,
                  if (s.posters.isNotEmpty)
                    // Desktop: poster rộng tối đa 560px để không chiếm cả màn
                    Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: wide ? 560 : double.infinity,
                        ),
                        child: PartnerPosterStrip(posters: s.posters),
                      ),
                    ),
                ],
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _TabsHeader(
                _tabBar(s),
                // Không có thanh tiêu đề: tab ghim chừa chỗ cho thanh trạng thái
                top: coverHeader ? MediaQuery.paddingOf(context).top : 0,
              ),
            ),
          ],
          body: _tabViews(p),
        ),
      ),
    );
  }

  TabBar _tabBar(SellerStorefront s) {
    final l = AppLocalizations.of(context)!;
    return TabBar(
      controller: _tabs,
      indicatorSize: TabBarIndicatorSize.tab,
      indicatorColor: storefrontOrange,
      labelColor: storefrontOrange,
      unselectedLabelColor: Colors.black87,
      tabs: [
        Tab(text: l.accListings),
        Tab(text: s.isProfessional ? l.feedsTitle : l.accActivity),
      ],
    );
  }

  Widget _tabViews(ProfileData p) {
    final cubit = context.read<PublicProfileCubit>();
    final posts = context.read<FeedsCubit>();
    return TabBarView(
      controller: _tabs,
      children: [
        SellerListings(
          userId: p.id,
          grid: true,
          searchable: true,
          activeCount: p.storefront.listings,
          soldCount: p.storefront.sold,
          refresh: () async {
            await Future.wait([cubit.load(), posts.load()]);
          },
          summary: const SizedBox.shrink(),
        ),
        RefreshIndicator(
          onRefresh: posts.load,
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) => feedScrollListener(posts, n),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [ProfilePostsSliver(cubit: posts)],
            ),
          ),
        ),
      ],
    );
  }
}

/// Đang tải hồ sơ, hoặc không tìm thấy người dùng kèm nút Thử lại
class _LoadState extends StatelessWidget {
  const _LoadState({required this.failed, required this.onRetry});
  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Center(
      child: failed
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l.accUserNotFound),
                TextButton(onPressed: onRetry, child: Text(l.retry)),
              ],
            )
          : const CircularProgressIndicator(),
    );
  }
}

/// Thanh Nhắn tin dưới đáy (điện thoại, hồ sơ của người khác)
class _ChatBar extends StatelessWidget {
  const _ChatBar({required this.onChat});
  final VoidCallback? onChat;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xffeeeeee))),
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.black87,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                onPressed: onChat,
                icon: const Icon(Icons.chat_bubble_outline, size: 18),
                label: Text(AppLocalizations.of(context)!.productChat),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Thanh tab ghim dưới đầu trang hồ sơ khi cuộn
class _TabsHeader extends SliverPersistentHeaderDelegate {
  _TabsHeader(this.bar, {this.top = 0});
  final TabBar bar;

  /// Khoảng trống phía trên (thanh trạng thái) khi trang không có AppBar
  final double top;

  @override
  double get minExtent => bar.preferredSize.height + 1 + top;

  @override
  double get maxExtent => minExtent;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      ColoredBox(
        color: Colors.white,
        child: Column(
          children: [
            SizedBox(height: top),
            bar,
            const Divider(height: 1, color: Color(0xffeeeeee)),
          ],
        ),
      );

  @override
  bool shouldRebuild(_TabsHeader old) => old.bar != bar || old.top != top;
}
