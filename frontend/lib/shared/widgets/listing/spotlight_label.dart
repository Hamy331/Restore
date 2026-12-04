import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';

/// Nhãn Spotlight dùng chung cho tiêu đề và thẻ tin.
class SpotlightLabel extends StatelessWidget {
  const SpotlightLabel({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final title = AppLocalizations.of(context)!.hotSaleTitle;
    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(AppIcons.hot, size: compact ? 9 : 24, color: AppColors.error),
        SizedBox(width: compact ? 2 : 4),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.error,
              fontSize: compact ? 9 : 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
    if (!compact) return label;
    return Semantics(
      label: title,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
          borderRadius: BorderRadius.circular(4),
        ),
        child: label,
      ),
    );
  }
}
