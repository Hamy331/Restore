import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:restore/core/routes/profile_path.dart';
import 'package:flutter/material.dart';
import 'package:restore/shared/widgets/desktop/desktop_page_title.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/modules/account/views/my_reviews/my_reviews_view.dart';
import 'package:restore/modules/auth/bloc/auth/auth_bloc.dart';
import 'package:restore/modules/auth/bloc/auth/auth_event.dart';
import 'package:restore/modules/professional/widgets/professional_status_card.dart';
import 'package:restore/modules/professional/views/professional/professional_view.dart';

import '../../../feeds/bloc/feeds/feeds_cubit.dart';
import '../../../feeds/repositories/feeds_repository.dart';
import '../../bloc/account_listings/account_listings_cubit.dart';
import '../../bloc/account_listings/account_listings_state.dart';
import '../../bloc/user_profile/user_profile_cubit.dart';
import '../../bloc/user_profile/user_profile_state.dart';
import '../../models/account_listing.dart';
import '../../models/profile_models.dart';
import '../../widgets/profile_header.dart';
import '../../widgets/profile_posts.dart';
import '../edit_profile/edit_profile_view.dart';
import 'widgets/account_listings.dart';
import 'widgets/my_account_header.dart';

enum _Section { listings, posts }

/// Trang "Hồ sơ của tôi" trên web desktop, nằm bên phải menu Tài khoản
/// (AccountDesktopShell): thông tin hồ sơ, tin đăng và bài viết.
class AccountDesktopView extends StatefulWidget {
  const AccountDesktopView({super.key});

  @override
  State<AccountDesktopView> createState() => _AccountDesktopViewState();
}

class _AccountDesktopViewState extends State<AccountDesktopView> {
  _Section _section = _Section.listings;
  FeedsCubit? _posts;

  /// Trang đang xem của từng tab tin (danh sách chia trang thay vì cuộn dài)
  final Map<AccountListingStatus, int> _pages = {};
  final _tabsKey = GlobalKey();

  int _pageOf(AccountListingsState state) {
    final count = _pageCount(state);
    return (_pages[state.selected] ?? 1).clamp(1, count < 1 ? 1 : count);
  }

  int _pageCount(AccountListingsState state) =>
      (state.count(state.selected) / accountListingsPageSize).ceil();

  /// Sang trang [page]: tải thêm từ máy chủ tới khi đủ tin cho trang đó,
  /// rồi cuộn lên đầu danh sách
  Future<void> _goToPage(int page) async {
    final cubit = context.read<AccountListingsCubit>();
    final status = cubit.state.selected;
    setState(() => _pages[status] = page);
    final tabs = _tabsKey.currentContext;
    if (tabs != null) {
      Scrollable.ensureVisible(
        tabs,
        duration: const Duration(milliseconds: 200),
      );
    }
    final need = page * accountListingsPageSize;
    while (mounted &&
        cubit.state.selected == status &&
        cubit.state.displayed.length < need &&
        (cubit.state.tabs[status]?.hasMore ?? false)) {
      final before = cubit.state.displayed.length;
      await cubit.loadMore();
      // Lỗi mạng hoặc không có gì thêm: dừng, trang hiện phần đã có
      if (cubit.state.displayed.length == before) break;
    }
  }

  @override
  void dispose() {
    _posts?.close();
    super.dispose();
  }

  void _showSection(_Section value) {
    final profile = context.read<UserProfileCubit>().state.profile;
    if (value == _Section.posts && _posts == null && profile != null) {
      _posts =
          FeedsCubit(
              repository: context.read<FeedsRepository>(),
              authorId: profile.id,
            )
            ..load()
            ..loadMe();
    }
    setState(() => _section = value);
  }

  Future<void> _openFollows(String userId, FollowListKind kind) async {
    await context.push('/users/$userId/follows?tab=${kind.name}&me=1');
    if (mounted) context.read<UserProfileCubit>().load();
  }

