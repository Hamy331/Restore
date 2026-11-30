import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';
import 'package:restore/shared/widgets/glass/app_glass_sheet.dart';

import '../../../models/plan_package.dart';

/// Người dùng chọn gì ở sheet thanh toán gói
sealed class PlanCheckoutResult {
  const PlanCheckoutResult();
}

/// Trả xu cho đúng kỳ được báo giá, áp dụng trên mọi ngành.
class PlanCheckoutPay extends PlanCheckoutResult {
  const PlanCheckoutPay({required this.periodMonths});
  final int periodMonths;
}

/// Ví không đủ xu: mở trang nạp
class PlanCheckoutTopUp extends PlanCheckoutResult {
  const PlanCheckoutTopUp();
}

/// Mở xác nhận cho báo giá từ server; chọn kỳ và mua gói do màn gọi xử lý.
Future<PlanCheckoutResult?> showPlanCheckoutSheet(
  BuildContext context, {
  required PlanQuote quote,
  required String planName,
}) => showAppGlassSheet<PlanCheckoutResult>(
  context,
  title: planName,
  icon: AppIcons.pro,
  builder: (_) => PlanCheckoutSheet(quote: quote),
);

/// Giá và số xu phải trả lấy nguyên báo giá của server, không giảm lần hai.
class PlanCheckoutSheet extends StatefulWidget {
  const PlanCheckoutSheet({super.key, required this.quote});

  final PlanQuote quote;

  @override
  State<PlanCheckoutSheet> createState() => _PlanCheckoutSheetState();
}

class _PlanCheckoutSheetState extends State<PlanCheckoutSheet> {
  bool _resolved = false;

  void _finish([PlanCheckoutResult? result]) {
    if (_resolved || !mounted) return;
    _resolved = true;
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final quote = widget.quote;
    final missing = quote.amount - quote.available;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Line(
            l10n.plansCheckoutPeriod,
            quote.periodMonths == 12
                ? l10n.plansCheckoutYearly
                : l10n.plansCheckoutMonthly,
          ),
          _Line(l10n.plansCheckoutPrice, l10n.plansCredits(quote.price)),
          if (quote.discountPercent > 0)
            _Line(
              l10n.plansProfessionalDiscount(quote.discountPercent),
              l10n.plansDiscountApplied,
            ),
          if (quote.mode == PlanChangeMode.upgrade || quote.credit > 0)
            _Line(
              l10n.plansCheckoutCredit,
              '-${l10n.plansCredits(quote.credit)}',
            ),
          _Line(
            l10n.plansCheckoutTotal,
            l10n.plansCredits(quote.amount),
            strong: true,
          ),
          _Line(
            l10n.plansCheckoutUntil,
            DateFormat('dd/MM/yyyy').format(quote.endsAt),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.plansAllCategories,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            missing > 0
                ? '${l10n.postingPayBalance(quote.available)} · '
                      '${l10n.postingPayMissing(missing)}'
                : l10n.postingPayBalance(quote.available),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: missing > 0 ? AppColors.error : AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AppSecondaryActionButton(
                  label: l10n.postingLater,
                  onPressed: () => _finish(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: quote.enough
                    ? AppPrimaryActionButton(
                        label: l10n.plansPay(quote.amount),
                        icon: AppIcons.wallet,
                        onPressed: () => _finish(
                          PlanCheckoutPay(periodMonths: quote.periodMonths),
                        ),
                      )
                    : AppPrimaryActionButton(
                        label: l10n.postingTopUp,
                        icon: AppIcons.wallet,
                        onPressed: () => _finish(const PlanCheckoutTopUp()),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.strong = false});
  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: strong ? 16 : 14,
              fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
              color: strong ? AppColors.primaryDark : AppColors.textPrimary,
            ),
          ),
        ),
      ],
    ),
  );
}
