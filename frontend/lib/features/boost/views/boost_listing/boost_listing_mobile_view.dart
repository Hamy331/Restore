import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:flutter/material.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';
import 'package:restore/shared/widgets/desktop/desktop_page_title.dart';
import 'package:restore/shared/widgets/loading/app_pull_to_refresh.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/app_load_error_view.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';

import '../../../credits/utils/credit_format.dart';
import '../../../credits/views/credit_topup/credit_topup_view.dart';
import '../../bloc/boost_listing_cubit.dart';
import '../../models/listing_promotion.dart';
import '../../widgets/listing_placement_view.dart';
import 'widgets/boost_card.dart';
import 'widgets/feature_card.dart';
import 'widgets/promotion_choice.dart';
import 'widgets/promotion_confirm_sheet.dart';
import 'widgets/promotion_header.dart';
import 'widgets/promotion_history.dart';
import 'widgets/promotion_section.dart';

class BoostListingMobileView extends StatelessWidget {
  const BoostListingMobileView({super.key});

  void _close(BuildContext context) {
    final changed = context.read<BoostListingCubit>().state.changed;
    context.canPop() ? context.pop(changed) : context.go('/home');
  }

  Future<void> _topUp(BuildContext context, {int? need}) async {
    final cubit = context.read<BoostListingCubit>();
    await context.push(CreditTopupView.location(need: need));
    await cubit.refresh();
  }

  Future<void> _boost(BuildContext context, ListingPromotion promotion) async {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<BoostListingCubit>();
    final selectedBoost = cubit.selectedBoost;
    if (selectedBoost == null) return;
    final cost = selectedBoost.credits;
    if (cost > promotion.available) {
      return _topUp(context, need: cost - promotion.available);
    }
    final free = selectedBoost.days == 1 && promotion.boostFree;
    final note = free
        ? l.boostFreeNote(promotion.boostFreeLeft, promotion.boostFreePerMonth)
        : l.boostPayNote(cost);
    final ok = await showPromotionConfirmSheet(
      context,
      title: l.accBoost,
      subtitle: promotion.title,
      icon: AppIcons.boost,
      message:
          '${(selectedBoost.days == 7 ? l.bumpSevenDays : l.bumpDuration(selectedBoost.days * 24))} · $note',
      balanceAfter: free ? null : promotion.available - cost,
      confirmLabel: free ? l.boostUseFree : l.boostPay(cost),
    );
    if (!ok || !context.mounted) return;
    final outcome = await cubit.boost(days: selectedBoost.days);
    if (context.mounted) _report(context, outcome);
  }

  Future<void> _feature(
    BuildContext context,
    ListingPromotion promotion,
  ) async {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<BoostListingCubit>();
    final option = cubit.selectedOption;
    if (option == null) return;
    if (option.credits > promotion.available) {
      return _topUp(context, need: option.credits - promotion.available);
    }
    final ok = await showPromotionConfirmSheet(
      context,
      title: l.featureAction,
      subtitle: promotion.title,
      icon: AppIcons.hot,
      message:
          '${option.kind == 'EXTEND' ? l.spotlightExtendDays(option.durationDays) : l.promoHistoryFeature(option.durationDays)} · '
          '${CreditFormat.points(context, option.credits)}',
      balanceAfter: promotion.available - option.credits,
      confirmLabel: l.featurePay(option.credits),
    );
    if (!ok || !context.mounted) return;
    final outcome = await cubit.feature(packageId: option.packageId);
    if (context.mounted) _report(context, outcome);
  }

  void _report(BuildContext context, PromotionOutcome? outcome) {
    if (outcome == null || !context.mounted) return;
    final l = AppLocalizations.of(context)!;
    final String message;
    switch (outcome) {
      case PromotionDone(:final kind):
        message = kind == PromotionKind.bump ? l.boostDone : l.featureDone;
      case PromotionNeedsTopUp(:final missing):
        _topUp(context, need: missing);
        return;
      case PromotionStillRunning(:final kind, :final until):
        final date = until == null
            ? null
            : CreditFormat.dateTime(context, until);
        message = kind == PromotionKind.bump
            ? (date == null ? l.boostTooSoon(24) : l.promoBoostAgainAt(date))
            : (date == null ? l.accUpdateListingError : l.featureRunning(date));
      case PromotionFailed(message: final text):
        message = text ?? l.accUpdateListingError;
    }
    TSnackBarHelper.showNotice(context, message);
  }