  /// Trang sửa hồ sơ dùng chung cubit nên lưu xong hồ sơ cập nhật ngay
  Future<void> _openEditProfile() async {
    final cubit = context.read<UserProfileCubit>();
    if (cubit.state.profile == null) return;
    final saved = await context.push<bool>(EditProfileView.path, extra: cubit);
    if (!mounted || saved != true) return;
    final profile = cubit.state.profile!;
    context.read<AuthBloc>().add(
      ProfileIdentityUpdated(
        id: profile.id,
        fullName: profile.fullName,
        username: profile.username,
        avatarUrl: profile.avatarUrl,
        email: profile.email,
        phone: profile.phone,
      ),
    );
    TSnackBarHelper.showSuccess(
      context,
      message: AppLocalizations.of(context)!.profileSaved,
    );
    _posts?.load();
    _posts?.loadMe(refresh: true);
  }

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical || n.metrics.extentAfter > 400) {
      return false;
    }
    // Tin đăng đã chia trang, chỉ bài viết còn cuộn để tải thêm
    if (_section == _Section.posts) _posts?.loadMore();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final userCubit = context.read<UserProfileCubit>();

    return Material(
      color: AppColors.surface,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: CustomScrollView(
          slivers: [
            // Tiêu đề trang: cùng widget với các mục khác trong menu
            SliverToBoxAdapter(
              // "Xem trang" nằm trên avatar (như điện thoại), nên tiêu đề chỉ
              // còn nút sửa hồ sơ
              child: DesktopPageTitle(
                title: l.myAccount,
                subtitle: l.accDesktopSubtitle,
                trailing: FilledButton.icon(
                  onPressed: _openEditProfile,
                  icon: const Icon(AppIcons.edit, size: 17),
                  label: Text(l.accEditPage),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.actionPrimary,
                    minimumSize: const Size(0, 40),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(28, 22, 28, 0),
              sliver: SliverToBoxAdapter(
                child: BlocBuilder<UserProfileCubit, UserProfileState>(
                  builder: (context, userState) {
                    final profile = userState.profile;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (userState.failed)
                          Center(
                            child: TextButton(
                              onPressed: userCubit.load,
                              child: Text(l.accLoadError),
                            ),
                          )
                        else
                          MyAccountHeader(
                            profile: profile,
                            onViewProfile: profile == null
                                ? null
                                : () => context.push(
                                    profilePath(
                                      id: profile.id,
                                      username: profile.username,
                                    ),
                                  ),
                            onRatingTap: () =>
                                context.push(MyReviewsView.ratingsPath),
                            onFollowingTap: profile == null
                                ? null
                                : () => _openFollows(
                                    profile.id,
                                    FollowListKind.following,
                                  ),
                            onFollowersTap: profile == null
                                ? null
                                : () => _openFollows(
                                    profile.id,
                                    FollowListKind.followers,
                                  ),
                            extraStat:
                                BlocBuilder<
                                  AccountListingsCubit,
                                  AccountListingsState
                                >(
                                  builder: (context, state) => ProfileStat(
                                    value:
                                        '${state.count(AccountListingStatus.visible)}',
                                    label: l.accListings,
                                    onTap: () =>
                                        _showSection(_Section.listings),
                                  ),
                                ),
                          ),
                        const SizedBox(height: 20),
                        if (profile != null)
                          ProfessionalStatusCard(
                            key: const ValueKey('account-professional'),
                            access: profile.professional,
                            onOpen: () async {
                              await context.push(ProfessionalView.path);
                              if (context.mounted) await userCubit.load();
                            },
                          ),
                        Row(
                          children: [
                            _SectionTab(
                              label: l.accListings,
                              selected: _section == _Section.listings,
                              onTap: () => _showSection(_Section.listings),
                            ),
                            _SectionTab(
                              label: l.accPosts,
                              selected: _section == _Section.posts,
                              onTap: profile == null
                                  ? null
                                  : () => _showSection(_Section.posts),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                      ],
                    );
                  },
                ),
              ),
            ),
            if (_section == _Section.listings)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                // Khung đủ rộng mới để nút thao tác cùng hàng với tin
                sliver: SliverLayoutBuilder(
                  builder: (context, box) =>
                      BlocBuilder<AccountListingsCubit, AccountListingsState>(
                        builder: (context, state) {
                          final page = _pageOf(state);
                          return SliverMainAxisGroup(
                            slivers: [
                              ...accountListingSlivers(
                                state,
                                wide: box.crossAxisExtent >= 700,
                                page: page,
                                tabsKey: _tabsKey,
                              ),
                              if (!state.loading)
                                SliverToBoxAdapter(
                                  child: AccountListingsPager(
                                    page: page,
                                    pageCount: _pageCount(state),
                                    onPage: _goToPage,
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                ),
              )
            else if (_posts != null)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: ProfilePostsSliver(cubit: _posts!),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }
}

class _SectionTab extends StatelessWidget {
  const _SectionTab({required this.label, required this.selected, this.onTap});
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.actionPrimary : AppColors.border,
              width: selected ? 2 : 1,
            ),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
      ),
    ),
  );
}
