import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/theme/app_header_palette.dart';
import 'package:restore/l10n/app_localizations.dart';

import 'app_circle_icon_button.dart';
import 'desktop/desktop_layout.dart';
import 'desktop/desktop_page_title.dart';

/// Tiêu đề chung của các tab mobile. Mỗi tab tự chọn nút hai bên.
class AppTabHeader extends StatelessWidget {
  const AppTabHeader({
    super.key,
    required this.title,
    this.leading,
    this.trailing,
  });

  final String title;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    child: SizedBox(
      height: kToolbarHeight,
      child: NavigationToolbar(
        leading: leading,
        trailing: trailing,
        middle: Semantics(
          header: true,
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Hàng tiêu đề chung của các trang con (Gần bạn, Báo khi có hàng, Shop uy
/// tín...): nút quay lại, tiêu đề đậm kèm một dòng mô tả xám và nút bên
/// phải [trailing] (tuỳ chọn). Không có nền, đặt trong [AppPageHeader] hoặc
/// header kính của trang.
class AppPageTitleRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback onBack;
  final Widget? trailing;

  /// Đặt trên nền đầu trang xanh đậm ([AppPageHeader]): chữ trắng.
  /// Mặc định chữ tối cho nền sáng (header kính, nền trắng).
  final bool onDark;

  /// Luôn hiện nút quay lại trên desktop, kể cả ở trang gốc của menu: dùng
  /// khi trang có nhiều bước và đang ở bước sau bước đầu
  final bool forceBack;

  const AppPageTitleRow({
    super.key,
    required this.title,
    required this.onBack,
    this.subtitle,
    this.trailing,
    this.onDark = false,
    this.forceBack = false,
  });

  @override
  Widget build(BuildContext context) {
    // Web desktop: tiêu đề kiểu trang desktop. Trang gốc của menu không có
    // nút quay lại; trang con hiện breadcrumb (hoặc nút quay lại nếu trang
    // không thuộc menu)
    if (isDesktopLayout(context)) {
      return DesktopPageTitle(
        title: title,
        subtitle: this.subtitle,
        trailing: this.trailing,
        onBack: forceBack || needsBackButton(context) ? onBack : null,
      );
    }
    final l10n = AppLocalizations.of(context)!;
    final subtitle = this.subtitle;
    final trailing = this.trailing;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 16, 0),
      child: Row(
        children: [
          AppCircleIconButton(
            icon: AppIcons.back,
            tooltip: l10n.back,
            onTap: onBack,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 21,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.4,
                    color: onDark
                        ? AppHeaderPalette.foreground
                        : AppColors.textPrimary,
                  ),
                ),
                if (subtitle != null && subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: onDark
                          ? AppHeaderPalette.foregroundMuted
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing],
        ],
      ),
    );
  }
}

/// Đầu trang con nền trắng, chữ tối như các trang con khác (Shop uy tín, Thông
/// báo...). Đặt làm sliver đầu tiên để cuộn đi cùng nội dung.
class AppPageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback onBack;
  final Widget? trailing;

  const AppPageHeader({
    super.key,
    required this.title,
    required this.onBack,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    // Web desktop: khối trắng với tiêu đề trang, không có nền xanh / nút ←
    if (isDesktopLayout(context)) {
      return ColoredBox(
        color: AppColors.surface,
        child: DesktopPageTitle(
          title: title,
          subtitle: subtitle,
          trailing: trailing,
          onBack: needsBackButton(context) ? onBack : null,
        ),
      );
    }
    // Nền trắng: icon thanh trạng thái màu tối
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: AppColors.surface,
        child: Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 8),
          child: AppPageTitleRow(
            title: title,
            subtitle: subtitle,
            onBack: onBack,
            trailing: trailing,
          ),
        ),
      ),
    );
  }
}
