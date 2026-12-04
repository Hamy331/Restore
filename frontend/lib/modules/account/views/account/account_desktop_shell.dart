import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_dimesions.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/modules/auth/bloc/auth/auth_bloc.dart';
import 'package:restore/modules/auth/bloc/auth/auth_context.dart';
import 'package:restore/modules/auth/bloc/auth/auth_event.dart';
import 'package:restore/modules/partner_posters/views/partner_posters/partner_posters_view.dart';
import 'package:restore/modules/partners/views/partner_program/partner_program_view.dart';
import 'package:restore/modules/partners/utils/seller_session.dart';
import 'package:restore/shared/widgets/desktop/desktop_page_title.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';
import 'package:restore/modules/saved_listings/views/saved_listings_view.dart';

import '../my_reviews/my_reviews_view.dart';
import 'widgets/account_menu.dart' show confirmLogout;

const _navigationAnimation = Duration(milliseconds: 180);
const _navigationItemRadius = BorderRadius.all(Radius.circular(4));

/// Đường dẫn thuộc nhóm "Tài khoản" trên web desktop: hiện menu bên trái
/// như trang Tài khoản của Shopee, nội dung trang nằm bên phải.
bool isAccountSectionPath(String path, {String? userId}) {
  const exact = {
    '/account',
    '/profile/edit',
    '/settings',
    '/plans',
    '/insights',
    '/professional',
    PartnerProgramView.path,
    MyReviewsView.path,
    MyReviewsView.ratingsPath,
    MyReviewsView.transactionsPath,
    SavedListingsView.path,
    SavedListingsView.recentPath,
  };
  const prefixes = [
    '/credits',
    '/wanted-alerts',
    '/following',
    '/boost',
    PartnerPostersView.path,
    '/create-listing/drafts',
  ];
  if (exact.contains(path)) return true;
  if (prefixes.any(path.startsWith)) return true;
  return userId != null && path.startsWith('/users/$userId/');
}

class _Item {
  const _Item(this.icon, this.label, this.path, {this.match});
  final IconData icon;
  final String label;
  final String path;

  /// Các đường dẫn khác cũng tô đậm mục này
  final List<String>? match;

  bool selected(String location) =>
      location == path ||
      (path != '/account' && location.startsWith('$path/')) ||
      (match?.any(location.startsWith) ?? false);
}

/// Các mục của menu bên trái, dùng chung cho menu và cho breadcrumb
List<(String, List<_Item>)> _menuGroups(
  BuildContext context, {
  required bool includePosters,
}) {
  final l = AppLocalizations.of(context)!;
  final vi = Localizations.localeOf(context).languageCode == 'vi';
  String t(String vn, String en) => vi ? vn : en;
  return [
    (
      t('Bán hàng', 'Selling'),
      [
        _Item(
          AppIcons.saveDraft,
          t('Tin nháp', 'Drafts'),
          '/create-listing/drafts',
        ),
        _Item(
          AppIcons.listings,
          l.accTransactions,
          MyReviewsView.transactionsPath,
        ),
      ],
    ),
    (
      t('Quảng bá & Đối tác', 'Promotions & partners'),
      [
        _Item(AppIcons.boost, t('Quảng bá tin', 'Promotions'), '/boost'),
        _Item(AppIcons.stats, t('Thống kê', 'Insights'), '/insights'),
        if (includePosters)
          _Item(AppIcons.posterPromo, l.spTitle, PartnerPostersView.path),
      ],
    ),
    (
      t('Ví & gói', 'Wallet & plan'),
      [
        _Item(AppIcons.coin, l.accCoins, '/credits'),
        _Item(AppIcons.pro, l.accProPlan, '/plans'),
      ],
    ),
    (
      t('Theo dõi & tin đã lưu', 'Following & saved listings'),
      [
        _Item(AppIcons.favorite, l.savedListings, SavedListingsView.path),
        _Item(AppIcons.following, l.homeQuickFollowing, '/following'),
        _Item(
          AppIcons.clock,
          l.accRecentlyViewed,
          SavedListingsView.recentPath,
        ),
        _Item(AppIcons.wantedAlert, l.homeQuickWanted, '/wanted-alerts'),
      ],
    ),
  ];
}

/// Các mục cha của trang con đang mở, VD `/credits/topup` →
/// `Tài khoản / Ví xu`. Trang gốc của menu hoặc trang không thuộc mục nào
/// thì rỗng (không có breadcrumb).
List<BreadcrumbItem> _breadcrumbParents(BuildContext context, String location) {
  _Item? best;
  for (final (_, items) in _menuGroups(context, includePosters: true)) {
    for (final item in items) {
      final inside =
          item.path != '/account' && location.startsWith('${item.path}/');
      if (inside && (best == null || item.path.length > best.path.length)) {
        best = item;
      }
    }
  }
  if (best == null) return const [];
  return [
    BreadcrumbItem(AppLocalizations.of(context)!.accountTitle, '/account'),
    BreadcrumbItem(best.label, best.path),
  ];
}

/// Khung trang nhóm Tài khoản trên desktop: menu trái + nội dung bên phải
/// trên cùng nền trắng, với viền mảnh quanh phần nội dung.
class AccountDesktopShell extends StatelessWidget {
  const AccountDesktopShell({
    super.key,
    required this.location,
    required this.child,
    required this.expandedGroups,
  });

