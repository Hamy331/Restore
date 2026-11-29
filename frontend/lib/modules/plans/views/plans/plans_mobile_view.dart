import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:restore/data/models/enums/subscription_plan.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/modules/credits/views/credit_topup/credit_topup_view.dart';
import 'package:restore/shared/widgets/app_load_error_view.dart';
import 'package:restore/shared/widgets/app_page_header.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';
import 'package:restore/shared/widgets/glass/app_glass_background.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';
import 'package:restore/shared/widgets/loading/app_pull_to_refresh.dart';

import '../../bloc/plans_cubit.dart';
import '../../bloc/plans_state.dart';
import '../../models/plan_package.dart';
import 'widgets/plan_card.dart';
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
      case PlanCheckoutPay(periodMonths: final quotedPeriod):
        try {
          await cubit.subscribe(package.id, periodMonths: quotedPeriod);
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
      case null:
        break;
    }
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
    required this.onPeriod,
  });

  final PlansState state;
  final bool busy;
  final ValueChanged<PlanPackage> onChoose;
  final ValueChanged<int> onPeriod;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _build(context, constraints.maxWidth),
  );

  Widget _build(BuildContext context, double maxWidth) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final desktop = isDesktopLayout(context);
    final padding = desktop
        ? const EdgeInsets.fromLTRB(28, 20, 28, 32)
        : const EdgeInsets.fromLTRB(16, 4, 16, 32);
    final width = maxWidth - padding.horizontal;
    final columns = width >= 1040 ? 4 : (width >= 640 ? 2 : 1);
    final current = state.current;
    final active = current != null && current.isActiveAt(DateTime.now())
        ? current
        : null;
    final packages = [...state.packages];
    if (!packages.any((package) => package.isPersonal) &&
        current?.package.isPersonal == true) {
      packages.insert(0, current!.package);
    }
    final cards = <Widget>[
      if (!packages.any((package) => package.isPersonal))
        PlanCard(
          key: const ValueKey('business-plan-PERSONAL'),
          plan: SubscriptionPlan.personal,
          title: l10n.plansFreeBusiness,
          priceAmount: '0',
          priceUnit: l10n.plansFreeForever,
          isCurrent: active == null,
          fillHeight: columns > 1,
          benefits: [
            l10n.plansPersonalBenefitFree,
            l10n.plansPersonalBenefitPay,
          ],
        ),
      for (final package in packages)
        _card(l10n, locale, package, active, columns > 1),
    ];
    final professionalDiscount = current?.businessDiscountPercent ?? 0;
    return ListView(
      key: const ValueKey('business-plan-list'),
      padding: padding,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: SegmentedButton<int>(
            key: const ValueKey('business-plan-period'),
            segments: [
              ButtonSegment(value: 1, label: Text(l10n.plansMonth)),
              ButtonSegment(value: 12, label: Text(l10n.plansYear)),
            ],
            selected: {state.periodMonths},
            onSelectionChanged: busy
                ? null
                : (selection) => onPeriod(selection.single),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.plansAllCategories,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        if (state.periodMonths == 12) ...[
          const SizedBox(height: 4),
          Text(
            l10n.plansYearValue,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryDark,
            ),
          ),
        ],
        if (professionalDiscount > 0) ...[
          const SizedBox(height: 4),
          Text(
            l10n.plansProfessionalDiscount(professionalDiscount),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryDark,
            ),
          ),
        ],
        if (active != null) ...[
          const SizedBox(height: 12),
          Text(
            '${l10n.plansCurrent}: ${active.package.plan.label(l10n)} · '
            '${l10n.plansCurrentUntil(DateFormat('dd/MM/yyyy').format(active.endsAt!))}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryDark,
            ),
          ),
        ],
        const SizedBox(height: 16),
        for (var start = 0; start < cards.length; start += columns) ...[
          if (start > 0) const SizedBox(height: 12),
          if (columns == 1)
            cards[start]
          else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var offset = 0; offset < columns; offset++) ...[
                    if (offset > 0) const SizedBox(width: 16),
                    Expanded(
                      child: start + offset < cards.length
                          ? cards[start + offset]
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
        ],
        const SizedBox(height: 16),
        Text(
          l10n.plansNote,
          style: const TextStyle(
            fontSize: 12,
            height: 1.45,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _card(
    AppLocalizations l10n,
    String locale,
    PlanPackage package,
    CurrentPlan? active,
    bool fillHeight,
  ) {
    final free = package.isPersonal;
    final isCurrent = free ? active == null : active?.package.id == package.id;
    final lower =
        active != null &&
        !isCurrent &&
        package.priorityLevel <= active.package.priorityLevel;
    final price = package.creditsForPeriod(state.periodMonths);
    final unavailable = !free && price <= 0;
    final multiplier = NumberFormat(
      '0.##',
      locale,
    ).format(package.quotaMultiplierPercent / 100);
    final extraDaysPercent = package.freeDaysPercent - 100;
    return PlanCard(
      key: ValueKey('business-plan-${package.tier}'),
      plan: package.plan,
      title: free ? l10n.plansFreeBusiness : package.plan.label(l10n),
      priceAmount: unavailable
          ? '—'
          : NumberFormat.decimalPattern(locale).format(price),
      priceUnit: free
          ? l10n.plansFreeForever
          : state.periodMonths == 12
          ? l10n.plansYearPriceUnit
          : l10n.plansMonthPriceUnit,
      isCurrent: isCurrent,
      fillHeight: fillHeight,
      benefits: [
        l10n.plansBenefitQuota(multiplier),
        l10n.plansBenefitDrafts(package.draftLimit),
        l10n.plansBenefitExtraListingDiscount(
          package.extraListingDiscountPercent,
        ),
        l10n.plansBenefitBoostDiscount(package.boostDiscountPercent),
        l10n.plansBenefitSpotlightDiscount(package.spotlightDiscountPercent),
        if (extraDaysPercent > 0)
          l10n.plansBenefitDisplayDays(extraDaysPercent)
        else
          l10n.plansBenefitNoExtraDays,
        l10n.plansBenefitExtendDiscount(package.extendDiscountPercent),
      ],
      actionLabel: free
          ? null
          : isCurrent
          ? l10n.plansRenew
          : active == null
          ? l10n.plansBuy
          : lower
          ? l10n.plansDowngrade
          : l10n.plansUpgrade,
      onAction: free || lower || unavailable || busy
          ? null
          : () => onChoose(package),
      lockedHint: free
          ? null
          : unavailable
          ? l10n.plansPeriodUnavailable
          : lower
          ? l10n.plansLowerLocked
          : null,
    );
  }
}
