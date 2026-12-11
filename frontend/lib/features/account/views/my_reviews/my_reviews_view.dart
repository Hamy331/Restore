import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/utils/formatters/currency_formatter.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/auth/bloc/auth/auth_context.dart';
import 'package:restore/features/chat/widgets/review_stars.dart';
import 'package:restore/features/chat/models/chat_models.dart' show ReviewDraft;
import 'package:restore/features/chat/widgets/trade_panel.dart';
import 'package:restore/shared/widgets/app_local_image.dart';
import 'package:restore/shared/widgets/app_page_header.dart';
import 'package:restore/shared/widgets/app_sliding_segmented_control.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';

import '../../bloc/my_reviews/my_reviews_cubit.dart';
import '../../models/my_review_item.dart';
import '../../models/profile_models.dart';
import '../../repositories/my_reviews_repository.dart';
import '../public_profile/profile_reviews.dart';
import '../reviews/seller_reviews_view.dart';

class MyReviewsView extends StatelessWidget {
  const MyReviewsView({
    super.key,
    this.received = false,
    this.transactions = false,
  });

  static const path = '/account/my-reviews';
  static const ratingsPath = '/account/ratings';

  /// Lịch sử giao dịch: mọi giao dịch đã hoàn tất, kèm đánh giá đã gửi nếu có
  static const transactionsPath = '/account/transactions';

  final bool received;
  final bool transactions;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final user = context.watchUser();
    if (user == null) return const SizedBox.shrink();
    final desktop = isDesktopLayout(context);
    if (received && !desktop) return SellerReviewsView(userId: user.id);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: desktop
                  ? EdgeInsets.zero
                  : const EdgeInsets.symmetric(vertical: 8),
              child: AppPageTitleRow(
                title: transactions
                    ? l.accTransactions
                    : desktop
                    ? l.reviews
                    : l.accMyReviews,
                onBack: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/account');
                  }
                },
              ),
            ),
            // Desktop: tiêu đề đã có đường kẻ riêng
            if (!desktop) const Divider(height: 1),
            if (desktop && !transactions)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Center(
                  child: SizedBox(
                    width: 280,
                    child: AppSlidingSegmentedControl<bool>(
                      first: (false, l.myReviewsWritten),
                      second: (true, l.myReviewsReceived),
                      value: received,
                      onChanged: (received) =>
                          context.go(received ? ratingsPath : path),
                    ),
                  ),
                ),
              ),
            Expanded(
              child: received
                  ? ProfileReviews(
                      key: ValueKey(user.id),
                      profile: ProfileData(
                        id: user.id,
                        fullName: user.fullName,
                        username: user.username,
                        followerCount: 0,
                        followingCount: 0,
                        ratingAverage: user.ratingAverage,
                        ratingCount: user.ratingCount,
                      ),
                    )
                  : _OutgoingReviews(
                      key: ValueKey(user.id),
                      history: transactions,
                      showSubmittedFirst: desktop,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OutgoingReviews extends StatelessWidget {
  const _OutgoingReviews({
    super.key,
    this.history = false,
    this.showSubmittedFirst = false,
  });

  /// Lịch sử giao dịch: không có bộ lọc, hiện vai trò mua / bán
  final bool history;
  final bool showSubmittedFirst;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MyReviewsCubit(
        ApiMyReviewsRepository(),
        status: history
            ? MyReviewStatus.all
            : showSubmittedFirst
            ? MyReviewStatus.submitted
            : MyReviewStatus.pending,
      )..load(reset: true),
      child: _OutgoingReviewsList(history: history),
    );
  }
}

class _OutgoingReviewsList extends StatelessWidget {
  const _OutgoingReviewsList({required this.history});

  final bool history;

