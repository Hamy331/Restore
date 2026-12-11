import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';
import 'package:restore/shared/widgets/glass/app_glass_container.dart';

import '../../../models/credit_wallet.dart';
import '../../../utils/credit_format.dart';

/// Thẻ số dư: xu dùng được, xu đang giữ cho tin chờ duyệt, nút nạp xu
class CreditBalanceCard extends StatelessWidget {
  final CreditWallet wallet;
  final VoidCallback onTopup;

  const CreditBalanceCard({
    super.key,
    required this.wallet,
    required this.onTopup,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
          _Held(
            label: l10n.creditHeldLabel,
            value: CreditFormat.number(context, wallet.held),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.creditHeldHint,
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

/// Ô "Đang giữ": xu của tin chờ duyệt
class _Held extends StatelessWidget {
  final String label;
  final String value;

  const _Held({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: AppColors.warningBg,
      borderRadius: isDesktopLayout(context)
          ? desktopContentRadius
          : BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: AppColors.warning),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.warning,
          ),
        ),
      ],
    ),
  );
}
