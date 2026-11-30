import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/modules/credits/utils/credit_format.dart';
import 'package:restore/modules/credits/views/credit_topup/credit_topup_view.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';
import 'package:restore/shared/widgets/app_load_error_view.dart';
import 'package:restore/shared/widgets/app_page_header.dart';
import 'package:restore/shared/widgets/glass/app_glass_background.dart';
import 'package:restore/shared/widgets/glass/app_glass_container.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';
import 'package:restore/shared/widgets/loading/app_pull_to_refresh.dart';

import '../../bloc/professional_cubit.dart';
import '../../models/professional_subscription.dart';

class ProfessionalMobileView extends StatefulWidget {
  const ProfessionalMobileView({super.key});

  @override
  State<ProfessionalMobileView> createState() => _ProfessionalMobileViewState();
}

class _ProfessionalMobileViewState extends State<ProfessionalMobileView> {
  bool _acting = false;

  void _back() => context.canPop() ? context.pop() : context.go('/my-shop');

  Future<void> _openAndRefresh(String location) async {
    final cubit = context.read<ProfessionalCubit>();
    await context.push(location);
    if (mounted && !cubit.isClosed) await cubit.load(showLoading: false);
  }

  Future<void> _pay() async {
    final cubit = context.read<ProfessionalCubit>();
    final state = cubit.state;
    final quote = state.quote;
    if (_acting || !state.canPay || quote == null) return;
    if (state.subscription?.shopApproved != true) return;
    setState(() => _acting = true);
    final l10n = AppLocalizations.of(context)!;
    try {
      if (!quote.enough) {
        await _openAndRefresh(CreditTopupView.location(need: quote.missing));
        return;
      }
      final paid = await cubit.subscribe();
      if (paid && mounted && !cubit.isClosed) {
        TSnackBarHelper.showSuccess(
          context,
          message: l10n.professionalPaymentDone,
        );
      }
    } on ProfessionalActionException catch (error) {
      if (!mounted || cubit.isClosed) return;
      if (error.code == ProfessionalActionException.notEnoughCredits) {
        final missing =
            (error.details['missing'] as num?)?.toInt() ?? quote.amount;
        await _openAndRefresh(CreditTopupView.location(need: missing));
        return;
      }
      final message = switch (error.code) {
        ProfessionalActionException.shopNotApproved =>
          l10n.professionalApprovalRequired,
        ProfessionalActionException.invalidMonths =>
          l10n.professionalInvalidMonths,
        _ => error.message ?? l10n.professionalPaymentError,
      };
      TSnackBarHelper.showInfo(context, message: message);
      if (error.code == ProfessionalActionException.invalidMonths) {
        await cubit.load(showLoading: false);
      }
    } catch (_) {
      if (mounted && !cubit.isClosed) {
        TSnackBarHelper.showError(
          context,
          message: l10n.professionalPaymentError,
        );
      }
    } finally {
      if (mounted) setState(() => _acting = false);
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
              AppPageTitleRow(title: l10n.professionalTitle, onBack: _back),
              Expanded(
                child: BlocBuilder<ProfessionalCubit, ProfessionalState>(
                  builder: (context, state) {
                    final cubit = context.read<ProfessionalCubit>();
                    if (state.status == ProfessionalLoadStatus.loading) {
                      return const Center(child: AppLoadingIndicator());
                    }
                    if (state.status == ProfessionalLoadStatus.failure ||
                        state.subscription == null) {
                      return AppLoadErrorView(
                        title: l10n.professionalLoadError,
                        onRetry: cubit.load,
                      );
                    }
                    return AppPullToRefresh(
                      onRefresh: () => cubit.load(showLoading: false),
                      child: ListView(
                        key: const ValueKey('professional-page-list'),
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                        children: [
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 680),
                              child: _content(context, state),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, ProfessionalState state) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ProfessionalCubit>();
    final subscription = state.subscription!;
    final config = subscription.config!;
    final quote = state.quote;
    final busy = _acting || state.paying || state.refreshing;
    final approved =
        subscription.shopApproved &&
        state.errorCode != ProfessionalActionException.shopNotApproved;
    final now = DateTime.now();
    final statusNow = subscription.statusAt(now);
    String date(DateTime value) =>
        DateFormat('dd/MM/yyyy').format(value.toLocal());
    final status = statusNow == ProfessionalStatus.trial
        ? l10n.professionalTrialRemaining(subscription.trialDaysLeftAt(now))
        : statusNow == ProfessionalStatus.paid
        ? l10n.professionalPaidUntil(
            date(subscription.paidUntil ?? subscription.endsAt!),
          )
        : statusNow != ProfessionalStatus.none
        ? l10n.professionalExpiredPersonal
        : l10n.professionalPersonalAccount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppGlassContainer(
          key: const ValueKey('professional-current-status'),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                status,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (subscription.paidUntil != null &&
                  statusNow == ProfessionalStatus.trial) ...[
                const SizedBox(height: 6),
                Text(l10n.professionalPaidUntil(date(subscription.paidUntil!))),
              ],
              const SizedBox(height: 8),
              Text(l10n.professionalBusinessSeparate),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (!approved) ...[
          Text(l10n.professionalApprovalRequired),
          const SizedBox(height: 10),
          AppPrimaryActionButton(
            key: const ValueKey('professional-shop-approval'),
            label: l10n.professionalOpenShop,
            icon: AppIcons.store,
            onPressed: busy ? null : () => _openAndRefresh('/my-shop'),
          ),
          const SizedBox(height: 16),
        ],
        AppGlassContainer(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                subscription.status == ProfessionalStatus.expired
                    ? l10n.professionalRenew
                    : l10n.professionalPrepayTitle,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.professionalMonthlyPrice(
                  CreditFormat.vnd(context, config.monthlyPrice),
                ),
              ),
              Text(l10n.professionalTrialPolicy(config.trialDays)),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                key: ValueKey(
                  'professional-months-${config.minMonths}-${config.maxMonths}-${state.months}',
                ),
                initialValue: state.months,
                decoration: InputDecoration(
                  labelText: l10n.professionalMonthsLabel,
                  helperText: l10n.professionalMonthsRange(
                    config.minMonths,
                    config.maxMonths,
                  ),
                  helperMaxLines: 2,
                ),
                items: [
                  for (
                    var months = config.minMonths;
                    months <= config.maxMonths;
                    months++
                  )
                    DropdownMenuItem(
                      value: months,
                      child: Text(l10n.profMonths(months)),
                    ),
                ],
                onChanged: busy || state.paymentUncertain
                    ? null
                    : (months) {
                        if (months != null) cubit.selectMonths(months);
                      },
              ),
              const SizedBox(height: 12),
              Text(l10n.professionalTrialPrepayHint),
              const SizedBox(height: 12),
              if (state.quoting)
                const Center(child: AppLoadingIndicator())
              else if (state.errorCode != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(switch (state.errorCode) {
                      ProfessionalActionException.invalidMonths =>
                        l10n.professionalInvalidMonths,
                      ProfessionalActionException.shopNotApproved =>
                        l10n.professionalApprovalRequired,
                      _ => l10n.professionalQuoteError,
                    }, style: const TextStyle(color: AppColors.error)),
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => cubit.load(showLoading: false),
                      child: Text(l10n.professionalQuoteRetry),
                    ),
                  ],
                )
              else if (quote != null) ...[
                _Line(l10n.professionalStartsAt, date(quote.startsAt)),
                _Line(l10n.professionalEndsAt, date(quote.endsAt)),
                _Line(l10n.plansCheckoutTotal, l10n.plansCredits(quote.amount)),
                const SizedBox(height: 8),
                Text(
                  quote.enough
                      ? l10n.postingPayBalance(quote.available)
                      : '${l10n.postingPayBalance(quote.available)} · '
                            '${l10n.postingPayMissing(quote.missing)}',
                  style: TextStyle(
                    color: quote.enough
                        ? AppColors.primaryDark
                        : AppColors.error,
                  ),
                ),
              ],
              if (approved) ...[
                const SizedBox(height: 16),
                AppPrimaryActionButton(
                  key: const ValueKey('professional-pay'),
                  label: quote == null
                      ? l10n.professionalActivate
                      : !quote.enough
                      ? l10n.postingTopUp
                      : l10n.plansPay(quote.amount),
                  icon: AppIcons.wallet,
                  isLoading: state.paying,
                  onPressed: busy || !state.canPay ? null : _pay,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 12),
        Flexible(child: Text(value, textAlign: TextAlign.end)),
      ],
    ),
  );
}