  Future<void> _review(BuildContext context, MyReviewItem item) async {
    final cubit = context.read<MyReviewsCubit>();
    final review = item.review;
    final sent = await TradeReviewForm.show(
      context,
      conversationId: item.conversationId,
      title: item.title,
      recipientName: item.recipientName,
      isSeller: item.isSeller,
      initial: review == null
          ? null
          : ReviewDraft(review.stars.round(), review.comment, review.tags),
    );
    if (sent == true && !cubit.isClosed) await cubit.load(reset: true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<MyReviewsCubit>();
    final state = context.watch<MyReviewsCubit>().state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!history)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Center(
              child: SizedBox(
                width: 280,
                child: AppSlidingSegmentedControl<MyReviewStatus>(
                  first: (MyReviewStatus.pending, l.accPendingReviews),
                  second: (MyReviewStatus.submitted, l.accSubmittedReviews),
                  value: state.status,
                  onChanged: cubit.setStatus,
                ),
              ),
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => cubit.load(reset: true),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                for (final item in state.items)
                  _ReviewCard(
                    item: item,
                    showRole: history,
                    onReview: () => _review(context, item),
                  ),
                if (state.loading)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: AppLoadingIndicator()),
                  )
                else if (state.failed || state.hasMore)
                  Center(
                    child: TextButton(
                      onPressed: cubit.load,
                      child: Text(state.failed ? l.retry : l.tradeMore),
                    ),
                  )
                else if (state.items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(switch (state.status) {
                      MyReviewStatus.pending => l.accNoPendingReviews,
                      MyReviewStatus.submitted => l.accNoSubmittedReviews,
                      MyReviewStatus.all => l.accNoTransactions,
                    }, textAlign: TextAlign.center),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Trạng thái đánh giá của một giao dịch: chờ công khai / đã công khai /
/// bị gỡ / hạn còn lại / đối phương đã đánh giá / hết hạn
String? _status(AppLocalizations l, MyReviewItem item) {
  String date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  final review = item.review, deadline = item.deadline;
  if (review != null) {
    if (review.removed) return l.reviewRemoved;
    if (review.published) return l.reviewPublished;
    if (item.closed) return l.reviewPublished;
    return deadline == null
        ? l.reviewPendingPublish
        : '${l.reviewPendingPublish} · ${l.reviewDeadline(date(deadline))}';
  }
  if (item.closed) return l.reviewClosed;
  final parts = [
    if (item.otherReviewed) l.reviewOtherReviewed,
    if (deadline != null) l.reviewDeadline(date(deadline)),
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.item,
    required this.onReview,
    this.showRole = false,
  });

  final MyReviewItem item;
  final VoidCallback onReview;
  final bool showRole;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final labels = reviewTags(l);
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: isDesktopLayout(context)
            ? desktopContentRadius
            : BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (item.image case final image?) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: AppLocalImage(path: image, width: 56, height: 56),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title, style: theme.textTheme.titleSmall),
                      if (showRole)
                        Text(
                          item.isSeller ? l.tradeYouSold : l.tradeYouBought,
                          style: theme.textTheme.bodySmall,
                        ),
                      if (item.recipientName case final name?) Text(name),
                      if (item.price case final price?)
                        Text(
                          CurrencyFormatter.formatVnd(
                            price,
                            locale: l.localeName,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (item.date case final date?) ...[
              const SizedBox(height: 8),
              Text(
                MaterialLocalizations.of(
                  context,
                ).formatCompactDate(date.toLocal()),
                style: theme.textTheme.bodySmall,
              ),
            ],
            if (_status(l, item) case final status?) ...[
              const SizedBox(height: 6),
              Text(status, style: theme.textTheme.bodySmall),
            ],
            if (item.review case final review?) ...[
              const SizedBox(height: 8),
              ReviewStars(review.stars),
              if (review.comment.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(review.comment),
                ),
              if (review.tags.isNotEmpty)
                Wrap(
                  spacing: 6,
                  children: [
                    for (final tag in review.tags)
                      if (labels[tag] case final label?)
                        Chip(label: Text(label)),
                  ],
                ),
              if (item.editable)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: onReview,
                    child: Text(l.reviewEdit),
                  ),
                ),
            ] else if (!item.closed)
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: onReview,
                  child: Text(
                    item.isSeller ? l.tradeBuyerReview : l.tradeSellerReview,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
