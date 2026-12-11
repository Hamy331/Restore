import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/data/models/credit_topup_model.dart';
import 'package:restore/data/models/enums/credit_enums.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';
import 'package:restore/shared/widgets/glass/app_glass_container.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';

import '../../../bloc/credit_topup/credit_topup_cubit.dart';
import '../../../utils/credit_format.dart';
import '../credit_topup_view.dart';

/// Hai phút cuối: đồng hồ đếm ngược đổi sang màu cảnh báo
const _warnBelow = Duration(minutes: 2);

/// Bước 3: trang VNPAY đã mở trong trình duyệt, chờ VNPAY xác nhận. Đồng hồ
/// đếm ngược đến hạn của đơn; hết giờ thì báo không trả tiếp và cho tạo đơn mới.
/// VNPAY đưa về app (deep link) hoặc người dùng tự quay lại thì hỏi lại ngay.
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
    // Kiểm tra khi quay lại ứng dụng sau khi trả trên trang VNPAY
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
    final hasLink = order.paymentUrl != null;
    final showTestTools = order.sandbox && !expired;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        if (showTestTools) ...[
          _Hint(
            text: hasLink ? l10n.creditSandboxNote : l10n.creditVnpayNoLink,
            color: AppColors.info,
            background: AppColors.infoBg,
          ),
          const SizedBox(height: 12),
        ],
        _OrderCard(order: order, left: left, expired: expired),
        const SizedBox(height: 12),
        if (expired) ...[
          _Hint(
            text: l10n.creditOrderExpiredNote,
            color: AppColors.error,
            background: AppColors.errorBg,
            icon: AppIcons.warning,
          ),
          const SizedBox(height: 12),
          AppPrimaryActionButton(
            key: const ValueKey('topup-renew'),
            label: l10n.creditOrderRenew,
            icon: AppIcons.refresh,
            isLoading: busy,
            onPressed: busy ? null : () => _renew(context),
          ),
        ] else ...[
          const _WaitingCard(),
          const SizedBox(height: 16),
          if (hasLink) ...[
            AppPrimaryActionButton(
              key: const ValueKey('topup-open-vnpay'),
              label: l10n.creditVnpayReopen,
              icon: AppIcons.externalLink,
              onPressed: busy ? null : cubit.openPaymentPage,
            ),
            const SizedBox(height: 10),
          ],
          AppSecondaryActionButton(
            key: const ValueKey('topup-check-paid'),
            label: l10n.creditVnpayCheckPaid,
            icon: AppIcons.refresh,
            onPressed: busy ? null : cubit.refresh,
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

/// Số tiền, mã đơn và đồng hồ đến hạn của đơn
class _OrderCard extends StatelessWidget {
  final CreditTopupModel order;

  /// Thời gian còn lại đến hạn của đơn (âm khi đã quá hạn)
  final Duration left;
  final bool expired;

  const _OrderCard({
    required this.order,
    required this.left,
    required this.expired,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppGlassContainer(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            CreditFormat.vnd(context, order.amountVnd),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              color: expired ? AppColors.textSecondary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${l10n.creditOrderCode} ${order.code}',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          _Countdown(left: left, expired: expired),
        ],
      ),
    );
  }
}

/// Đang chờ VNPAY xác nhận, kèm ba bước trên trang VNPAY
class _WaitingCard extends StatelessWidget {
  const _WaitingCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final steps = [
      l10n.creditVnpayStep1,
      l10n.creditVnpayStep2,
      l10n.creditVnpayStep3,
    ];
    return AppGlassContainer(
      showShadow: false,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppLoadingIndicator(dotSize: 5, color: AppColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.creditVnpayWaiting,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.creditVnpayWaitingBody,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.infoBg,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.info,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        steps[i],
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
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

/// Đồng hồ đếm ngược đến hạn của đơn; hai phút cuối đổi màu cảnh báo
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
                  ? l10n.creditOrderExpired
                  : l10n.creditOrderCountdown(CreditFormat.countdown(left)),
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
