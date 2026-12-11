import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/routes/profile_path.dart';
import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/auth/bloc/auth/auth_bloc.dart';
import 'package:restore/features/auth/bloc/auth/auth_state.dart';
import 'package:restore/features/credits/utils/credit_format.dart';
import 'package:restore/features/credits/views/credit_topup/credit_topup_view.dart';
import 'package:restore/features/feeds/views/feeds/feeds_view.dart';
import 'package:restore/features/insights/views/insights/insights_view.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';
import 'package:restore/shared/widgets/app_dropdown_menu.dart';
import 'package:restore/shared/widgets/app_option_sheet.dart';
import 'package:restore/shared/widgets/app_load_error_view.dart';
import 'package:restore/shared/widgets/app_page_header.dart';
import 'package:restore/shared/widgets/glass/app_glass_background.dart';
import 'package:restore/shared/widgets/glass/app_glass_container.dart';
import 'package:restore/shared/widgets/listing/listing_partner_badge.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';
import 'package:restore/shared/widgets/loading/app_pull_to_refresh.dart';

import '../../bloc/professional_cubit.dart';
import '../../models/professional.dart';

/// Các bước của trang: ai chưa từng có tài khoản chuyên nghiệp đi từ [fit];
/// ai đã có (còn hạn hoặc hết hạn) vào thẳng [checkout] để gia hạn.
enum ProfessionalStep { fit, benefits, checkout, success }

class ProfessionalMobileView extends StatefulWidget {
  const ProfessionalMobileView({super.key});

  @override
  State<ProfessionalMobileView> createState() => _ProfessionalMobileViewState();
}

class _ProfessionalMobileViewState extends State<ProfessionalMobileView> {
  bool _acting = false;
  ProfessionalStep? _step;

  /// Đã ghi nhận đồng ý hợp đồng một lần cho lượt mở trang này
  bool _agreed = false;

  ProfessionalStep _current(ProfessionalState state) =>
      _step ??
      (state.subscription?.status == ProfessionalStatus.none
          ? ProfessionalStep.fit
          : ProfessionalStep.checkout);

  void _go(ProfessionalStep step) => setState(() => _step = step);

  void _back() {
    final state = context.read<ProfessionalCubit>().state;
    switch (_current(state)) {
      case ProfessionalStep.benefits:
        return _go(ProfessionalStep.fit);
      case ProfessionalStep.checkout
          when state.subscription?.status == ProfessionalStatus.none &&
              !state.paying:
        return _go(ProfessionalStep.benefits);
      default:
        context.canPop() ? context.pop() : context.go('/account');
    }
  }

  /// Người gia hạn vào thẳng bước thanh toán: dòng "Khi thanh toán, bạn đồng ý…"
  /// thay cho ô tick, nên ghi nhận đồng ý ngay khi trang sẵn sàng.
  void _agreeOnce(ProfessionalState state) {
    if (_agreed || state.status != ProfessionalLoadStatus.ready) return;
    if (_current(state) != ProfessionalStep.checkout) return;
    _agreed = true;
    if (!state.termsAccepted) {
      context.read<ProfessionalCubit>().acceptTerms(true);
    }
  }

  void _startCheckout() {
    _agreed = true;
    context.read<ProfessionalCubit>().acceptTerms(true);
    _go(ProfessionalStep.checkout);
  }

  Future<void> _openAndRefresh(String location) async {
    final cubit = context.read<ProfessionalCubit>();
    await context.push(location);
    if (mounted && !cubit.isClosed) await cubit.load(showLoading: false);
  }

