import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/shared/widgets/glass/app_glass_container.dart';

/// Khung một mục của trang quảng bá: icon, tiêu đề, nội dung
class PromotionSection extends StatelessWidget {
  const PromotionSection({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => AppGlassContainer(
    padding: const EdgeInsets.all(16),
    borderRadius: BorderRadius.circular(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.actionSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: AppColors.actionPrimary),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    ),
  );
}

/// Một ô chọn gói: thời lượng ở trên, giá ở dưới
class PromotionOption {
  const PromotionOption({
    required this.key,
    required this.label,
    required this.price,
    required this.selected,
  });

  final Key key;
  final String label;
  final String price;
  final bool selected;
}

/// Các ô chọn gói xếp ngang, chia đều chiều rộng. [onTap] null: khoá
class PromotionOptionRow extends StatelessWidget {
  const PromotionOptionRow({
    super.key,
    required this.options,
    required this.onTap,
  });

  final List<PromotionOption> options;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (i, option) in options.indexed) ...[
        if (i > 0) const SizedBox(width: 8),
        Expanded(
          child: _OptionBox(
            option: option,
            onTap: onTap == null ? null : () => onTap!(i),
          ),
        ),
      ],
    ],
  );
}

class _OptionBox extends StatelessWidget {
  const _OptionBox({required this.option, required this.onTap});

  final PromotionOption option;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final selected = option.selected;
    return Opacity(
      opacity: onTap == null && !selected ? 0.5 : 1,
      child: Material(
        color: selected ? AppColors.actionSoft : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? AppColors.actionPrimary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          key: option.key,
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            child: Column(
              children: [
                Text(
                  option.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: selected
                        ? AppColors.actionPrimaryDark
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  option.price,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: selected
                        ? AppColors.actionPrimary
                        : AppColors.textSecondary,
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

/// Nhãn nhỏ bo tròn: "Đang chạy", "Lượt tặng"...
class PromotionChip extends StatelessWidget {
  const PromotionChip({
    super.key,
    required this.label,
    this.color = AppColors.success,
    this.background = AppColors.successBg,
  });

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      label,
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
    ),
  );
}

/// Dòng "đang chạy đến ..." màu xanh
class PromotionRunningLine extends StatelessWidget {
  const PromotionRunningLine({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(AppIcons.checkCircle, size: 16, color: AppColors.success),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.success,
          ),
        ),
      ),
    ],
  );
}
