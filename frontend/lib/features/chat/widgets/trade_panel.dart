import 'package:restore/features/chat/bloc/trade_review/trade_review_state.dart';
import 'package:restore/features/chat/bloc/trade_review/trade_review_cubit.dart';
import 'package:restore/features/chat/bloc/conversation/conversation_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/utils/formatters/currency_formatter.dart';
import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:restore/data/models/enums/listing_status.dart';
import 'package:restore/l10n/app_localizations.dart';

import '../models/chat_models.dart';
import '../repositories/chat_repository.dart';
import '../utils/chat_error_text.dart';
import 'review_stars.dart';

/// Trạng thái và thao tác giao dịch, nhúng trong thẻ đề nghị ở dòng chat:
/// - Đề nghị đang chờ: người bán Chấp nhận / Từ chối, người mua Hủy.
/// - Đề nghị vừa bị từ chối / hủy / hết hạn: dòng trạng thái.
/// - Đã thống nhất: giá đã chốt và trạng thái đánh giá hai chiều (giữ kín
///   tới khi cả hai gửi hoặc đủ 7 ngày), nút Đánh giá / Sửa đánh giá.
class TradePanel extends StatefulWidget {
  const TradePanel({
    super.key,
    required this.trade,
    required this.conversation,
    required this.refresh,
    this.embedded = false,
    this.offerContentShown = false,
    this.showAgreementSummary = true,
  });
  final ChatTrade trade;
  final ChatConversation conversation;
  final Future<void> Function() refresh;
  final bool embedded;

  /// Giá và lời nhắn đã hiện ở bong bóng đề nghị: chỉ vẽ hạn và nút thao tác
  final bool offerContentShown;
  final bool showAgreementSummary;
  @override
  State<TradePanel> createState() => _TradePanelState();
}

class _TradePanelState extends State<TradePanel> {
  bool _busy = false;

  ChatTrade get _trade => widget.trade;
  String get _contextId => _trade.contextId ?? widget.conversation.id;
  AppLocalizations get _l => AppLocalizations.of(context)!;

  String _money(num value) =>
      CurrencyFormatter.formatVnd(value, locale: _l.localeName);

  String _date(DateTime value) {
    final m = MaterialLocalizations.of(context);
    return '${m.formatShortDate(value)} ${m.formatTimeOfDay(TimeOfDay.fromDateTime(value))}';
  }

  Future<bool> _confirm({
    required String title,
    required String action,
    String? content,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: content == null ? null : Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return mounted && confirmed == true && !_busy;
  }

  /// Gọi API khi không bận; lỗi thì báo, xong thì tải lại hội thoại
  Future<void> _run(Future<void> Function() request) async {
    setState(() => _busy = true);
    try {
      await request();
    } catch (error) {
      if (mounted) {
        TSnackBarHelper.showError(context, message: tradeErrorText(error, _l));
      }
    } finally {
      if (mounted) await widget.refresh();
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _respond(ChatOffer offer, OfferAction action) async {
    if (_busy) return;
    final price = _money(offer.amount);
    final (title, label) = switch (action) {
      OfferAction.accept when _trade.fixedPrice => (
        _l.buyRequestAcceptTitle(price),
        _l.offerAccept,
      ),
      OfferAction.accept => (_l.offerAcceptTitle(price), _l.offerAccept),
      OfferAction.reject => (_l.offerRejectTitle(price), _l.offerReject),
      OfferAction.cancel => (_l.offerWithdrawTitle(price), _l.offerWithdraw),
    };
    final content = action == OfferAction.accept ? _l.offerAcceptBody : null;
    if (!await _confirm(title: title, action: label, content: content)) {
      return;
    }
    await _run(
      () => context.read<ConversationCubit>().respondToOffer(
        _contextId,
        offer.id,
        action,
      ),
    );
  }

  Future<void> _markSold() async {
    if (_busy) return;
    final confirmed = await _confirm(
      title: _l.markSoldTitle,
      content: _l.soldStatusNote,
      action: _l.markAsSold,
    );
    if (!confirmed) return;
    await _run(() => context.read<ConversationCubit>().markSold(_contextId));
  }

  Future<void> _review() async {
    final sent = await TradeReviewForm.show(
      context,
      conversationId: _contextId,
      title: _trade.title,
      recipientName: widget.conversation.otherUser.fullName,
      isSeller: _trade.seller,
      initial: _trade.agreement?.mine,
    );
    if (sent == true && mounted) await widget.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final agreement = _trade.agreement, offer = _trade.offer;
    final body = agreement != null
        ? _agreementBody(agreement)
        : offer == null
        ? null
        : offer.pending
        ? _pendingOfferBody(offer)
        : _closedOfferBody(offer);

    if (body == null && _trade.product != null) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      color: widget.embedded
          ? Colors.transparent
          : Theme.of(context).colorScheme.surfaceContainerLow,
      padding: widget.embedded
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_trade.product == null)
            Text(
              _trade.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ?body,
        ],
      ),
    );
  }

