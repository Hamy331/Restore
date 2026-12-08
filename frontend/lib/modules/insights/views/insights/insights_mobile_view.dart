import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/app_load_error_view.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';
import 'package:restore/shared/widgets/desktop/desktop_page_title.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';
import 'package:restore/shared/widgets/loading/app_pull_to_refresh.dart';
import '../../../professional/views/professional/professional_view.dart';
import '../../../listings/views/product_detail/product_detail_view.dart';
import '../../../feeds/views/feeds/feeds_view.dart';
import '../../../boost/views/promotion_hub/promotion_hub_view.dart';
import '../../bloc/insights_cubit.dart';
import '../../models/seller_insights.dart';
import 'widgets/insight_card.dart';
import 'widgets/insight_kpi_tile.dart';
import 'widgets/insight_top_listings.dart';
import 'widgets/insight_views_chart.dart';
import 'package:restore/core/routes/app_link.dart';

class InsightsMobileView extends StatelessWidget {
  const InsightsMobileView({super.key});
  Future<void> _push(BuildContext context, String location) async {
    final cubit = context.read<InsightsCubit>();
    // Sang tab chính (VD Bảng tin) thì trang này đã rời đi: không làm mới
    final returned = await openAppLinkOf(context, location);
    if (returned && !cubit.isClosed) await cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: isDesktopLayout(context)
          ? DesktopSectionBar(title: l.insTitle)
          : AppBar(title: Text(l.insTitle), centerTitle: true),
      body: BlocBuilder<InsightsCubit, InsightsState>(
        builder: (context, state) {
          final cubit = context.read<InsightsCubit>();
          final data = state.insights;
          if (data == null) {
            if (state.status == InsightsStatus.failure) {
              return AppLoadErrorView(
                title: l.insLoadError,
                onRetry: cubit.load,
              );
            }
            return const Center(child: AppLoadingIndicator());
          }
          if (data.professional) return _professional(context, state, data);
          return _list(
            context,
            const ValueKey('insights-list'),
            _personal(context, data),
          );
        },
      ),
    );
  }

  List<Widget> _personal(BuildContext context, SellerInsights data) {
    final l = AppLocalizations.of(context)!;
    return [
      InsightCard(
        title: l.professionalTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.insProfessionalRequired),
            TextButton(
              onPressed: () => _push(context, ProfessionalView.path),
              child: Text(l.professionalTitle),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      InsightCard(
        title: l.insLifetimeViews,
        child: Column(
          children: [
            if (data.listingViews.isEmpty) Text(l.insTopEmpty),
            for (final item in data.listingViews)
              ListTile(
                key: ValueKey('ins-lifetime-${item.id}'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  item.title.trim().isEmpty ? l.draftUntitled : item.title,
                ),
                subtitle: Text(l.insOpenCount(item.totalViews)),
                onTap: () =>
                    _push(context, ProductDetailView.location(item.id)),
              ),
          ],
        ),
      ),
    ];
  }

  /// Một tab: danh sách cuộn, kéo xuống để làm mới
  Widget _list(BuildContext context, Key key, List<Widget> children) =>
      AppPullToRefresh(
        onRefresh: context.read<InsightsCubit>().refresh,
        child: ListView(
          key: key,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
          children: children,
        ),
      );

  /// Tài khoản chuyên nghiệp: 3 tab Tổng quan · Tin đăng · Người mua, mỗi tab
  /// gần vừa một màn hình điện thoại
  Widget _professional(
    BuildContext context,
    InsightsState state,
    SellerInsights data,
  ) {
    final l = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Material(
            color: AppColors.surface,
            child: TabBar(
              key: const ValueKey('ins-tabs'),
              labelColor: AppColors.textPrimary,
              unselectedLabelColor: AppColors.textSecondary,
              labelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
              indicatorColor: AppColors.actionPrimary,
              indicatorWeight: 2,
              dividerColor: AppColors.border,
              tabs: [
                Tab(text: l.insTabOverview),
                Tab(text: l.insTabListings),
                Tab(text: l.insTabBuyers),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _list(
                  context,
                  const ValueKey('insights-overview'),
                  _overview(context, state, data),
                ),
                _list(
                  context,
                  const ValueKey('insights-listings'),
                  _listings(context, data),
                ),
                _list(
                  context,
                  const ValueKey('insights-buyers'),
                  _buyers(context, data),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _overview(
    BuildContext context,
    InsightsState state,
    SellerInsights data,
  ) {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<InsightsCubit>();
    String date(DateTime? d) =>
        d == null ? '—' : DateFormat('dd/MM/yyyy').format(d);
    final views = InsightKpiTile(
      key: const ValueKey('ins-kpi-views'),
      icon: AppIcons.visible,
      label: l.insViews,
      metric: data.views,
      comparisonAvailable: data.viewsComparisonAvailable,
    );
    final saves = InsightKpiTile(
      key: const ValueKey('ins-kpi-saves'),
      icon: AppIcons.favorite,
      label: l.insSaves,
      metric: data.saves,
    );
    final chats = InsightKpiTile(
      key: const ValueKey('ins-kpi-chats'),
      icon: AppIcons.chat,
      label: l.insChats,
      metric: data.chats,
    );
    const gap = SizedBox(width: 12);
    return [
      Text(
        l.insPeriod(date(data.periodStart), date(data.periodEnd)),
        key: const ValueKey('ins-period'),
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 4),
      Text(
        l.insPreviousPeriod(date(data.previousStart), date(data.previousEnd)),
        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
      ),
      const SizedBox(height: 14),
      // Desktop: 3 ô một hàng; điện thoại: lượt xem chiếm cả hàng
      if (isDesktopLayout(context))
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: views),
              gap,
              Expanded(child: saves),
              gap,
              Expanded(child: chats),
            ],
          ),
        )
      else ...[
        views,
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: saves),
              gap,
              Expanded(child: chats),
            ],
          ),
        ),
      ],
      if (data.expiringSoon > 0) ...[
        const SizedBox(height: 14),
        _ExpiringNotice(
          count: data.expiringSoon,
          onPromote: () => _push(context, PromotionHubView.path),
        ),
      ],
      const SizedBox(height: 14),
      InsightCard(
        title: l.insChartTitle,
        child: data.daily.isEmpty
            ? Text(l.insNoData)
            : InsightViewsChart(
                days: data.daily,
                selected: state.selectedDay,
                onSelect: cubit.selectDay,
              ),
      ),
      const SizedBox(height: 14),
      InsightCard(
        key: const ValueKey('ins-status'),
        title: l.insListingStatus,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                for (final (value, label) in [
                  (data.active, l.insStatusActive),
                  (data.pending, l.insStatusPending),
                  (data.hidden, l.insStatusHidden),
                  (data.sold, l.insStatusSold),
                ]) ...[
                  if (label != l.insStatusActive) const SizedBox(width: 8),
                  Expanded(
                    child: _StatusCell(value: value, label: label),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.insPromoting,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Text(
                  l.insPromotingValue(data.boosts, data.features),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _listings(BuildContext context, SellerInsights data) {
    final l = AppLocalizations.of(context)!;
    return [
      InsightCard(
        title: l.insTopTitle,
        child: InsightTopListings(
          items: data.top,
          now: DateTime.now(),
          onOpen: (item) => _push(context, ProductDetailView.location(item.id)),
        ),
      ),
    ];
  }

  List<Widget> _buyers(BuildContext context, SellerInsights data) {
    final l = AppLocalizations.of(context)!;
    return [
      InsightCard(
        title: l.insSearchTrends,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!data.keywordsComplete) Text(l.insPartialPeriod),
            if (!data.keywordsComparisonAvailable) Text(l.insNotMeasured),
            if (data.keywords.isEmpty) Text(l.insNoData),
            for (final keyword in data.keywords)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(keyword.keyword),
                subtitle: Text(l.insSearchPeople(keyword.users)),
                trailing:
                    keyword.growing &&
                        data.keywordsComplete &&
                        data.keywordsComparisonAvailable
                    ? Chip(label: Text(l.insGrowing))
                    : null,
              ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      InsightCard(
        title: l.insFeedPerformance,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.insFeedMeasureNote),
            if (!data.feedsComplete) Text(l.insPartialPeriod),
            if (data.feeds.isEmpty) Text(l.insNoData),
            for (final post in data.feeds)
              ListTile(
                key: ValueKey('ins-feed-${post.id}'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  post.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  l.insFeedMetrics(post.reach, post.likes, post.comments),
                ),
                onTap: () => _push(context, FeedsView.postLocation(post.id)),
              ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      OutlinedButton.icon(
        key: const ValueKey('ins-ask-shop'),
        onPressed: () => _push(
          context,
          Uri(
            path: '/ai-assistant',
            queryParameters: {'question': l.insAskShop},
          ).toString(),
        ),
        icon: const Icon(Icons.auto_awesome_outlined),
        label: Text(l.insAskShop),
      ),
    ];
  }
}

/// Báo tin sắp hết hạn, kèm lối tắt sang trang Đẩy tin
class _ExpiringNotice extends StatelessWidget {
  const _ExpiringNotice({required this.count, required this.onPromote});

  final int count;
  final VoidCallback onPromote;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Container(
      key: const ValueKey('ins-expiring'),
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.warningBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(AppIcons.clock, size: 22, color: AppColors.warning),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.insExpiringSoon(count),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l.insExpiringHint,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            key: const ValueKey('ins-promote'),
            onPressed: onPromote,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.actionPrimary,
              minimumSize: const Size(0, 40),
            ),
            child: Text(l.insPromote),
          ),
        ],
      ),
    );
  }
}

/// Một ô số tin theo trạng thái
class _StatusCell extends StatelessWidget {
  const _StatusCell({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
    decoration: BoxDecoration(
      color: AppColors.primarySoft,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      children: [
        Text(
          '$value',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    ),
  );
}
