import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/features/content/views/community_content_view.dart';
import 'package:restore/features/saved_listings/views/saved_listings_view.dart';
import 'package:restore/features/wanted_alert/views/wanted_alerts/wanted_alerts_view.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../auth/bloc/auth/auth_bloc.dart';
import '../../../../auth/bloc/auth/auth_event.dart';
import '../../../../credits/views/credit_wallet/credit_wallet_view.dart';
import '../../../../partners/views/partners_directory/partners_directory_view.dart';
import '../../../../plans/views/plans/plans_view.dart';
import '../../../../policies/views/policies_view.dart';
import '../../../widgets/settings_group.dart';
import '../../my_reviews/my_reviews_view.dart';
import '../../settings/settings_view.dart';

/// Ngăn kéo menu bên phải của tab Tài khoản: các nhóm có tiêu đề, cài đặt
/// (Thông báo, Ngôn ngữ) nằm thẳng trong menu.
///
/// [onEditProfile] mở trang Chỉnh sửa hồ sơ (cần cubit hồ sơ của tab Tài khoản).
void showAccountMenu(BuildContext context, {VoidCallback? onEditProfile}) {
  final l = AppLocalizations.of(context)!;
  showGeneralDialog<void>(
    context: context,
    barrierLabel: l.accCloseMenu,
    barrierDismissible: true,
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (dialogContext, _, _) {
      void close() => Navigator.of(dialogContext).pop();
      void open(String path) {
        close();
        context.push(path);
      }

      SettingsTile item(
        IconData icon,
        String title,
        String path, {
        String? subtitle,
        String? value,
      }) => SettingsTile(
        icon: icon,
        title: title,
        subtitle: subtitle,
        value: value,
        onTap: () => open(path),
      );

      // Máy nhỏ (dưới 400) cho menu rộng hơn để chữ ít bị xuống dòng
      final screen = MediaQuery.sizeOf(context).width;
      final width = screen * (screen < 400 ? .86 : .75);
      return Align(
        alignment: Alignment.centerRight,
        child: Material(
          color: AppColors.background,
          child: SizedBox(
            width: width > 360 ? 360 : width,
            height: double.infinity,
            child: SafeArea(
              // Cuộn thường (không lười) để mọi dòng luôn được dựng
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 20, 14, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SettingsGroup(
                      title: l.accGroupAccount,
                      tiles: [
                        if (onEditProfile != null)
                          SettingsTile(
                            tileKey: const ValueKey('menu-edit-profile'),
                            icon: AppIcons.edit,
                            title: l.accEditTitle,
                            subtitle: l.accEditProfileHint,
                            onTap: () {
                              close();
                              onEditProfile();
                            },
                          ),
                        item(AppIcons.coin, l.accCoins, CreditWalletView.path),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SettingsGroup(
                      title: l.accGroupSaved,
                      tiles: [
                        item(
                          AppIcons.favorite,
                          l.accSaved,
                          SavedListingsView.path,
                        ),
                        // Tìm kiếm đã lưu = các thông báo "Báo khi có hàng"
                        item(
                          AppIcons.search,
                          l.accSavedSearches,
                          WantedAlertsView.path,
                        ),
                        item(
                          AppIcons.clock,
                          l.accRecentlyViewed,
                          SavedListingsView.recentPath,
                        ),
                        item(AppIcons.star, l.accMyReviews, MyReviewsView.path),
                        item(
                          AppIcons.star,
                          l.accReceivedRatings,
                          MyReviewsView.ratingsPath,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SettingsGroup(
                      title: l.accGroupPlan,
                      tiles: [
                        item(AppIcons.pro, l.accProPlan, PlansView.path),
                        item(
                          AppIcons.listings,
                          l.accTransactions,
                          MyReviewsView.transactionsPath,
                        ),
                        item(
                          AppIcons.shield,
                          l.partnersTitle,
                          PartnersDirectoryView.path,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SettingsGroup(
                      title: l.settingsPageTitle,
                      tiles: [
                        item(
                          AppIcons.notification,
                          l.settingsNotifications,
                          SettingsView.notificationsPath,
                        ),
                        item(
                          AppIcons.globe,
                          l.accLanguage,
                          SettingsView.languagePath,
                          value: l.settingsLanguageCurrent,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SettingsGroup(
                      title: l.accGroupSupport,
                      tiles: [
                        item(
                          AppIcons.help,
                          l.accHelp,
                          CommunityContentView.path,
                        ),
                        item(AppIcons.shield, l.accPolicies, PoliciesView.path),
                        // Mở Trung tâm trợ giúp với form gửi yêu cầu bật sẵn
                        item(
                          AppIcons.chat,
                          l.accFeedback,
                          CommunityContentView.newRequestPath,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SettingsGroup(
                      tiles: [
                        SettingsTile(
                          icon: AppIcons.logout,
                          title: l.accLogout,
                          danger: true,
                          onTap: () async {
                            close();
                            if (await confirmLogout(context) &&
                                context.mounted) {
                              context.read<AuthBloc>().add(LoggedOut());
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (_, animation, _, child) => SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
      child: child,
    ),
  );
}

/// Hỏi lại trước khi đăng xuất (menu Tài khoản, menu trái trên desktop)
Future<bool> confirmLogout(BuildContext context) async {
  final l = AppLocalizations.of(context)!;
  return await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          content: Text(l.accLogoutConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(l.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: Text(l.accLogout),
            ),
          ],
        ),
      ) ==
      true;
}
