import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';

import '../../../../credits/utils/credit_format.dart';
import '../../../models/listing_promotion.dart';
import 'promotion_section.dart';

/// Đẩy tin lên đầu: các ô 24 giờ / 72 giờ / 7 ngày kèm giá, lượt miễn phí
/// hoặc mức giảm của gói ở góc; đang chạy thì nút báo khi nào được đẩy lại
class BoostCard extends StatelessWidget {
  const BoostCard({
    super.key,
    required this.promotion,
    required this.now,
    required this.busy,
    required this.onBoost,
    this.loading = false,
    this.selectedDays = 1,
    this.onSelect,
  });

  final ListingPromotion promotion;
  final DateTime now;

  /// Đang có yêu cầu quảng bá bất kỳ: khoá nút
  final bool busy;

  /// Yêu cầu đẩy tin của thẻ này đang chạy: nút hiện đang tải
  final bool loading;
  final VoidCallback onBoost;
  final int selectedDays;
  final ValueChanged<int>? onSelect;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final until = promotion.boostRunningUntil;
    final running = until != null && until.isAfter(now);
    final choices = promotion.bumpChoices;
    final choice =
        choices.where((o) => o.days == selectedDays).firstOrNull ??
        choices.first;
    final cost = choice.credits;
    final free = choice.days == 1 && promotion.boostFree;
    final enough = cost <= promotion.available;
    final discount = promotion.discountPercent;
    return PromotionSection(
      key: const ValueKey('promo-boost-card'),
      icon: AppIcons.boost,
      title: l.accBoost,
      trailing: promotion.boostFree
          ? PromotionChip(label: l.promoFreeLeft(promotion.boostFreeLeft))
          : discount > 0
          ? PromotionChip(
              label: l.promoDiscount(discount),
              color: AppColors.actionPrimaryDark,
              background: AppColors.actionSoft,
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PromotionOptionRow(
            options: [
              for (final option in choices)
                PromotionOption(
                  key: ValueKey('promo-bump-${option.days}'),
                  label: option.days == 7
                      ? l.featureDays(7)
                      : l.promoHours(option.days * 24),
                  price: option.days == 1 && promotion.boostFree
                      ? l.promoFreePrice
                      : CreditFormat.points(context, option.credits),
                  selected: option.days == choice.days,
                ),
            ],
            onTap: busy || running || onSelect == null
                ? null
                : (i) => onSelect!(choices[i].days),
          ),
          const SizedBox(height: 14),
          AppPrimaryActionButton(
            key: const ValueKey('promo-boost-button'),
            label: running
                ? l.promoBoostAgainAt(CreditFormat.dateTime(context, until))
                : free
                ? l.boostUseFree
                : enough
                ? l.boostPay(cost)
                : l.postingTopUp,
            icon: running
                ? AppIcons.clock
                : enough
                ? AppIcons.boost
                : AppIcons.coin,
            isLoading: loading,
            onPressed: running || busy ? null : onBoost,
          ),
        ],
      ),
    );
  }
}
