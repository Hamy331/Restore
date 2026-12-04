import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/app_load_error_view.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';

import '../../../bloc/credit_history/credit_history_cubit.dart';
import '../../../bloc/credit_history/credit_history_state.dart';
import '../../../widgets/credit_transaction_tile.dart';

class CreditWalletHistory extends StatelessWidget {
  const CreditWalletHistory({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<CreditHistoryCubit, CreditHistoryState>(
      builder: (context, state) => SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Text(
              l10n.accTransactions,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          if (state.status == CreditHistoryStatus.failure)
            SliverToBoxAdapter(
              child: AppLoadErrorView(
                title: l10n.creditLoadError,
                onRetry: context.read<CreditHistoryCubit>().load,
              ),
            )
          else if (state.status == CreditHistoryStatus.ready &&
              state.items.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 48),
                child: Column(
                  children: [
                    const Icon(
                      AppIcons.history,
                      size: 26,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.creditEmptyHistory,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverList.builder(
              itemCount: state.items.length,
              itemBuilder: (context, index) => DecoratedBox(
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: CreditTransactionTile(item: state.items[index]),
              ),
            ),
          if (state.status == CreditHistoryStatus.loading || state.loadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: AppLoadingIndicator()),
              ),
            ),
        ],
      ),
    );
  }
}