  /// Thanh dưới: tổng xu của lựa chọn hiện tại và một nút trả (nút mang khoá
  /// của loại đang chọn). Thiếu xu thì nút thành Nạp xu.
  Widget _checkoutBar(
    BuildContext context,
    BoostListingState state,
    ListingPromotion promotion,
    PromotionKind kind,
  ) {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<BoostListingCubit>();
    final bump = kind == PromotionKind.bump;
    final cost = bump
        ? cubit.selectedBoost?.credits ?? 0
        : cubit.selectedOption?.credits ?? 0;
    final free = bump && cubit.selectedBoost?.days == 1 && promotion.boostFree;
    final enough = cost <= promotion.available;
    return PromotionCheckoutBar(
      totalLabel: l.promoTotal,
      total: free ? l.promoFreePrice : CreditFormat.points(context, cost),
      balanceNote: free || !enough
          ? null
          : l.promoWalletLeft(
              CreditFormat.points(context, promotion.available - cost),
            ),
      button: AppPrimaryActionButton(
        key: ValueKey(bump ? 'promo-boost-button' : 'promo-feature-button'),
        label: free
            ? l.boostUseFree
            : !enough
            ? l.postingTopUp
            : bump
            ? l.boostPay(cost)
            : l.featurePay(cost),
        icon: !enough
            ? AppIcons.coin
            : bump
            ? AppIcons.boost
            : AppIcons.hot,
        isLoading: state.busyKind == kind,
        onPressed: state.busy
            ? null
            : () => bump
                  ? _boost(context, promotion)
                  : _feature(context, promotion),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final wallet = BlocSelector<BoostListingCubit, BoostListingState, int?>(
      selector: (state) => state.promotion?.available,
      builder: (context, available) => available == null
          ? const SizedBox.shrink()
          : _WalletPill(available: available, onTap: () => _topUp(context)),
    );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: isDesktopLayout(context)
            ? DesktopSectionBar(
                title: l.promoTitle,
                onBack: () => _close(context),
                trailing: wallet,
              )
            : AppBar(
                backgroundColor: AppColors.background,
                surfaceTintColor: Colors.transparent,
                leading: IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(AppIcons.back, color: AppColors.textPrimary),
                  onPressed: () => _close(context),
                ),
                centerTitle: true,
                title: Text(l.promoTitle),
                actions: [wallet, const SizedBox(width: 12)],
              ),
        body: BlocBuilder<BoostListingCubit, BoostListingState>(
          builder: (context, state) {
            final cubit = context.read<BoostListingCubit>();
            final promotion = state.promotion;
            if (state.status == BoostListingStatus.loading &&
                promotion == null) {
              return const Center(child: AppLoadingIndicator());
            }
            if (promotion == null) {
              return AppLoadErrorView(
                title: l.promoLoadError,
                onRetry: cubit.load,
              );
            }
            final now = DateTime.now();
            final kind = _kind(state, promotion, now);
            final page = AppPullToRefresh(
              onRefresh: cubit.refresh,
              child: ListView(
                key: const ValueKey('boost-listing-page'),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                children: [
                  PromotionHeader(promotion: promotion, now: now),
                  if (promotion.placement case final placement?)
                    PromotionSection(
                      icon: AppIcons.stats,
                      title: l.promoPlaceTitle,
                      child: ListingPlacementView(placement: placement),
                    ),
                  if (!promotion.promotable) ...[
                    const SizedBox(height: 22),
                    _Notice(text: l.promoNotPromotable),
                  ] else ...[
                    BoostCard(
                      promotion: promotion,
                      now: now,
                      busy: state.busy,
                      selected: kind == PromotionKind.bump,
                      onPick: () => cubit.selectKind(PromotionKind.bump),
                      selectedDays: state.selectedBoostDays,
                      onSelect: cubit.selectBoost,
                    ),
                    FeatureCard(
                      promotion: promotion,
                      now: now,
                      busy: state.busy,
                      selected: kind == PromotionKind.featured,
                      onPick: () => cubit.selectKind(PromotionKind.featured),
                      selectedPackageId: state.selectedPackageId,
                      onSelect: cubit.selectPackage,
                    ),
                  ],
                  if (promotion.history.isNotEmpty)
                    PromotionHistory(history: promotion.history, now: now),
                ],
              ),
            );
            if (!promotion.promotable || kind == null) return page;
            return Column(
              children: [
                Expanded(child: page),
                _checkoutBar(context, state, promotion, kind),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Loại đang chọn để thanh toán: người dùng chọn, không thì đẩy tin (nếu
/// đang không chạy) rồi tới Spotlight; null khi không còn gì mua được
PromotionKind? _kind(
  BoostListingState state,
  ListingPromotion promotion,
  DateTime now,
) {
  final boostOpen = !(promotion.boostRunningUntil?.isAfter(now) ?? false);
  final featureOpen = promotion.featureOptions.isNotEmpty;
  return switch (state.selectedKind) {
    PromotionKind.bump when boostOpen => PromotionKind.bump,
    PromotionKind.featured when featureOpen => PromotionKind.featured,
    _ =>
      boostOpen
          ? PromotionKind.bump
          : featureOpen
          ? PromotionKind.featured
          : null,
  };
}

/// Số xu trong ví ở góc thanh tiêu đề, bấm để nạp xu
class _WalletPill extends StatelessWidget {
  const _WalletPill({required this.available, required this.onTap});

  final int available;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: AppLocalizations.of(context)!.postingTopUp,
    child: Material(
      color: AppColors.fill,
      shape: const StadiumBorder(),
      child: InkWell(
        key: const ValueKey('promo-wallet'),
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 8, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(AppIcons.coin, size: 16, color: AppColors.primaryDark),
              const SizedBox(width: 5),
              Text(
                CreditFormat.points(context, available),
                key: const ValueKey('promo-balance'),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                AppIcons.add,
                size: 16,
                color: AppColors.actionPrimary,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('boost-not-promotable'),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.warningBg,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(AppIcons.info, size: 20, color: AppColors.warning),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
              color: AppColors.warning,
            ),
          ),
        ),
      ],
    ),
  );
}
