import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/l10n/app_localizations.dart';

import '../../../../credits/utils/credit_format.dart';
import '../../../../listings/repositories/listings_repository.dart'
    show FeatureOption;
import '../../../models/listing_promotion.dart';
import 'promotion_choice.dart';
import 'promotion_section.dart';

/// Mục Spotlight: thẻ chọn kèm giá thấp nhất và mức giảm của gói; khi đang
/// chọn thì hiện các ô gói (24 giờ khi chưa chạy, +1 / +3 / +7 ngày khi đang
/// chạy).
class FeatureCard extends StatelessWidget {
  const FeatureCard({
    super.key,
    required this.promotion,
    required this.now,
    required this.busy,
    required this.selected,
    required this.onPick,
    required this.selectedPackageId,
    required this.onSelect,
  });

  final ListingPromotion promotion;
  final DateTime now;

  /// Đang có yêu cầu quảng bá bất kỳ: khoá lựa chọn
  final bool busy;
  final bool selected;
  final VoidCallback onPick;
  final String? selectedPackageId;
  final ValueChanged<String> onSelect;

  static const _title = 'Spotlight';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final until = promotion.featureRunningUntil;
    final running = until != null && until.isAfter(now);
    final options = promotion.featureOptions;
    FeatureOption? current;
    for (final option in options) {
      if (option.packageId == selectedPackageId) current = option;
    }
    current ??= options.isEmpty ? null : options.first;
    final discount = promotion.featureDiscountPercent;
    final cheapest = options.isEmpty
        ? null
        : options.map((o) => o.credits).reduce((a, b) => a < b ? a : b);
    return PromotionChoice(
      key: const ValueKey('promo-feature-card'),
      pickKey: const ValueKey('promo-pick-featured'),
      kind: PromotionKind.featured,
      title: _title,
      lead: l.promoSpotlightLead,
      name: _title,
      description: options.isEmpty ? l.featureNoOptions : l.spotlightShort,
      price: cheapest == null
          ? '—'
          : options.length > 1
          ? l.promoFromPrice(CreditFormat.points(context, cheapest))
          : CreditFormat.points(context, cheapest),
      badge: discount > 0
          ? PromotionChip(
              label: l.promoDiscount(discount),
              color: AppColors.actionPrimaryDark,
              background: AppColors.actionSoft,
            )
          : null,
      note: running
          ? PromotionRunningLine(
              text: l.featureRunning(CreditFormat.dateTime(context, until)),
            )
          : null,
      selected: selected,
      onSelect: busy || options.isEmpty ? null : onPick,
      options: options.isEmpty
          ? null
          : PromotionOptionRow(
              options: [
                for (final option in options)
                  PromotionOption(
                    key: ValueKey('promo-option-${option.packageId}'),
                    label: option.kind == 'EXTEND'
                        ? l.promoExtendShort(option.durationDays)
                        : option.kind == 'START'
                        ? l.spotlightStartDuration
                        : l.featureDays(option.durationDays),
                    price: CreditFormat.points(context, option.credits),
                    selected: option.packageId == current?.packageId,
                  ),
              ],
              onTap: busy ? null : (i) => onSelect(options[i].packageId),
            ),
    );
  }
}
