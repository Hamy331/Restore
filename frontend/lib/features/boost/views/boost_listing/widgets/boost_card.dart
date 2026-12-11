import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';

import '../../../../credits/utils/credit_format.dart';
import '../../../models/listing_promotion.dart';
import 'promotion_choice.dart';
import 'promotion_section.dart';

/// Mục đẩy tin: thẻ chọn kèm giá thấp nhất, lượt miễn phí hoặc mức giảm của
/// gói; khi đang chọn thì hiện các ô 24 giờ / 72 giờ / 7 ngày. Đẩy tin đang
/// chạy thì thẻ khoá và báo khi nào đẩy lại được.
class BoostCard extends StatelessWidget {
  const BoostCard({
    super.key,
    required this.promotion,
    required this.now,
    required this.busy,
    required this.selected,
    required this.onPick,
    this.selectedDays = 1,
    this.onSelect,
  });

  final ListingPromotion promotion;
  final DateTime now;

  /// Đang có yêu cầu quảng bá bất kỳ: khoá lựa chọn
  final bool busy;
  final bool selected;
  final VoidCallback onPick;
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
    final discount = promotion.discountPercent;
    final cheapest = choices
        .map((o) => o.credits)
        .reduce((a, b) => a < b ? a : b);
    return PromotionChoice(
      key: const ValueKey('promo-boost-card'),
      pickKey: const ValueKey('promo-pick-bump'),
      kind: PromotionKind.bump,
      title: l.accBoost,
      lead: l.promoBoostLead,
      name: l.accBoost,
      description: l.promoBoostDesc,
      price: cheapest == 0
          ? l.promoFreePrice
          : choices.length > 1
          ? l.promoFromPrice(CreditFormat.points(context, cheapest))
          : CreditFormat.points(context, cheapest),
      badge: promotion.boostFree
          ? PromotionChip(label: l.promoFreeLeft(promotion.boostFreeLeft))
          : discount > 0
          ? PromotionChip(
              label: l.promoDiscount(discount),
              color: AppColors.actionPrimaryDark,
              background: AppColors.actionSoft,
            )
          : null,
      note: running
          ? Row(
              children: [
                const Icon(AppIcons.clock, size: 14, color: AppColors.warning),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    l.promoBoostAgainAt(CreditFormat.dateTime(context, until)),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warning,
                    ),
                  ),
                ),
              ],
            )
          : null,
      selected: selected && !running,
      onSelect: running || busy ? null : onPick,
      options: PromotionOptionRow(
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
    );
  }
}
