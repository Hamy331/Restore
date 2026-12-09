import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/glass/app_glass_container.dart';

import '../../../bloc/credit_topup/credit_topup_cubit.dart';
import '../../../bloc/credit_topup/credit_topup_state.dart';
import '../../../utils/credit_format.dart';

/// Bước 4: thành công / đang chờ xác nhận / thất bại, kèm thông tin đơn
class TopupResultSection extends StatelessWidget {
  const TopupResultSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<CreditTopupCubit>().state;
    // Khi bấm "Nạp thêm"/"Thử lại", đơn bị xoá trong lúc màn này còn đang
    // chạy hiệu ứng chuyển cảnh: không vẽ gì thay vì lỗi null
    final order = state.order;
    if (order == null) return const SizedBox.shrink();
    final (icon, color, background, title, body) = switch (state.outcome) {
      TopupOutcome.success => (
        AppIcons.check,
        AppColors.success,
        AppColors.successBg,
        order.isPlanPayment
            ? l10n.plansVnpaySuccessTitle
            : l10n.creditSuccessTitle,
        order.isPlanPayment
            ? l10n.plansVnpaySuccessBody
            : l10n.creditSuccessBody,
      ),
      TopupOutcome.pending => (
        AppIcons.clock,
        AppColors.warning,
        AppColors.warningBg,
        l10n.creditPendingTitle,
        l10n.creditPendingBody,
      ),
      TopupOutcome.failed => (
        AppIcons.close,
        AppColors.error,
        AppColors.errorBg,
        l10n.creditFailTitle,
        l10n.creditFailBody,
      ),
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
      children: [
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: background,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 34, color: color),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        if (state.outcome == TopupOutcome.success && !order.isPlanPayment) ...[
          const SizedBox(height: 6),
          Text(
            l10n.creditSuccessAmount(
              CreditFormat.number(context, order.totalCredits),
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w600,
              color: AppColors.success,
            ),
          ),
        ],
        const SizedBox(height: 8),
        Text(
          body,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            height: 1.6,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 20),
        AppGlassContainer(
          showShadow: false,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(
            children: [
              _Row(label: l10n.creditOrderCode, value: order.code),
              const Divider(height: 1, color: AppColors.border),
              _Row(
                label: l10n.creditSummaryTotal,
                value: CreditFormat.vnd(context, order.amountVnd),
              ),
              const Divider(height: 1, color: AppColors.border),
              _Row(
                label: l10n.creditPayMethodTitle,
                value: CreditFormat.methodDetail(l10n, order),
              ),
              if (order.vnpayTransactionNo != null) ...[
                const Divider(height: 1, color: AppColors.border),
                _Row(
                  label: l10n.creditVnpayTxnNo,
                  value: order.vnpayTransactionNo!,
                ),
              ],
              if (order.paidAt != null) ...[
                const Divider(height: 1, color: AppColors.border),
                _Row(
                  label: l10n.creditPaidAt,
                  value: CreditFormat.dateTime(context, order.paidAt!),
                ),
              ],
              if (state.outcome == TopupOutcome.failed) ...[
                const Divider(height: 1, color: AppColors.border),
                _Row(
                  label: l10n.creditFailReason,
                  value: CreditFormat.failReason(l10n, order),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;

  const _Row({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 16),
          // Lý do thất bại có thể dài: xuống dòng, canh phải
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
