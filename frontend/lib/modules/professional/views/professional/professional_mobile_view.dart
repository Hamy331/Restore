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
import 'package:restore/shared/widgets/app_dropdown_menu.dart';
import 'package:restore/shared/widgets/app_option_sheet.dart';
import 'package:restore/shared/widgets/app_load_error_view.dart';
import 'package:restore/shared/widgets/app_page_header.dart';
import 'package:restore/shared/widgets/glass/app_glass_background.dart';
import 'package:restore/shared/widgets/glass/app_glass_container.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';
import 'package:restore/shared/widgets/loading/app_pull_to_refresh.dart';

import '../../bloc/professional_cubit.dart';
import '../../models/professional.dart';
import 'package:restore/shared/widgets/listing/listing_partner_badge.dart';

class ProfessionalMobileView extends StatefulWidget {
  const ProfessionalMobileView({super.key});

  @override
  State<ProfessionalMobileView> createState() => _ProfessionalMobileViewState();
}

class _ProfessionalMobileViewState extends State<ProfessionalMobileView> {
  bool _acting = false;

  void _back() => context.canPop() ? context.pop() : context.go('/account');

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
        ProfessionalActionException.termsNotAccepted =>
          l10n.professionalTermsRequired,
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
    final now = DateTime.now();
    final statusNow = subscription.statusAt(now);
    String date(DateTime value) =>
        DateFormat('dd/MM/yyyy').format(value.toLocal());
    final status = statusNow == ProfessionalStatus.active
        ? l10n.professionalPaidUntil(date(subscription.endsAt!))
        : statusNow == ProfessionalStatus.expired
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
              const ProfessionalBadge(),
              const SizedBox(height: 8),
              Text(
                status,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              for (final benefit in [
                l10n.professionalBenefitBadge,
                l10n.professionalBenefitCover,
                l10n.professionalBenefitFeeds,
                l10n.professionalBenefitInsights,
                l10n.professionalBenefitPartner,
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        AppIcons.check,
                        size: 16,
                        color: AppColors.primaryDark,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(benefit)),
                    ],
                  ),
                ),
              const SizedBox(height: 6),
              Text(
                l10n.professionalBusinessSeparate,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppGlassContainer(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                subscription.status == ProfessionalStatus.none
                    ? l10n.professionalPrepayTitle
                    : l10n.professionalRenew,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.professionalMonthlyPrice(
                  CreditFormat.vnd(context, config.monthlyPrice),
                ),
              ),
              const SizedBox(height: 16),
              AppDropdownField<int>(
                key: const ValueKey('professional-months'),
                label: l10n.professionalMonthsLabel,
                helperText: l10n.professionalMonthsRange(
                  config.minMonths,
                  config.maxMonths,
                ),
                value: state.months,
                options: [
                  for (
                    var months = config.minMonths;
                    months <= config.maxMonths;
                    months++
                  )
                    AppSheetOption(months, l10n.profMonths(months)),
                ],
                onChanged: busy || state.paymentUncertain
                    ? null
                    : cubit.selectMonths,
              ),
              const SizedBox(height: 12),
              Text(l10n.professionalPrepayHint),
              const SizedBox(height: 12),
              if (state.quoting)
                const Center(child: AppLoadingIndicator())
              else if (state.errorCode != null &&
                  state.errorCode !=
                      ProfessionalActionException.termsNotAccepted)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      state.errorCode ==
                              ProfessionalActionException.invalidMonths
                          ? l10n.professionalInvalidMonths
                          : l10n.professionalQuoteError,
                      style: const TextStyle(color: AppColors.error),
                    ),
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
              const SizedBox(height: 16),
              _Contract(
                accepted: state.termsAccepted,
                onChanged: busy ? null : cubit.acceptTerms,
                missing:
                    state.errorCode ==
                    ProfessionalActionException.termsNotAccepted,
              ),
              const SizedBox(height: 16),
              AppPrimaryActionButton(
                key: const ValueKey('professional-pay'),
                label: quote == null
                    ? l10n.professionalActivate
                    : !quote.enough
                    ? l10n.postingTopUp
                    : l10n.plansPay(quote.amount),
                icon: AppIcons.coin,
                isLoading: state.paying,
                onPressed: busy || !state.canPay ? null : _pay,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Hợp đồng người bán Professional (mô phỏng cho khóa luận) và ô đồng ý
class _Contract extends StatelessWidget {
  const _Contract({
    required this.accepted,
    required this.onChanged,
    this.missing = false,
  });

  final bool accepted;
  final ValueChanged<bool>? onChanged;
  final bool missing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      key: const ValueKey('professional-contract'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: missing ? AppColors.error : AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.professionalContractTitle,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.professionalContractTerms,
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Material(
            color: Colors.transparent,
            child: CheckboxListTile(
              key: const ValueKey('professional-accept-terms'),
              value: accepted,
              onChanged: onChanged == null
                  ? null
                  : (value) => onChanged!(value ?? false),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              title: Text(l10n.professionalAgree),
            ),
          ),
          if (missing)
            Text(
              l10n.professionalTermsRequired,
              style: const TextStyle(fontSize: 12.5, color: AppColors.error),
            ),
        ],
      ),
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
