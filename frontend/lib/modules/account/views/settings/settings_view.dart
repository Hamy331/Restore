import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';
import 'package:restore/shared/widgets/desktop/desktop_page_title.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../l10n/app_localizations.dart';
import '../../widgets/settings_group.dart';

/// Trang Cài đặt: danh sách mục nhỏ, mỗi mục mở một trang riêng
/// (Thông báo, Ngôn ngữ ứng dụng).
class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  static const path = '/settings';
  static const notificationsPath = '/settings/notifications';
  static const languagePath = '/settings/language';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: settingsAppBar(context, l.settingsPageTitle, parent: '/account'),
      body: SettingsPageBody(
        children: [
          SettingsGroup(
            title: l.settingsGroupPreferences,
            tiles: [
              SettingsTile(
                tileKey: const ValueKey('settings-notifications'),
                icon: AppIcons.notification,
                title: l.settingsNotifications,
                subtitle: l.settingsNotificationsHint,
                onTap: () => context.push(notificationsPath),
              ),
              SettingsTile(
                tileKey: const ValueKey('settings-language'),
                icon: AppIcons.globe,
                title: l.settingsLanguage,
                value: l.settingsLanguageCurrent,
                onTap: () => context.push(languagePath),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Thanh tiêu đề của các trang Cài đặt (desktop dùng thanh mục của Tài khoản).
///
/// Luôn có nút quay lại: không có trang phía dưới (mở thẳng bằng link, vừa
/// đăng nhập xong) thì về [parent]. Trang Cài đặt gốc trên desktop đã có menu
/// trái nên không cần nút.
PreferredSizeWidget settingsAppBar(
  BuildContext context,
  String title, {
  String parent = SettingsView.path,
}) {
  final router = GoRouter.maybeOf(context);
  void back() {
    if (router == null) {
      Navigator.maybePop(context);
    } else if (router.canPop()) {
      router.pop();
    } else {
      router.go(parent);
    }
  }

  if (isDesktopLayout(context)) {
    return DesktopSectionBar(
      title: title,
      onBack: router?.state.uri.path == SettingsView.path ? null : back,
    );
  }
  return AppBar(
    title: Text(title),
    backgroundColor: AppColors.background,
    surfaceTintColor: Colors.transparent,
    leading: IconButton(
      key: const ValueKey('settings-back'),
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      icon: const Icon(AppIcons.back, color: AppColors.textPrimary),
      onPressed: back,
    ),
  );
}
