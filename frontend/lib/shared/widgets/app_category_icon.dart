import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';

/// Icon đại diện danh mục: nét mảnh một màu (Lucide) theo `iconKey` của API,
/// để mọi danh mục cùng một phong cách. Khoá lạ dùng icon chung.
class AppCategoryIcon extends StatelessWidget {
  final String? iconKey;
  final double size;

  /// Cỡ icon, mặc định bằng một nửa [size]
  final double? fallbackSize;
  final Color fallbackColor;

  const AppCategoryIcon({
    super.key,
    this.iconKey,
    required this.size,
    this.fallbackSize,
    this.fallbackColor = AppColors.primaryDark,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Center(
        child: Icon(
          AppIcons.forCategory(iconKey),
          size: fallbackSize ?? size / 2,
          color: fallbackColor,
        ),
      ),
    );
  }
}
