import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';
import 'package:restore/shared/widgets/glass/app_glass_container.dart';

import '../../../models/credit_wallet.dart';
import '../../../utils/credit_format.dart';

/// Thẻ số dư: xu dùng được, chia xu nạp / xu tặng / đang giữ, nút nạp xu
class CreditBalanceCard extends StatelessWidget {
  final CreditWallet wallet;
  final VoidCallback onTopup;

  /// Bấm ô "Xu tặng": xem từng lần tặng và hạn dùng
  final VoidCallback? onBonusTap;

  const CreditBalanceCard({
    super.key,
    required this.wallet,
    required this.onTopup,
    this.onBonusTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final expiry = wallet.nextBonusExpiry;
    final desktop = isDesktopLayout(context);
    return AppGlassContainer(
      padding: const EdgeInsets.all(20),
      color: desktop ? AppColors.surface : null,
      borderColor: desktop ? AppColors.border : null,
      borderRadius: desktop ? desktopContentRadius : null,
      showShadow: !desktop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.creditAvailable,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    AppIcons.coin,
                    size: 23,
                    color: AppColors.primaryDark,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text.rich(
                      TextSpan(
                        text: CreditFormat.number(context, wallet.available),
                        children: [
                          TextSpan(
                            text: ' ${l10n.creditUnit}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              OutlinedButton(
                onPressed: onTopup,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: Text(l10n.creditTopupAction),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _Part(
                label: l10n.creditPaidLabel,
                value: CreditFormat.number(context, wallet.paid),
              ),
              const SizedBox(width: 8),
              _Part(
                label: l10n.creditBonusLabel,
                value: CreditFormat.number(context, wallet.bonus),
                onTap: onBonusTap,
                tooltip: l10n.creditBonusTapHint,
              ),
              const SizedBox(width: 8),
              _Part(
                label: l10n.creditHeldLabel,
                value: CreditFormat.number(context, wallet.held),
                warning: true,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            [
              if (expiry != null)
                l10n.creditBonusExpiry(CreditFormat.date(context, expiry)),
              l10n.creditHeldHint,
            ].join(' '),
            style: const TextStyle(
              fontSize: 12,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Part extends StatelessWidget {
  final String label;
  final String value;
  final bool warning;
  final VoidCallback? onTap;
  final String? tooltip;

  const _Part({
    required this.label,
    required this.value,
    this.warning = false,
    this.onTap,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final color = warning ? AppColors.warning : AppColors.textPrimary;
    final desktop = isDesktopLayout(context);
    final radius = desktop ? desktopContentRadius : BorderRadius.circular(14);
    final box = Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: warning
            ? AppColors.warningBg
            : desktop
            ? AppColors.fill
            : Colors.white.withValues(alpha: 0.7),
        borderRadius: radius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: warning
                        ? AppColors.warning
                        : AppColors.textSecondary,
                  ),
                ),
              ),
              if (onTap != null)
                const Icon(
                  AppIcons.chevronRight,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
    final tap = onTap;
    return Expanded(
      child: tap == null
          ? box
          : Tooltip(
              message: tooltip ?? label,
              child: Material(
                color: Colors.transparent,
                child: InkWell(borderRadius: radius, onTap: tap, child: box),
              ),
            ),
    );
  }
}
