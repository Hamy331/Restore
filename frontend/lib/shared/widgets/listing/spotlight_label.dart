import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';

/// Nhãn Spotlight dùng chung cho tiêu đề và thẻ tin.
class SpotlightLabel extends StatelessWidget {
  const SpotlightLabel({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(AppIcons.hot, size: compact ? 16 : 24, color: AppColors.error),
      const SizedBox(width: 4),
      Text(
        AppLocalizations.of(context)!.hotSaleTitle,
        style: TextStyle(
          color: AppColors.error,
          fontSize: compact ? 11 : 18,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}
