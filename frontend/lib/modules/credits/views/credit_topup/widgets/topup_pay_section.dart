import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/data/models/enums/credit_enums.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:restore/data/models/credit_topup_model.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';
import 'package:restore/shared/widgets/glass/app_glass_container.dart';

import '../../../bloc/credit_topup/credit_topup_cubit.dart';
import '../../../utils/credit_format.dart';
import '../credit_topup_view.dart';

/// Hai phút cuối: đồng hồ đếm ngược đổi sang màu cảnh báo
const _warnBelow = Duration(minutes: 2);

/// Bước 3: chuyển khoản VietQR và chờ máy chủ xác nhận. Đồng hồ đếm ngược đến
/// hạn của đơn; hết giờ thì làm mờ mã, báo không chuyển nữa và cho tạo mã mới.
class TopupPaySection extends StatefulWidget {
  const TopupPaySection({super.key});

  @override
  State<TopupPaySection> createState() => _TopupPaySectionState();
}

class _TopupPaySectionState extends State<TopupPaySection> {
  late final AppLifecycleListener _lifecycle;
  late final Timer _clock;

  /// Đơn đã hỏi lại máy chủ lúc đồng hồ về 0 (mỗi đơn một lần)
  String? _askedAtZero;

  @override
  void initState() {
    super.initState();
    // Kiểm tra khi quay lại ứng dụng sau khi chuyển khoản.
    _lifecycle = AppLifecycleListener(
      onResume: () => context.read<CreditTopupCubit>().checkNow(),
    );
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  /// Đơn mở sẵn (trả gói): trang gọi tạo lại đơn cho đúng gói; nạp xu thì
  /// cubit tạo lại đơn cùng gói nạp
  void _renew(BuildContext context) {
    final cubit = context.read<CreditTopupCubit>();
    if (!cubit.state.fixedOrder) {
      cubit.renew();
    } else if (context.canPop()) {
      context.pop(CreditTopupView.renewResult);
    } else {
      context.go('/home');
    }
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
    final left = order.expiresAt.difference(DateTime.now());
    // Đồng hồ máy có thể lệch máy chủ: hết giờ trên máy hoặc máy chủ báo hết
    // hạn đều coi là hết hạn. Về 0 thì hỏi máy chủ ngay, không chờ lượt hỏi sau.
    final expired =
        order.status == TopupStatus.expired || left <= Duration.zero;
    if (left <= Duration.zero &&
        order.status == TopupStatus.pending &&
        _askedAtZero != order.id) {
      _askedAtZero = order.id;
      WidgetsBinding.instance.addPostFrameCallback((_) => cubit.checkNow());
    }
    final showTestTools = order.sandbox && !expired;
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
        _VietQrPanel(order: order, left: left, expired: expired),
        if (expired) ...[
          const SizedBox(height: 12),
          _Hint(
            text: l10n.creditQrExpiredNote,
            color: AppColors.error,
            background: AppColors.errorBg,
            icon: AppIcons.warning,
          ),
          const SizedBox(height: 12),
          AppPrimaryActionButton(
            key: const ValueKey('topup-renew'),
            label: l10n.creditQrRenew,
            icon: AppIcons.refresh,
            isLoading: busy,
            onPressed: busy ? null : () => _renew(context),
          ),
        ],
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
        if (!expired) ...[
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
      ],
    );
  }
}

class _Hint extends StatelessWidget {
  final String text;
  final Color color;
  final Color background;
  final IconData icon;

  const _Hint({
    required this.text,
    required this.color,
    required this.background,
    this.icon = AppIcons.info,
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
          Icon(icon, size: 18, color: color),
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

  /// Thời gian còn lại đến hạn của đơn (âm khi đã quá hạn)
  final Duration left;
  final bool expired;

  const _VietQrPanel({
    required this.order,
    required this.left,
    required this.expired,
  });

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
              _ExpiredMask(
                expired: expired,
                label: l10n.creditQrExpired,
                child: _qrImage(l10n, qr),
              ),
              const SizedBox(height: 12),
              Text(
                CreditFormat.vnd(context, order.amountVnd),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: expired
                      ? AppColors.textSecondary
                      : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              _Countdown(left: left, expired: expired),
              if (!expired) ...[
                const SizedBox(height: 10),
                Text(
                  l10n.creditQrReminder,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Opacity(
          opacity: expired ? 0.5 : 1,
          child: AppGlassContainer(
            showShadow: false,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Column(
              children: [
                if (qr != null) ...[
                  _InfoRow(
                    label: l10n.creditAccountName,
                    value: qr.accountName,
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _InfoRow(
                    label: l10n.creditAccountNo,
                    value: qr.accountNo,
                    // Hết hạn thì không cho chép thông tin chuyển khoản nữa
                    onCopy: expired ? null : () => _copy(context, qr.accountNo),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                ],
                _InfoRow(
                  label: l10n.creditTransferContent,
                  value: transferNote,
                  highlight: !expired,
                  onCopy: expired ? null : () => _copy(context, transferNote),
                ),
              ],
            ),
          ),
        ),
        if (!expired) ...[
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: AppLoadingIndicator(
                  dotSize: 5,
                  color: AppColors.primary,
                ),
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
      ],
    );
  }

  Widget _qrImage(AppLocalizations l10n, VietQrInfo? qr) => Container(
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
  );
}

/// Đồng hồ đếm ngược đến hạn của mã; hai phút cuối đổi màu cảnh báo
class _Countdown extends StatelessWidget {
  final Duration left;
  final bool expired;

  const _Countdown({required this.left, required this.expired});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (color, background) = expired
        ? (AppColors.error, AppColors.errorBg)
        : left <= _warnBelow
        ? (AppColors.warning, AppColors.warningBg)
        : (AppColors.info, AppColors.infoBg);
    return Container(
      key: const ValueKey('topup-countdown'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppIcons.clock, size: 14, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              expired
                  ? l10n.creditQrExpired
                  : l10n.creditQrCountdown(CreditFormat.countdown(left)),
              style: TextStyle(
                fontSize: 13,
                color: color,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Mã QR hết hạn: làm mờ và che bằng nhãn để không ai quét nhầm
class _ExpiredMask extends StatelessWidget {
  final bool expired;
  final String label;
  final Widget child;

  const _ExpiredMask({
    required this.expired,
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (!expired) return child;
    return Stack(
      alignment: Alignment.center,
      children: [
        ExcludeSemantics(
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Opacity(opacity: 0.35, child: child),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(AppIcons.clock, size: 16, color: AppColors.error),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                  ),
                ),
              ),
            ],
          ),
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
