import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/modules/credits/views/credit_topup/credit_topup_view.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';
import 'package:restore/shared/widgets/app_load_error_view.dart';
import 'package:restore/shared/widgets/app_page_header.dart';
import 'package:restore/shared/widgets/app_sliding_segmented_control.dart';
import 'package:restore/shared/widgets/app_switch_tile.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';
import 'package:restore/shared/widgets/glass/app_glass_background.dart';
import 'package:restore/shared/widgets/glass/app_glass_container.dart';
import 'package:restore/shared/widgets/glass/app_glass_sheet.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';
import 'package:restore/shared/widgets/loading/app_pull_to_refresh.dart';

import '../../bloc/plans_cubit.dart';
import '../../bloc/plans_state.dart';
import '../../models/plan_package.dart';
import 'widgets/plan_compare_table.dart';
import 'widgets/plan_checkout_sheet.dart';

class PlansMobileView extends StatefulWidget {
  const PlansMobileView({super.key});

  @override
  State<PlansMobileView> createState() => _PlansMobileViewState();
}

class _PlansMobileViewState extends State<PlansMobileView> {
  bool _busy = false;

  void _back() => context.canPop() ? context.pop() : context.go('/home');

  /// Giữ kỳ đã chọn trong suốt báo giá và thanh toán, kể cả khi state đổi.
  Future<void> _choose(PlanPackage package) async {
    final cubit = context.read<PlansCubit>();
    if (_busy || cubit.isClosed || package.isPersonal) return;
    final periodMonths = cubit.state.periodMonths;
    if (package.creditsForPeriod(periodMonths) <= 0) return;
    setState(() => _busy = true);
    try {
      await _checkout(cubit, package, periodMonths);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _topUp(PlansCubit cubit, int missing) async {
    if (!mounted || cubit.isClosed) return;
    await context.push(CreditTopupView.location(need: missing));
    if (!mounted || cubit.isClosed) return;
    await cubit.load(showLoading: false);
  }

  String _actionError(AppLocalizations l10n, PlanActionException error) =>
      error.code == PlanActionException.downgradeNotAllowed
      ? l10n.plansDowngradeError
      : error.code == 'PLAN_PERIOD_UNAVAILABLE'
      ? l10n.plansPeriodUnavailable
      : error.message ?? l10n.plansActionError;

  /// Dùng nguyên báo giá server; ưu đãi và phần trừ gói cũ đã được tính sẵn.
  Future<void> _checkout(
    PlansCubit cubit,
    PlanPackage package,
    int periodMonths,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final PlanQuote quote;
    try {
      quote = await cubit.repository.quote(
        package.id,
        periodMonths: periodMonths,
      );
    } on PlanActionException catch (error) {
      if (mounted && !cubit.isClosed) {
        TSnackBarHelper.showInfo(context, message: _actionError(l10n, error));
      }
      return;
    } catch (_) {
      if (mounted && !cubit.isClosed) {
        TSnackBarHelper.showError(context, message: l10n.plansActionError);
      }
      return;
    }
    if (!mounted || cubit.isClosed) return;
    final result = await showPlanCheckoutSheet(
      context,
      quote: quote,
      planName: package.plan.label(l10n),
    );
    if (!mounted || cubit.isClosed) return;
    switch (result) {
      case PlanCheckoutTopUp():
        await _topUp(cubit, quote.amount - quote.available);
      case PlanCheckoutPay(
        periodMonths: final quotedPeriod,
        autoRenew: final autoRenew,
      ):
        try {
          await cubit.subscribe(
            package.id,
            periodMonths: quotedPeriod,
            autoRenew: autoRenew,
          );
          if (mounted && !cubit.isClosed) {
            TSnackBarHelper.showSuccess(
              context,
              message: l10n.plansActivated(package.plan.label(l10n)),
            );
          }
        } on PlanActionException catch (error) {
          if (!mounted || cubit.isClosed) return;
          if (error.code == PlanActionException.notEnoughCredits) {
            final missing =
                (error.details['missing'] as num?)?.toInt() ?? quote.amount;
            await _topUp(cubit, missing);
            return;
          }
          TSnackBarHelper.showInfo(context, message: _actionError(l10n, error));
        } catch (_) {
          if (mounted && !cubit.isClosed) {
            TSnackBarHelper.showError(context, message: l10n.plansActionError);
          }
        }
      case PlanCheckoutVnpay(
        periodMonths: final quotedPeriod,
        autoRenew: final autoRenew,
      ):
        await _payByVnpay(cubit, package, quotedPeriod, autoRenew);
      case null:
        break;
    }
  }

  /// Tạo đơn VNPAY cho gói rồi mở trang thanh toán VNPAY; VNPAY xác nhận thì
  /// máy chủ kích hoạt gói, quay lại thì tải lại gói hiện tại
  Future<void> _payByVnpay(
    PlansCubit cubit,
    PlanPackage package,
    int periodMonths,
    bool autoRenew,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final String? orderId;
    try {
      orderId = await cubit.repository.subscribeVnpay(
        package.id,
        periodMonths: periodMonths,
        autoRenew: autoRenew,
      );
    } on PlanActionException catch (error) {
      if (mounted && !cubit.isClosed) {
        TSnackBarHelper.showInfo(context, message: _actionError(l10n, error));
      }
      return;
    } catch (_) {
      if (mounted && !cubit.isClosed) {
        TSnackBarHelper.showError(context, message: l10n.plansActionError);
      }
      return;
    }
    if (!mounted || cubit.isClosed) return;
    final result = orderId == null
        ? true
        : await context.push<Object?>(
            CreditTopupView.location(orderId: orderId, openPayment: true),
          );
    if (!mounted || cubit.isClosed) return;
    // Đơn hết hạn, người dùng bấm "Tạo đơn mới": tạo đơn VNPAY mới cho cùng gói, kỳ
    // và tự gia hạn (giá tính lại lúc tạo)
    if (result == CreditTopupView.renewResult) {
      return _payByVnpay(cubit, package, periodMonths, autoRenew);
    }
    final paid = result == true;
    await cubit.load(showLoading: false);
    if (paid && mounted && !cubit.isClosed) {
      TSnackBarHelper.showSuccess(
        context,
        message: l10n.plansActivated(package.plan.label(l10n)),
      );
    }
  }

  /// Đổi kỳ sau (tự gia hạn / hẹn hạ gói); lỗi nghiệp vụ hiện dạng thông báo
  Future<void> _renewal({
    required bool autoRenew,
    String? packageId,
    int? periodMonths,
  }) async {
    final cubit = context.read<PlansCubit>();
    if (_busy || cubit.isClosed) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      await cubit.setRenewal(
        autoRenew: autoRenew,
        packageId: packageId,
        periodMonths: periodMonths,
      );
      if (mounted) {
        TSnackBarHelper.showSuccess(context, message: l10n.plansRenewalSaved);
      }
    } on PlanActionException catch (error) {
      if (mounted) {
        TSnackBarHelper.showInfo(context, message: _actionError(l10n, error));
      }
    } catch (_) {
      if (mounted) {
        TSnackBarHelper.showError(context, message: l10n.plansActionError);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Hạ gói: xác nhận rồi hẹn [package] (Miễn phí = tắt tự gia hạn) từ ngày
  /// gói hiện tại hết hạn
  Future<void> _downgrade(PlanPackage package) async {
    final state = context.read<PlansCubit>().state;
    final current = state.current;
    if (_busy || current == null || current.endsAt == null) return;
    final l10n = AppLocalizations.of(context)!;
    final name = package.plan.label(l10n);
    final date = DateFormat('dd/MM/yyyy').format(current.endsAt!);
    final discount = current.businessDiscountPercent.clamp(0, 100);
    final price =
        (package.creditsForPeriod(state.periodMonths) * (100 - discount) +
            99) ~/
        100;
    final confirmed = await showAppGlassSheet<bool>(
      context,
      title: l10n.plansDowngradeTitle(name),
      icon: AppIcons.calendar,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              package.isPersonal
                  ? l10n.plansDowngradeFreeBody(
                      current.package.plan.label(l10n),
                      date,
                    )
                  : l10n.plansDowngradeBody(
                      current.package.plan.label(l10n),
                      date,
                      name,
                      l10n.plansCredits(price),
                    ),
              style: const TextStyle(
                fontSize: 14,
                height: 1.45,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: AppSecondaryActionButton(
                    label: l10n.cancel,
                    onPressed: () => Navigator.of(sheetContext).pop(false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppPrimaryActionButton(
                    key: const ValueKey('plan-downgrade-confirm'),
                    label: l10n.plansDowngrade,
                    onPressed: () => Navigator.of(sheetContext).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) return;
    await _renewal(
      autoRenew: !package.isPersonal,
      packageId: package.isPersonal ? null : package.id,
      periodMonths: package.isPersonal ? null : state.periodMonths,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppGlassBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: isDesktopLayout(context)
                    ? EdgeInsets.zero
                    : const EdgeInsets.only(top: 6, bottom: 8),
                child: AppPageTitleRow(
                  title: l10n.plansTitle,
                  subtitle: l10n.plansSubtitle,
                  onBack: _back,
                ),
              ),
              Expanded(
                child: BlocBuilder<PlansCubit, PlansState>(
                  builder: (context, state) => switch (state.status) {
                    PlansStatus.loading => const Center(
                      child: AppLoadingIndicator(),
                    ),
                    PlansStatus.failure => AppLoadErrorView(
                      title: l10n.plansLoadError,
                      onRetry: context.read<PlansCubit>().load,
                    ),
                    PlansStatus.ready => AppPullToRefresh(
                      onRefresh: () =>
                          context.read<PlansCubit>().load(showLoading: false),
                      child: _PlanList(
                        state: state,
                        busy: _busy,
                        onChoose: _choose,
                        onDowngrade: _downgrade,
                        onAutoRenew: (value) => _renewal(autoRenew: value),
                        onKeepCurrent: () => _renewal(
                          autoRenew: true,
                          packageId: state.current?.package.id,
                          periodMonths: state.current?.periodMonths,
                        ),
                        onPeriod: context.read<PlansCubit>().selectPeriod,
                      ),
                    ),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanList extends StatelessWidget {
  const _PlanList({
    required this.state,
    required this.busy,
    required this.onChoose,
    required this.onDowngrade,
    required this.onAutoRenew,
    required this.onKeepCurrent,
    required this.onPeriod,
  });

  final PlansState state;
  final bool busy;
  final ValueChanged<PlanPackage> onChoose;

  /// Hẹn hạ gói khi gói hiện tại hết hạn (Miễn phí = tắt tự gia hạn)
  final ValueChanged<PlanPackage> onDowngrade;
  final ValueChanged<bool> onAutoRenew;

  /// Bỏ hẹn hạ / đổi gói, gia hạn đúng gói đang dùng
  final VoidCallback onKeepCurrent;
  final ValueChanged<int> onPeriod;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final desktop = isDesktopLayout(context);
    final yearly = state.periodMonths == 12;
    final current = state.current;
    final active = current != null && current.isActiveAt(DateTime.now())
        ? current
        : null;
    final renewal = active?.renewal;
    // Gói đã hẹn cho kỳ sau: gói thấp hơn đã hẹn, hoặc Miễn phí khi tắt tự gia hạn
    bool scheduled(PlanPackage package) =>
        renewal != null &&
        (package.isPersonal
            ? !renewal.autoRenew
            : renewal.autoRenew &&
                  renewal.changed &&
                  renewal.packageId == package.id);
    // Gói Miễn phí đứng đầu để đối chiếu: giá 0; đang có gói thì "Hạ gói" là
    // tắt tự gia hạn
    final free = state.packages.where((package) => package.isPersonal);
    final packages = state.packages
        .where((package) => !package.isPersonal)
        .toList();
    var anyUnavailable = false;
    final columns = [
      for (final package in free.take(1))
        PlanColumn(
          package: package,
          price: '0',
          isCurrent: false,
          actionLabel: active == null
              ? null
              : scheduled(package)
              ? l10n.plansScheduled
              : l10n.plansDowngrade,
          onAction: active == null || scheduled(package) || busy
              ? null
              : () => onDowngrade(package),
        ),
      for (final package in packages)
        () {
          final isCurrent = active?.package.id == package.id;
          final lower =
              active != null &&
              !isCurrent &&
              package.priorityLevel <= active.package.priorityLevel;
          final price = package.creditsForPeriod(state.periodMonths);
          final unavailable = price <= 0;
          anyUnavailable |= unavailable;
          final booked = lower && scheduled(package);
          return PlanColumn(
            package: package,
            price: unavailable
                ? '—'
                : NumberFormat.decimalPattern(locale).format(price),
            isCurrent: isCurrent,
            actionLabel: isCurrent
                ? l10n.plansRenew
                : active == null
                ? l10n.plansBuy
                : booked
                ? l10n.plansScheduled
                : lower
                ? l10n.plansDowngrade
                : l10n.plansUpgrade,
            onAction: booked || unavailable || busy
                ? null
                : lower
                ? () => onDowngrade(package)
                : () => onChoose(package),
          );
        }(),
    ];
    final professionalDiscount = current?.businessDiscountPercent ?? 0;
    final chips = [
      if (yearly) _InfoChip(icon: AppIcons.coin, label: l10n.plansYearValue),
      if (professionalDiscount > 0)
        _InfoChip(
          icon: AppIcons.verified,
          label: l10n.plansProfessionalDiscount(professionalDiscount),
        ),
      if (active != null)
        _InfoChip(
          icon: AppIcons.calendar,
          label:
              '${l10n.plansCurrent}: ${active.package.plan.label(l10n)} · '
              '${l10n.plansCurrentUntil(DateFormat('dd/MM/yyyy').format(active.endsAt!))}',
        ),
    ];
    return ListView(
      key: const ValueKey('business-plan-list'),
      padding: desktop
          ? const EdgeInsets.fromLTRB(28, 20, 28, 32)
          : const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: SizedBox(
                    width: 240,
                    child: AppSlidingSegmentedControl<int>(
                      key: const ValueKey('business-plan-period'),
                      first: (1, l10n.plansMonth),
                      second: (12, l10n.plansYear),
                      value: state.periodMonths,
                      onChanged: busy ? null : onPeriod,
                    ),
                  ),
                ),
                if (chips.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: chips,
                  ),
                ],
                if (renewal != null) ...[
                  const SizedBox(height: 12),
                  _RenewalPanel(
                    renewal: renewal,
                    busy: busy,
                    onAutoRenew: onAutoRenew,
                    onKeepCurrent: onKeepCurrent,
                  ),
                ],
                const SizedBox(height: 16),
                PlanCompareTable(
                  columns: columns,
                  priceLabel: yearly
                      ? l10n.plansRowPriceYear
                      : l10n.plansRowPriceMonth,
                  priceUnit: yearly
                      ? l10n.plansYearPriceUnit
                      : l10n.plansMonthPriceUnit,
                ),
                if (anyUnavailable) ...[
                  const SizedBox(height: 10),
                  Text(
                    l10n.plansPeriodUnavailable,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                AppGlassContainer(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  showShadow: false,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        AppIcons.info,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.plansNote,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.45,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Kỳ sau của gói đang dùng: công tắc tự gia hạn, dòng ngày / gói / số xu
/// sẽ trừ; đã hẹn hạ gói thì có nút giữ gói hiện tại
class _RenewalPanel extends StatelessWidget {
  const _RenewalPanel({
    required this.renewal,
    required this.busy,
    required this.onAutoRenew,
    required this.onKeepCurrent,
  });

  final PlanRenewal renewal;
  final bool busy;
  final ValueChanged<bool> onAutoRenew;
  final VoidCallback onKeepCurrent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final date = DateFormat('dd/MM/yyyy').format(renewal.renewsAt);
    final name = renewal.plan.label(l10n);
    final price = l10n.plansCredits(renewal.priceCredits);
    final summary = !renewal.autoRenew
        ? l10n.plansRenewalOff(date)
        : renewal.changed
        ? l10n.plansRenewalScheduled(name, date, price)
        : l10n.plansRenewalOn(name, date, price);
    return Column(
      key: const ValueKey('plan-renewal'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSwitchTile(
          key: const ValueKey('plan-renewal-switch'),
          label: l10n.plansAutoRenew,
          subtitle: summary,
          value: renewal.autoRenew,
          onChanged: busy ? (_) {} : onAutoRenew,
        ),
        if (renewal.autoRenew && renewal.changed)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              key: const ValueKey('plan-renewal-keep'),
              onPressed: busy ? null : onKeepCurrent,
              child: Text(l10n.plansRenewalCancel),
            ),
          ),
      ],
    );
  }
}

/// Thẻ nhỏ thông tin ưu đãi / gói hiện tại phía trên bảng
class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: AppColors.actionSoft,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.actionPrimary),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: AppColors.actionPrimaryDark,
            ),
          ),
        ),
      ],
    ),
  );
}
