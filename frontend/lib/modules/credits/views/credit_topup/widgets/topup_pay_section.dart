import 'package:flutter/material.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:restore/data/models/credit_topup_model.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';
import 'package:restore/shared/widgets/glass/app_glass_container.dart';

import '../../../bloc/credit_topup/credit_topup_cubit.dart';
import '../../../utils/credit_format.dart';

/// Bước 3: chuyển khoản VietQR và chờ máy chủ xác nhận.
class TopupPaySection extends StatefulWidget {
  const TopupPaySection({super.key});

  @override
  State<TopupPaySection> createState() => _TopupPaySectionState();
}

class _TopupPaySectionState extends State<TopupPaySection> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Kiểm tra khi quay lại ứng dụng sau khi chuyển khoản.
    _lifecycle = AppLifecycleListener(
      onResume: () => context.read<CreditTopupCubit>().checkNow(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.watch<CreditTopupCubit>();
    // Lùi về bước trước thì đơn bị xoá trong lúc trang này còn đang chạy
    // hiệu ứng chuyển trang: không vẽ gì thay vì lỗi
    final order = cubit.state.order;
    if (order == null) return const SizedBox.shrink();
    final busy = cubit.state.busy;
    final showTestTools = order.sandbox;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        if (showTestTools) ...[
          _Hint(
            text: l10n.creditSandboxNote,
            color: AppColors.info,
            background: AppColors.infoBg,
          ),
          const SizedBox(height: 12),
        ],
        _VietQrPanel(order: order),
        if (showTestTools) ...[
          const SizedBox(height: 16),
          Text(
            l10n.creditSimulateTitle,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: AppPrimaryActionButton(
                  label: l10n.creditSimulateSuccess,
                  icon: AppIcons.check,
                  isLoading: busy,
                  onPressed: busy ? null : () => cubit.simulate(success: true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppSecondaryActionButton(
                  label: l10n.creditSimulateFail,
                  icon: AppIcons.close,
                  onPressed: busy ? null : () => cubit.simulate(success: false),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            onPressed: busy ? null : cubit.cancel,
            child: Text(
              l10n.creditCancelOrder,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ),
      ],
    );
  }
}

class _Hint extends StatelessWidget {
  final String text;
  final Color color;
  final Color background;

  const _Hint({
    required this.text,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(AppIcons.info, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13, height: 1.5, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _VietQrPanel extends StatelessWidget {
  final CreditTopupModel order;

  const _VietQrPanel({required this.order});

  void _copy(BuildContext context, String value) {
    Clipboard.setData(ClipboardData(text: value));
    TSnackBarHelper.showSuccess(
      context,
      message: AppLocalizations.of(context)!.creditCopied,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final qr = order.vietQr;
    // Nội dung chuyển khoản do backend tạo (VD VietinBank cần "SEVQR <mã đơn>"); thiếu thì dùng mã đơn
    final transferNote = qr != null && qr.content.isNotEmpty
        ? qr.content
        : order.code;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppGlassContainer(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                l10n.creditScanQr,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: 220,
                height: 220,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: qr != null && qr.imageUrl.isNotEmpty
                    ? Image.network(
                        qr.imageUrl,
                        fit: BoxFit.contain,
                        // Web: máy chủ ảnh VietQR không gửi header CORS nên tải bằng fetch bị chặn.
                        // Hiển thị luôn bằng thẻ <img> của trình duyệt (không cần CORS). App mobile không bị ảnh hưởng.
                        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                        errorBuilder: (_, _, _) => const Icon(
                          AppIcons.imageBroken,
                          color: AppColors.textSecondary,
                        ),
                      )
                    : Center(
                        child: Text(
                          l10n.creditVietQrUnavailable,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 12),
              Text(
                CreditFormat.vnd(context, order.amountVnd),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warningBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  l10n.creditQrExpires(
                    CreditFormat.time(context, order.expiresAt),
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.warning,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppGlassContainer(
          showShadow: false,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(
            children: [
              if (qr != null) ...[
                _InfoRow(label: l10n.creditAccountName, value: qr.accountName),
                const Divider(height: 1, color: AppColors.border),
                _InfoRow(
                  label: l10n.creditAccountNo,
                  value: qr.accountNo,
                  onCopy: () => _copy(context, qr.accountNo),
                ),
                const Divider(height: 1, color: AppColors.border),
              ],
              _InfoRow(
                label: l10n.creditTransferContent,
                value: transferNote,
                highlight: true,
                onCopy: () => _copy(context, transferNote),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: AppLoadingIndicator(dotSize: 5, color: AppColors.primary),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.creditWaitingTransfer,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;
  final VoidCallback? onCopy;

  const _InfoRow({
    required this.label,
    required this.value,
    this.highlight = false,
    this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 14,
                fontWeight: highlight ? FontWeight.w600 : FontWeight.w500,
                color: highlight
                    ? AppColors.primaryDark
                    : AppColors.textPrimary,
              ),
            ),
          ),
          if (onCopy != null)
            IconButton(
              tooltip: AppLocalizations.of(context)!.creditCopy,
              icon: const Icon(AppIcons.copy, size: 18),
              color: AppColors.textSecondary,
              onPressed: onCopy,
            ),
        ],
      ),
    );
  }
}
