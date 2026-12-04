import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/data/models/category_model.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/app_category_circle.dart';
import 'package:restore/shared/widgets/app_category_icon.dart';

/// Hàng danh mục cuộn ngang: icon trong vòng tròn kem, tên bên dưới
/// [onLikesTap] khác null thì thêm ô Yêu thích (icon trái tim, mở tin đã lưu) đứng đầu.
class HomeCategoryStrip extends StatelessWidget {
  final List<CategoryModel> categories;
  final ValueChanged<CategoryModel> onTap;
  final VoidCallback? onLikesTap;

  const HomeCategoryStrip({
    super.key,
    required this.categories,
    required this.onTap,
    this.onLikesTap,
  });

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();
    final likes = onLikesTap;
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: categories.length + (likes == null ? 0 : 1),
        separatorBuilder: (_, _) => const SizedBox(width: 4),
        itemBuilder: (context, index) {
          if (likes != null && index == 0) {
            return _StripItem(
              label: AppLocalizations.of(context)!.homeLikesTitle,
              onTap: likes,
              icon: const Icon(
                AppIcons.favorite,
                size: 28,
                color: AppColors.error,
              ),
            );
          }
          final category = categories[index - (likes == null ? 0 : 1)];
          return _StripItem(
            label: category.name.of(context),
            onTap: () => onTap(category),
            icon: AppCategoryIcon(
              iconKey: category.iconKey,
              size: 34,
              fallbackSize: 24,
            ),
          );
        },
      ),
    );
  }
}

class _StripItem extends StatelessWidget {
  final String label;
  final Widget icon;
  final VoidCallback onTap;

  const _StripItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 72,
          child: Column(
            children: [
              const SizedBox(height: 4),
              // Dùng chung với hàng danh mục web desktop
              AppCategoryCircle(size: 52, fallback: icon),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11.5,
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
