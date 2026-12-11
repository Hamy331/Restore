import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/credits/widgets/credit_balance_row.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';
import 'package:restore/shared/widgets/glass/app_glass_container.dart';

import '../../../models/promotion_hub.dart';

/// Ví xu, lượt đẩy tặng còn lại và số lượt đã dùng tháng này
class HubSummary extends StatelessWidget {
  const HubSummary({super.key, required this.hub, required this.onTopUp});

  final PromotionHub hub;
  final VoidCallback onTopUp;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final desktop = isDesktopLayout(context);
    return AppGlassContainer(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      borderRadius: desktop ? desktopContentRadius : BorderRadius.circular(20),
      borderColor: desktop ? AppColors.border : null,
      showShadow: !desktop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CreditBalanceRow(
            available: hub.available,
            balanceKey: const ValueKey('hub-balance'),
            onTopUp: onTopUp,
          ),
          const SizedBox(height: 4),
          if (hub.freePerMonth > 0)
            _Line(
              icon: AppIcons.boost,
              text: l.hubFreeBoosts(hub.freeLeft, hub.freePerMonth),
            ),
          _Line(
            icon: AppIcons.history,
            text: l.hubThisMonth(hub.boostsThisMonth, hub.featuresThisMonth),
          ),
          if (hub.discountPercent > 0)
            _Line(
              icon: AppIcons.verified,
              text: l.boostDiscountNote(hub.discountPercent),
            ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});
  final IconData icon;

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4, right: 8),
    child: Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );
}
