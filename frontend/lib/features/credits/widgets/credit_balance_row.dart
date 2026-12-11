import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';

/// Số xu khả dụng và lối tắt nạp xu trên màn hình quảng bá.
class CreditBalanceRow extends StatelessWidget {
  const CreditBalanceRow({
    super.key,
    required this.available,
    required this.onTopUp,
    this.balanceKey,
  });

  final int available;
  final VoidCallback onTopUp;
  final Key? balanceKey;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Row(
      children: [
        const Icon(AppIcons.coin, size: 20, color: AppColors.primaryDark),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            l.postingPayBalance(available),
            key: balanceKey,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        TextButton(onPressed: onTopUp, child: Text(l.postingTopUp)),
      ],
    );
  }
}
