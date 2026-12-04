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
          return AppPullToRefresh(
            onRefresh: cubit.refresh,
            child: ListView(
              key: const ValueKey('insights-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: data.professional
                  ? _professional(context, state, data)
                  : _personal(context, data),
            ),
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

  List<Widget> _professional(
    BuildContext context,
    InsightsState state,
    SellerInsights data,
  ) {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<InsightsCubit>();
    String date(DateTime? d) =>
        d == null ? '—' : DateFormat('dd/MM/yyyy').format(d);
    return [
      Text(
        l.insPeriod(date(data.periodStart), date(data.periodEnd)),
        key: const ValueKey('ins-period'),
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 4),
      Text(
        l.insPreviousPeriod(date(data.previousStart), date(data.previousEnd)),
      ),
      const SizedBox(height: 14),
      InsightKpiTile(
        key: const ValueKey('ins-kpi-views'),
        icon: AppIcons.visible,
        label: l.insViews,
        metric: data.views,
        comparisonAvailable: data.viewsComparisonAvailable,
      ),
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
        title: l.insTopTitle,
        child: InsightTopListings(
          items: data.top,
          now: DateTime.now(),
          onOpen: (item) => _push(context, ProductDetailView.location(item.id)),
        ),
      ),
      const SizedBox(height: 14),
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
