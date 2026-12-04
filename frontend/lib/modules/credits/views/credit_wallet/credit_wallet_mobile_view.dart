import 'package:flutter/material.dart';
import 'package:restore/shared/widgets/loading/app_pull_to_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/app_load_error_view.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';

import '../../bloc/credit_history/credit_history_cubit.dart';
import '../../bloc/credit_wallet/credit_wallet_cubit.dart';
import '../../bloc/credit_wallet/credit_wallet_state.dart';
import '../../widgets/credit_page_scaffold.dart';
import '../credit_bonus/credit_bonus_view.dart';
import '../credit_topup/credit_topup_view.dart';
import 'widgets/credit_balance_card.dart';
import 'widgets/credit_wallet_history.dart';

class CreditWalletMobileView extends StatelessWidget {
  const CreditWalletMobileView({super.key});

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go('/home');

  /// Mở trang nạp; quay về thì tải lại số dư
  Future<void> _topup(BuildContext context) async {
    await context.push(CreditTopupView.path);
    if (context.mounted) await _refresh(context);
  }

  Future<void> _refresh(BuildContext context) => Future.wait([
    context.read<CreditWalletCubit>().load(),
    context.read<CreditHistoryCubit>().load(),
  ]);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final inset = isDesktopLayout(context) ? 28.0 : 16.0;
    return CreditPageScaffold(
      title: l10n.creditTitle,
      onBack: () => _back(context),
      body: BlocBuilder<CreditWalletCubit, CreditWalletState>(
        builder: (context, state) => switch (state.status) {
          CreditWalletStatus.loading => const Center(
            child: AppLoadingIndicator(),
          ),
          CreditWalletStatus.failure => AppLoadErrorView(
            title: l10n.creditLoadError,
            onRetry: context.read<CreditWalletCubit>().load,
          ),
          CreditWalletStatus.ready => AppPullToRefresh(
            onRefresh: () => _refresh(context),
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification.depth == 0 &&
                    notification.metrics.extentAfter < 300) {
                  context.read<CreditHistoryCubit>().loadMore();
                }
                return false;
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(inset, 16, inset, 24),
                    sliver: SliverToBoxAdapter(
                      child: CreditBalanceCard(
                        wallet: state.wallet,
                        onTopup: () => _topup(context),
                        onBonusTap: () => context.push(CreditBonusView.path),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(inset, 0, inset, 32),
                    sliver: const CreditWalletHistory(),
                  ),
                ],
              ),
            ),
          ),
        },
      ),
    );
  }
}
