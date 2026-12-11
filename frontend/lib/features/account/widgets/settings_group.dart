import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import 'profile_header.dart';

/// Một dòng trong trang Cài đặt: icon, tên, mô tả nhỏ, rồi giá trị / mũi tên
/// hoặc công tắc ở cuối.
class SettingsTile {
  const SettingsTile({
    required this.title,
    this.icon,
    this.subtitle,
    this.value,
    this.onTap,
    this.switchValue,
    this.onSwitch,
    this.selected,
    this.tileKey,
    this.danger = false,
  });

  final IconData? icon;
  final String title;
  final String? subtitle;

  /// Chữ nhỏ ở cuối dòng, trước mũi tên (VD "Tiếng Việt")
  final String? value;
  final VoidCallback? onTap;

  /// Có giá trị thì cuối dòng là công tắc thay cho mũi tên
  final bool? switchValue;
  final ValueChanged<bool>? onSwitch;

  /// Dòng trong danh sách chọn một (VD ngôn ngữ): true hiện dấu tích,
  /// false để trống; null là dòng thường (mũi tên)
  final bool? selected;
  final Key? tileKey;

  /// Chữ và icon màu đỏ (VD Đăng xuất)
  final bool danger;
}

/// Nhóm các dòng cài đặt trong một thẻ bo góc, cùng kiểu menu Tài khoản.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({required this.tiles, this.title, super.key});

  final String? title;
  final List<SettingsTile> tiles;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text(
              title!,
              style: const TextStyle(
                fontFamily: profileFontFamily,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: ColoredBox(
            color: AppColors.surface,
            child: Column(
              children: [
                for (var i = 0; i < tiles.length; i++) ...[
                  if (i > 0) const Divider(height: 1, color: AppColors.border),
                  _Tile(tiles[i]),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.tile);
  final SettingsTile tile;

  @override
  Widget build(BuildContext context) {
    final hasSwitch = tile.switchValue != null;
    final onTap = hasSwitch && tile.onSwitch != null
        ? () => tile.onSwitch!(!tile.switchValue!)
        : tile.onTap;
    return InkWell(
      key: tile.tileKey,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 57),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
          child: Row(
            children: [
              if (tile.icon != null) ...[
                Icon(
                  tile.icon,
                  size: 22,
                  color: tile.danger ? AppColors.error : AppColors.textPrimary,
                ),
                const SizedBox(width: 17),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      tile.title,
                      style: TextStyle(
                        fontFamily: profileFontFamily,
                        fontSize: 14,
                        fontWeight: tile.selected == true
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: tile.danger
                            ? AppColors.error
                            : tile.selected == true
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
                    if (tile.subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        tile.subtitle!,
                        style: const TextStyle(
                          fontFamily: profileFontFamily,
                          fontSize: 12,
                          height: 1.35,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (hasSwitch)
                Switch.adaptive(
                  value: tile.switchValue!,
                  onChanged: tile.onSwitch,
                )
              else if (tile.selected != null)
                tile.selected!
                    ? const Icon(
                        AppIcons.check,
                        size: 20,
                        color: AppColors.primary,
                      )
                    : const SizedBox(width: 20)
              else if (tile.onTap != null) ...[
                // Màn hẹp / chữ to: giá trị co lại và cắt "…" thay vì tràn
                if (tile.value != null)
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Text(
                        tile.value!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: profileFontFamily,
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                const Icon(
                  AppIcons.chevronRight,
                  size: 17,
                  color: AppColors.textSecondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Khung chung của các trang Cài đặt: nền xám, nội dung rộng tối đa 600
class SettingsPageBody extends StatelessWidget {
  const SettingsPageBody({required this.children, super.key});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.background,
    child: SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 28),
            children: children,
          ),
        ),
      ),
    ),
  );
}