  /// Đã thống nhất giá: trạng thái đánh giá và nút Đánh giá / Đã bán
  Widget _agreementBody(ChatAgreement agreement) {
    final textTheme = Theme.of(context).textTheme;
    final actionLabelStyle = textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
    );
    final name = widget.conversation.otherUser.fullName;
    final reviewed = _trade.reviewed;
    final date = agreement.deadline == null ? '' : _date(agreement.deadline!);
    final String status;
    String? reviewLabel;
    if (agreement.closed) {
      status = reviewed || agreement.published
          ? _l.reviewPublished
          : _l.reviewClosed;
    } else if (reviewed) {
      status = _l.reviewWaiting(name, date);
      reviewLabel = _l.reviewEdit;
    } else {
      status = agreement.otherReviewed
          ? _l.reviewOtherDone(name, date)
          : _l.reviewOpenUntil(date);
      reviewLabel = _trade.seller ? _l.tradeBuyerReview : _l.tradeSellerReview;
    }
    final reviewButton = reviewLabel == null
        ? null
        : FilledButton(
            style: FilledButton.styleFrom(textStyle: actionLabelStyle),
            onPressed: _review,
            child: Text(reviewLabel),
          );
    final listingStatus = _trade.listingStatus;
    final canMarkSold =
        _trade.seller &&
        _trade.product != null &&
        (listingStatus?.isApproved ?? false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showAgreementSummary)
          Row(
            children: [
              const Icon(
                AppIcons.checkCircle,
                size: 16,
                color: AppColors.success,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${_l.offerAcceptedStatus} · ${_money(agreement.price)}',
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
        if (listingStatus == ListingStatus.sold)
          Text(_l.soldStatus, style: textTheme.bodySmall),
        if (reviewed || agreement.closed)
          Text(status, style: textTheme.bodySmall),
        const SizedBox(height: 6),
        Row(
          children: [
            if (reviewButton != null) Expanded(child: reviewButton),
            if (canMarkSold) ...[
              if (reviewButton != null) const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(textStyle: actionLabelStyle),
                  onPressed: _busy ? null : _markSold,
                  child: Text(_l.markAsSold),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  /// Đề nghị đang chờ: người bán Chấp nhận / Từ chối, người mua Hủy
  Widget _pendingOfferBody(ChatOffer offer) {
    final expires = offer.expiresAt == null
        ? null
        : _l.offerExpiresAt(_date(offer.expiresAt!));
    VoidCallback? respond(OfferAction action) =>
        _busy ? null : () => _respond(offer, action);
    final actions = _trade.seller
        ? [
            TextButton(
              onPressed: respond(OfferAction.reject),
              child: Text(_l.offerReject),
            ),
            FilledButton(
              onPressed: respond(OfferAction.accept),
              child: Text(_l.offerAccept),
            ),
          ]
        : [
            TextButton(
              onPressed: respond(OfferAction.cancel),
              child: Text(_l.offerWithdraw),
            ),
          ];
    if (widget.offerContentShown) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (expires != null)
            Text(expires, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 4, children: actions),
        ],
      );
    }
    final price = _money(offer.amount);
    return _StatusRow(
      icon: AppIcons.offer,
      color: AppColors.actionPrimary,
      title: switch ((_trade.seller, _trade.fixedPrice)) {
        (true, true) => _l.buyRequestPendingSeller(
          widget.conversation.otherUser.fullName,
          price,
        ),
        (true, false) => _l.offerPendingSeller(
          widget.conversation.otherUser.fullName,
          price,
        ),
        (false, true) => _l.buyRequestPendingBuyer(price),
        (false, false) => _l.offerPendingBuyer(price),
      },
      subtitle: expires,
      actions: actions,
    );
  }

  /// Đề nghị đã bị từ chối / hủy / hết hạn
  Widget? _closedOfferBody(ChatOffer offer) {
    final price = _money(offer.amount);
    final text = switch (offer.status) {
      'REJECTED' => _l.offerStatusRejected(price),
      'CANCELLED' => _l.offerStatusCancelled(price),
      'EXPIRED' => _l.offerStatusExpired(price),
      _ => null,
    };
    if (text == null) return null;
    return _StatusRow(
      icon: AppIcons.info,
      color: AppColors.textSecondary,
      title: text,
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.icon,
    required this.color,
    required this.title,
    this.subtitle,
    this.actions = const [],
  });
  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (subtitle case final text?)
                  Text(
                    text,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      if (actions.isNotEmpty) ...[
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 4, children: actions),
      ],
    ],
  );
}

class TradeReviewForm extends StatelessWidget {
  const TradeReviewForm({
    super.key,
    required this.conversationId,
    required this.title,
    required this.recipientName,
    required this.isSeller,
    this.initial,
  });