  Future<void> _showContract({bool askAgree = false}) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ProfessionalCubit>();
    final agreed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        key: const ValueKey('professional-contract'),
        title: Text(l10n.professionalContractTitle),
        content: SingleChildScrollView(
          child: Text(
            l10n.professionalContractTerms,
            style: const TextStyle(height: 1.5),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(askAgree ? l10n.cancel : l10n.close),
          ),
          if (askAgree)
            FilledButton(
              key: const ValueKey('professional-accept-terms'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.professionalAgreeAction),
            ),
        ],
      ),
    );
    if (agreed == true && mounted && !cubit.isClosed) cubit.acceptTerms(true);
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
      if (paid && mounted && !cubit.isClosed) _go(ProfessionalStep.success);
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
          child: BlocConsumer<ProfessionalCubit, ProfessionalState>(
            listener: (context, state) => _agreeOnce(state),
            builder: (context, state) {
              final cubit = context.read<ProfessionalCubit>();
              final step = _current(state);
              final Widget body;
              if (state.status == ProfessionalLoadStatus.loading) {
                body = const Center(child: AppLoadingIndicator());
              } else if (state.status == ProfessionalLoadStatus.failure ||
                  state.subscription == null) {
                body = AppLoadErrorView(
                  title: l10n.professionalLoadError,
                  onRetry: cubit.load,
                );
              } else {
                body = AppPullToRefresh(
                  onRefresh: () => cubit.load(showLoading: false),
                  child: ListView(
                    key: const ValueKey('professional-page-list'),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                    children: [
                      Center(
                        child: ConstrainedBox(
                          // Desktop: thẻ rộng 560 ở giữa như dialog trên thiết kế
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: AppGlassContainer(
                            padding: const EdgeInsets.all(20),
                            child: switch (step) {
                              ProfessionalStep.fit => _fit(context),
                              ProfessionalStep.benefits => _benefits(
                                context,
                                state,
                              ),
                              ProfessionalStep.checkout => _checkout(
                                context,
                                state,
                              ),
                              ProfessionalStep.success => _success(
                                context,
                                state,
                              ),
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children: [
                  AppPageTitleRow(
                    title: switch (step) {
                      ProfessionalStep.benefits =>
                        l10n.professionalBenefitsTitle,
                      ProfessionalStep.checkout
                          when state.subscription?.status ==
                              ProfessionalStatus.none =>
                        l10n.professionalPrepayTitle,
                      _ => l10n.professionalTitle,
                    },
                    onBack: _back,
                  ),
                  Expanded(child: body),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _fit(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      key: const ValueKey('professional-step-fit'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.professionalActivate, style: _titleStyle),
        const SizedBox(height: 16),
        const _Illustration(),
        const SizedBox(height: 20),
        Text(
          l10n.professionalFitHeading,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        for (final item in [
          l10n.professionalFitResell,
          l10n.professionalFitNewItems,
          l10n.professionalFitVolume,
          l10n.professionalFitRegistered,
          l10n.professionalFitElsewhere,
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  AppIcons.checkCircle,
                  size: 20,
                  color: AppColors.actionPrimary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(item, style: const TextStyle(height: 1.4)),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        AppPrimaryActionButton(
          key: const ValueKey('professional-see-benefits'),
          label: l10n.professionalSeeBenefits,
          onPressed: () => _go(ProfessionalStep.benefits),
        ),
      ],
    );
  }

  Widget _benefits(BuildContext context, ProfessionalState state) {
    final l10n = AppLocalizations.of(context)!;
    final config = state.subscription!.config!;
    return Column(
      key: const ValueKey('professional-step-benefits'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final items = [
              _Benefit(
                AppIcons.pro,
                l10n.professionalPerkBadgeTitle,
                l10n.professionalPerkBadgeBody,
              ),
              _Benefit(
                AppIcons.stats,
                l10n.professionalPerkInsightsTitle,
                l10n.professionalPerkInsightsBody,
              ),
              _Benefit(
                AppIcons.megaphone,
                l10n.professionalPerkReachTitle,
                l10n.professionalPerkReachBody,
              ),
              _Benefit(
                AppIcons.verified,
                l10n.professionalPerkPartnerTitle,
                l10n.professionalPerkPartnerBody,
              ),
            ];
            // Rộng (dialog desktop) thì xếp lưới 2 cột như khung 3
            final columns = constraints.maxWidth >= 480 ? 2 : 1;
            final width = (constraints.maxWidth - (columns - 1) * 16) / columns;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final item in items) SizedBox(width: width, child: item),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.actionSoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.professionalPriceLine(
                  CreditFormat.vnd(context, config.monthlyPrice),
                  config.minMonths,
                ),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.actionPrimaryDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.professionalPriceNote,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _ContractLine(
          template: l10n.professionalAgreeOnContinue,
          onOpen: () => _showContract(),
        ),
        const SizedBox(height: 12),
        AppPrimaryActionButton(
          key: const ValueKey('professional-start'),
          label: l10n.professionalActivate,
          onPressed: _startCheckout,
        ),
      ],
    );
  }

  Widget _checkout(BuildContext context, ProfessionalState state) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ProfessionalCubit>();
    final subscription = state.subscription!;
    final config = subscription.config!;
    final quote = state.quote;
    final busy = _acting || state.paying || state.refreshing;
    final statusNow = subscription.statusAt(DateTime.now());
    final renewing = subscription.status != ProfessionalStatus.none;
    return Column(
      key: const ValueKey('professional-step-checkout'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (renewing) ...[
          Container(
            key: const ValueKey('professional-current-status'),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.fill,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ProfessionalBadge(labeled: true),
                const SizedBox(height: 8),
                Text(
                  statusNow == ProfessionalStatus.active
                      ? l10n.professionalPaidUntil(_date(subscription.endsAt!))
                      : l10n.professionalExpiredPersonal,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.professionalRenew, style: _titleStyle),
          const SizedBox(height: 12),
        ],
        AppDropdownField<int>(
          key: const ValueKey('professional-months'),
          label: l10n.professionalMonthsLabel,
          helperText: l10n.professionalMonthsHint(
            CreditFormat.vnd(context, config.monthlyPrice),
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
          onChanged: busy || state.paymentUncertain ? null : cubit.selectMonths,
        ),
        const SizedBox(height: 16),
        if (state.quoting)
          const Center(child: AppLoadingIndicator())
        else if (state.errorCode != null &&
            state.errorCode != ProfessionalActionException.termsNotAccepted)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                state.errorCode == ProfessionalActionException.invalidMonths
                    ? l10n.professionalInvalidMonths
                    : l10n.professionalQuoteError,
                style: const TextStyle(color: AppColors.error),
              ),
              TextButton(
                onPressed: busy ? null : () => cubit.load(showLoading: false),
                child: Text(l10n.professionalQuoteRetry),
              ),
            ],
          )
        else if (quote != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _Line(l10n.professionalStartsAt, _date(quote.startsAt)),
                _Line(l10n.professionalEndsAt, _date(quote.endsAt)),
                const Divider(height: 12, color: AppColors.border),
                _Line(
                  l10n.plansCheckoutTotal,
                  l10n.plansCredits(quote.amount),
                  strong: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _Wallet(quote: quote),
        ],
        const SizedBox(height: 16),
        if (state.termsAccepted)
          _ContractLine(
            template: renewing
                ? l10n.professionalAgreeOnPay
                : l10n.professionalAgreed,
            onOpen: () => _showContract(),
          )
        else
          // Server báo hợp đồng đã đổi phiên bản: đọc và đồng ý lại
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.professionalTermsRequired,
                style: const TextStyle(fontSize: 13, color: AppColors.error),
              ),
              AppLinkButton(
                label: l10n.professionalReviewContract,
                onPressed: busy ? null : () => _showContract(askAgree: true),
              ),
            ],
          ),
        const SizedBox(height: 12),
        AppPrimaryActionButton(
          key: const ValueKey('professional-pay'),
          label: quote == null
              ? l10n.professionalActivate
              : !quote.enough
              ? l10n.professionalTopUp(quote.missing)
              : l10n.plansPay(quote.amount),
          icon: AppIcons.coin,
          isLoading: state.paying,
          onPressed: busy || !state.canPay ? null : _pay,
        ),
      ],
    );
  }

  Widget _success(BuildContext context, ProfessionalState state) {
    final l10n = AppLocalizations.of(context)!;
    final endsAt = state.subscription?.endsAt;
    return Column(
      key: const ValueKey('professional-step-success'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppColors.actionSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              AppIcons.pro,
              size: 34,
              color: AppColors.actionPrimary,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.professionalPaymentDone,
          textAlign: TextAlign.center,
          style: _titleStyle,
        ),
        const SizedBox(height: 8),
        if (endsAt != null)
          Text(
            l10n.professionalSuccessBody(_date(endsAt)),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
          ),
        const SizedBox(height: 12),
        const Center(child: ProfessionalBadge(labeled: true)),
        const SizedBox(height: 20),
        Text(
          l10n.professionalStartWith,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        _Shortcut(
          icon: AppIcons.addPhoto,
          label: l10n.professionalStartCover,
          onTap: () => context.push('/account'),
        ),
        _Shortcut(
          icon: AppIcons.stats,
          label: l10n.professionalStartInsights,
          onTap: () => context.push(InsightsView.path),
        ),
        _Shortcut(
          icon: AppIcons.feeds,
          label: l10n.professionalStartFeeds,
          onTap: () => context.push(FeedsView.path),
        ),
        const SizedBox(height: 16),
        AppPrimaryActionButton(
          key: const ValueKey('professional-view-profile'),
          label: l10n.feedViewProfile,
          onPressed: () => context.push(_profileLocation(context)),
        ),
        const SizedBox(height: 10),
        AppSecondaryActionButton(
          key: const ValueKey('professional-done'),
          label: l10n.professionalDone,
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/account'),
        ),
      ],
    );
  }
}

const _titleStyle = TextStyle(
  fontSize: 20,
  fontWeight: FontWeight.w700,
  color: AppColors.textPrimary,
);

String _date(DateTime value) =>
    DateFormat('dd/MM/yyyy').format(value.toLocal());

/// Trang cá nhân của người đang đăng nhập; không có phiên thì về Tài khoản
String _profileLocation(BuildContext context) {
  try {
    final auth = context.read<AuthBloc>().state;
    if (auth is AuthAuthenticated) {
      return profilePath(id: auth.user.id, username: auth.user.username);
    }
  } on ProviderNotFoundException {
    // Màn được mở ngoài cây có AuthBloc (VD trong test)
  }
  return '/account';
}

class _Illustration extends StatelessWidget {
  const _Illustration();

  @override
  Widget build(BuildContext context) => Container(
    height: 132,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      gradient: const LinearGradient(
        colors: [AppColors.actionSoft, Colors.white],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      border: Border.all(color: AppColors.border),
    ),
    alignment: Alignment.center,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const ProfessionalMark(size: 44),
        const SizedBox(height: 10),
        const ProfessionalBadge(labeled: true),
      ],
    ),
  );
}

class _Benefit extends StatelessWidget {
  const _Benefit(this.icon, this.title, this.body);
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.actionSoft,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 20, color: AppColors.actionPrimary),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(
              body,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// Câu có chèn link "Hợp đồng tài khoản chuyên nghiệp" ở chỗ `{contract}`
class _ContractLine extends StatefulWidget {
  const _ContractLine({required this.template, required this.onOpen});
  final String Function(String contract) template;
  final VoidCallback onOpen;

  @override
  State<_ContractLine> createState() => _ContractLineState();
}

class _ContractLineState extends State<_ContractLine> {
  late final _tap = TapGestureRecognizer()..onTap = () => widget.onOpen();

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const mark = '\u0000';
    final parts = widget.template(mark).split(mark);
    return Text.rich(
      key: const ValueKey('professional-contract-line'),
      TextSpan(
        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        children: [
          TextSpan(text: parts.first),
          TextSpan(
            text: l10n.professionalContractTitle,
            recognizer: _tap,
            style: const TextStyle(
              color: AppColors.actionPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (parts.length > 1) TextSpan(text: parts.sublist(1).join()),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

/// Dòng ví: xanh khi đủ xu, đỏ khi thiếu
class _Wallet extends StatelessWidget {
  const _Wallet({required this.quote});
  final ProfessionalQuote quote;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final enough = quote.enough;
    final color = enough ? AppColors.success : AppColors.error;
    return Container(
      key: const ValueKey('professional-wallet'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: enough ? AppColors.successBg : AppColors.errorBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(AppIcons.wallet, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              enough
                  ? l10n.professionalWalletEnough(
                      quote.available,
                      quote.available - quote.amount,
                    )
                  : l10n.professionalWalletShort(
                      quote.available,
                      quote.missing,
                    ),
              style: TextStyle(color: color, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.actionPrimary),
      title: Text(label),
      trailing: const Icon(AppIcons.chevronRight, size: 18),
      onTap: onTap,
    ),
  );
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.strong = false});
  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontWeight: strong ? FontWeight.w700 : FontWeight.w400,
      color: strong ? AppColors.textPrimary : AppColors.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: style.copyWith(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
