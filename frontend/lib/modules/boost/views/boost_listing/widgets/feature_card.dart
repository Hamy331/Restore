import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../professional/views/professional/professional_view.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';

import '../../../../credits/utils/credit_format.dart';
import '../../../../listings/repositories/listings_repository.dart'
    show FeatureOption;
import '../../../models/listing_promotion.dart';
import 'promotion_section.dart';

/// Spotlight: một dòng mô tả ngắn, các ô gói (24 giờ khi chưa chạy, +1 / +3 /
/// +7 ngày khi đang chạy) và nút mua.
class FeatureCard extends StatelessWidget {
  const FeatureCard({
    super.key,
    required this.promotion,
    required this.now,
    required this.busy,
    required this.selectedPackageId,
    required this.onSelect,
    required this.onBuy,
    this.loading = false,
    this.onProfessionalReturn,
  });

  final ListingPromotion promotion;
  final DateTime now;

  /// Đang có yêu cầu quảng bá bất kỳ: khoá nút và lựa chọn
  final bool busy;

  /// Yêu cầu mua Spotlight của thẻ này đang chạy: nút hiện đang tải
  final bool loading;
  final String? selectedPackageId;
  final ValueChanged<String> onSelect;
  final VoidCallback onBuy;
  final Future<void> Function()? onProfessionalReturn;

  static const _title = 'Spotlight';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    if (!promotion.featureProfessional) {
      return PromotionSection(
        key: const ValueKey('promo-feature-card'),
        icon: AppIcons.hot,
        title: _title,
        // Xếp dọc: nhãn nút "Tài khoản chuyên nghiệp" dài, đặt cạnh câu thì tràn ở màn hẹp
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.spotlightProfessionalRequired, style: _subtitle),
            TextButton(
              onPressed: busy
                  ? null
                  : () async {
                      await context.push(ProfessionalView.path);
                      await onProfessionalReturn?.call();
                    },
              child: Text(l.professionalTitle),
            ),
          ],
        ),
      );
    }
    final until = promotion.featureRunningUntil;
    final running = until != null && until.isAfter(now);
    final options = promotion.featureOptions;
    FeatureOption? selected;
    for (final option in options) {
      if (option.packageId == selectedPackageId) selected = option;
    }
    selected ??= options.isEmpty ? null : options.first;
    final enough = (selected?.credits ?? 0) <= promotion.available;
    final discount = promotion.featureDiscountPercent;
    return PromotionSection(
      key: const ValueKey('promo-feature-card'),
      icon: AppIcons.hot,
      title: _title,
      trailing: discount > 0
          ? PromotionChip(
              label: l.promoDiscount(discount),
              color: AppColors.actionPrimaryDark,
              background: AppColors.actionSoft,
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (running)
            PromotionRunningLine(
              text: l.featureRunning(CreditFormat.dateTime(context, until)),
            )
          else
            Text(l.spotlightShort, style: _subtitle),
          const SizedBox(height: 12),
          if (options.isEmpty)
            Text(l.featureNoOptions, style: _subtitle)
          else
            PromotionOptionRow(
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
                    selected: option.packageId == selected?.packageId,
                  ),
              ],
              onTap: busy ? null : (i) => onSelect(options[i].packageId),
            ),
          const SizedBox(height: 14),
          AppPrimaryActionButton(
            key: const ValueKey('promo-feature-button'),
            label: selected == null
                ? l.featureAction
                : enough
                ? l.featurePay(selected.credits)
                : l.postingTopUp,
            icon: enough ? AppIcons.hot : AppIcons.coin,
            isLoading: loading,
            onPressed: busy || selected == null ? null : onBuy,
          ),
        ],
      ),
    );
  }

  static const _subtitle = TextStyle(
    fontSize: 13.5,
    height: 1.4,
    color: AppColors.textSecondary,
  );
}