  final String conversationId;
  final String title;
  final String? recipientName;
  final bool isSeller;

  /// Đánh giá đã gửi nhưng chưa công khai: mở để sửa
  final ReviewDraft? initial;

  static Future<bool?> show(
    BuildContext context, {
    required String conversationId,
    required String title,
    required String? recipientName,
    required bool isSeller,
    ReviewDraft? initial,
  }) => showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => TradeReviewForm(
      conversationId: conversationId,
      title: title,
      recipientName: recipientName,
      isSeller: isSeller,
      initial: initial,
    ),
  );
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TradeReviewCubit(),
    child: _TradeReviewFormBody(
      conversationId: conversationId,
      title: title,
      recipientName: recipientName,
      isSeller: isSeller,
      initial: initial,
    ),
  );
}

class _TradeReviewFormBody extends StatefulWidget {
  const _TradeReviewFormBody({
    required this.conversationId,
    required this.title,
    required this.recipientName,
    required this.isSeller,
    required this.initial,
  });
  final String conversationId;
  final String title;
  final String? recipientName;
  final bool isSeller;
  final ReviewDraft? initial;
  @override
  State<_TradeReviewFormBody> createState() => _TradeReviewFormState();
}

class _TradeReviewFormState extends State<_TradeReviewFormBody> {
  late int _stars = widget.initial?.stars ?? 0;
  late final _tags = <String>{...?widget.initial?.tags};
  late final _note = TextEditingController(text: widget.initial?.comment);
  bool get _busy =>
      context.read<TradeReviewCubit>().state == TradeReviewState.submitting;
  String? _error;

  /// Người bán đánh giá người mua và ngược lại
  List<String> get _allowedTags =>
      widget.isSeller ? buyerReviewTags : sellerReviewTags;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || _stars == 0) return;
    final l = AppLocalizations.of(context)!;
    setState(() {
      _error = null;
    });
    try {
      await context.read<TradeReviewCubit>().submitReview(
        widget.conversationId,
        stars: _stars,
        // Bỏ tiêu chí cũ không còn dùng khi sửa đánh giá trước đây
        tags: _tags.where(_allowedTags.contains).toList(),
        comment: _note.text.trim(),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = tradeErrorText(e, l);
        });
      }
    }
  }

  void _toggleTag(String tag, bool selected) =>
      setState(() => selected ? _tags.add(tag) : _tags.remove(tag));

  @override
  Widget build(BuildContext context) {
    context.watch<TradeReviewCubit>();
    final l = AppLocalizations.of(context)!;
    final labels = reviewTags(l);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.initial != null
                  ? l.reviewEdit
                  : widget.isSeller
                  ? l.tradeBuyerReview
                  : l.tradeSellerReview,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (widget.recipientName case final name?) Text(name),
            Text(widget.title),
            const SizedBox(height: 6),
            Text(
              l.reviewAfterDealHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            ReviewStars(
              _stars.toDouble(),
              size: 32,
              onChanged: _busy ? null : (v) => setState(() => _stars = v),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final tag in _allowedTags)
                  FilterChip(
                    label: Text(labels[tag]!),
                    selected: _tags.contains(tag),
                    onSelected: _busy ? null : (v) => _toggleTag(tag, v),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _note,
              enabled: !_busy,
              maxLength: 500,
              maxLines: 3,
              decoration: InputDecoration(labelText: l.tradeNote),
            ),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.infoBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(AppIcons.lock, size: 16, color: AppColors.info),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l.reviewHiddenNote,
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                ],
              ),
            ),
            if (_error case final text?)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  text,
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _busy || _stars == 0 ? null : _submit,
              child: Text(
                widget.initial != null ? l.reviewEdit : l.tradeSubmit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
