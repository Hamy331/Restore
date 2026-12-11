import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';

import '../../../../credits/utils/credit_format.dart';
import '../../../models/listing_promotion.dart';
import 'promotion_section.dart';

/// Các lượt đẩy tin / Spotlight gần đây của tin, mới trước (chưa có thì ẩn)
class PromotionHistory extends StatelessWidget {
  const PromotionHistory({super.key, required this.history, required this.now});

  final List<PromotionRecord> history;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    if (history.isEmpty) return const SizedBox.shrink();
    return PromotionSection(
      key: const ValueKey('promo-history'),
      icon: AppIcons.history,
      title: l.promoHistoryTitle,
      child: Column(
        children: [
          for (final (index, item) in history.indexed) ...[
            if (index > 0) const Divider(height: 16),
            _Row(item: item, now: now),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.item, required this.now});
  final PromotionRecord item;
  final DateTime now;

  /// Tên lượt đẩy tin theo đúng gói đã mua (bump-1 / bump-3 / bump-7)
  static String _bumpLabel(AppLocalizations l, int days) => switch (days) {
    7 => l.boost7Days,
    3 => l.boost3Days,
    _ => l.boost24Hours,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final bump = item.kind == PromotionKind.bump;
    final running = item.isRunningAt(now);
    return Row(
      children: [
        Icon(
          bump ? AppIcons.boost : AppIcons.hot,
          size: 18,
          color: bump ? AppColors.primaryDark : AppColors.error,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                bump
                    ? _bumpLabel(l, item.durationDays)
                    : l.promoHistoryFeature(item.durationDays),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${CreditFormat.dateTime(context, item.startsAt)} – '
                '${CreditFormat.dateTime(context, item.endsAt)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (item.free) ...[
          PromotionChip(
            label: l.promoFree,
            color: AppColors.info,
            background: AppColors.infoBg,
          ),
          const SizedBox(width: 6),
        ],
        running
            ? PromotionChip(label: l.promoRunning)
            : PromotionChip(
                label: l.promoEnded,
                color: AppColors.textSecondary,
                background: AppColors.cream,
              ),
      ],
    );
  }
}