  final String location;
  final Widget child;
  final ValueNotifier<Map<int, bool>> expandedGroups;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surface,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimesions.desktopContentWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 240,
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(
                      context,
                    ).copyWith(scrollbars: false),
                    child: SingleChildScrollView(
                      primary: false,
                      child: DesktopAccountNavigation(
                        location: location,
                        expandedGroups: expandedGroups,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: desktopContentRadius,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: ClipRRect(
                      borderRadius: desktopContentRadius,
                      // Trang con nhận breadcrumb để tự thay nút quay lại
                      child: DesktopBreadcrumbScope(
                        parents: _breadcrumbParents(context, location),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Danh sách điều hướng dùng chung cho sidebar và menu avatar.
class DesktopAccountNavigation extends StatelessWidget {
  const DesktopAccountNavigation({
    super.key,
    required this.location,
    required this.expandedGroups,
  });

  final String location;
  final ValueNotifier<Map<int, bool>> expandedGroups;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final user = context.watchUser();
    final auth = context.read<AuthBloc>();
    return ValueListenableBuilder(
      valueListenable: SellerSession.isPartner,
      builder: (context, isPartner, _) {
        final groups = _menuGroups(
          context,
          includePosters: isPartner && SellerSession.isForUser(user?.id),
        );
        Widget tile(_Item item) => _MenuTile(
          icon: item.icon,
          label: item.label,
          selected: item.selected(location),
          onTap: () => context.go(item.path),
        );

        return ValueListenableBuilder(
          valueListenable: expandedGroups,
          builder: (context, preferences, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              tile(
                _Item(
                  AppIcons.user,
                  l.myAccount,
                  '/account',
                  match: const ['/profile/edit'],
                ),
              ),
              tile(
                _Item(
                  AppIcons.star,
                  l.reviews,
                  MyReviewsView.path,
                  match: const [MyReviewsView.ratingsPath],
                ),
              ),
              for (final (index, (title, items)) in groups.indexed) ...[
                if (index == groups.length - 1)
                  const Divider(height: 20, color: AppColors.border),
                _NavigationGroup(
                  title: title,
                  active: items.any((item) => item.selected(location)),
                  expanded: preferences[index] ?? true,
                  onToggle: (open) => expandedGroups.value = {
                    ...expandedGroups.value,
                    index: open,
                  },
                  children: [for (final item in items) tile(item)],
                ),
              ],
              tile(
                _Item(
                  AppIcons.shield,
                  l.partnerProgramTitle,
                  PartnerProgramView.path,
                  match: const ['/professional'],
                ),
              ),
              const Divider(height: 16, color: AppColors.border),
              tile(_Item(AppIcons.settings, l.settingsPageTitle, '/settings')),
              _MenuTile(
                icon: AppIcons.logout,
                label: l.accLogout,
                danger: true,
                onTap: () async {
                  if (await confirmLogout(context) && !auth.isClosed) {
                    auth.add(LoggedOut());
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NavigationGroup extends StatelessWidget {
  const _NavigationGroup({
    required this.title,
    required this.active,
    required this.expanded,
    required this.onToggle,
    required this.children,
  });

  final String title;
  final bool active;
  final bool expanded;
  final ValueChanged<bool> onToggle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _MenuTile(
          label: title,
          selected: active && !expanded,
          expanded: expanded,
          onTap: () => onToggle(!expanded),
        ),
        ExcludeFocus(
          excluding: !expanded,
          child: IgnorePointer(
            ignoring: !expanded,
            child: AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : _navigationAnimation,
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => SizeTransition(
                sizeFactor: animation,
                alignment: Alignment.topCenter,
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: expanded
                  ? Padding(
                      padding: const EdgeInsetsDirectional.only(start: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: children,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    ),
  );
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.danger = false,
    this.expanded,
  });

  final IconData? icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final bool danger;
  final bool? expanded;

  @override
  Widget build(BuildContext context) {
    final color = danger
        ? AppColors.error
        : selected
        ? AppColors.actionPrimary
        : AppColors.textPrimary;
    return Semantics(
      selected: selected,
      expanded: expanded,
      child: MenuItemButton(
        closeOnActivate: false,
        overflowAxis: Axis.vertical,
        onPressed: () {
          if (expanded == null) MenuController.maybeOf(context)?.close();
          onTap();
        },
        style: MenuItemButton.styleFrom(
          backgroundColor: selected ? AppColors.actionSoft : Colors.transparent,
          foregroundColor: color,
          padding: EdgeInsets.symmetric(
            horizontal: expanded == null ? 10 : 4,
            vertical: 8,
          ),
          minimumSize: Size(0, expanded == null ? 40 : 34),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.standard,
          shape: const RoundedRectangleBorder(
            borderRadius: _navigationItemRadius,
          ),
          textStyle: TextStyle(
            fontSize: expanded == null ? 14 : 13,
            fontWeight: selected || expanded != null
                ? FontWeight.w600
                : FontWeight.w400,
          ),
        ),
        leadingIcon: icon == null
            ? null
            : Icon(
                icon,
                size: 16,
                color: danger || selected ? color : AppColors.textSecondary,
              ),
        trailingIcon: expanded == null
            ? null
            : AnimatedRotation(
                turns: expanded! ? 0.5 : 0,
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : _navigationAnimation,
                curve: Curves.easeOutCubic,
                child: const Icon(
                  AppIcons.chevronDown,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
              ),
        child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}
