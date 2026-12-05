import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/utils/formatters/currency_formatter.dart';
import 'package:restore/l10n/app_localizations.dart';

import '../bloc/conversation/conversation_cubit.dart';
import '../models/chat_models.dart';
import '../utils/chat_error_text.dart';
import 'chat_attachment.dart';
import 'chat_product_preview.dart';

/// Dòng đầu `<nhãn giá>: <giá>` do form trả giá ghép vào tin, theo ngôn ngữ
/// của người gửi: lấy nhãn từ mọi ngôn ngữ app hỗ trợ thay vì viết cứng.
final RegExp _offerPriceLine = RegExp(
  '^(?:${AppLocalizations.supportedLocales.map((locale) => RegExp.escape(lookupAppLocalizations(locale).productOfferAmountLabel)).join('|')}):[^\\r\\n]*(?:\\r?\\n|\$)',
);

/// Lời nhắn của tin trả giá, đã bỏ dòng giá (giá hiện riêng từ offerPrice)
@visibleForTesting
String offerNote(String text) => text.replaceFirst(_offerPriceLine, '').trim();

/// Một tin trong hội thoại: chữ, ảnh/video, tin kèm sản phẩm, tin trả giá
/// hoặc kết quả đề nghị.
class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.message,
    required this.mine,
    required this.thread,
    this.onOpenProduct,
    this.seen,
    this.tradePanel,
    this.offerAccepted = false,
  });
  final ChatMessage message;
  final bool mine;
  final String thread;
  final VoidCallback? onOpenProduct;

  /// Chỉ có ở tin cuối mình gửi: true "Đã xem", false "Đã gửi"
  final bool? seen;

  /// Nút thao tác đề nghị, chỉ gắn vào tin trả giá đang chờ
  final Widget? tradePanel;
  final bool offerAccepted;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final result = message.offerResult;
    final isOffer = message.offerAmount != null;
    final note = offerNote(message.text);
    final plainText =
        result == null &&
        !isOffer &&
        message.mediaName == null &&
        message.product == null;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if ((result, message.product) case (null, final product?)) ...[
          ChatProductPreview(
            product: product,
            compact: true,
            priceColor: isOffer ? AppColors.textSecondary : null,
            priceStrikethrough: offerAccepted,
            onTap: onOpenProduct,
          ),
          SizedBox(height: isOffer ? 16 : 8),
        ],
        if (result != null)
          _OfferResultBody(result)
        else if (offerAccepted) ...[
          _leftAligned(
            Text(
              l.offerAcceptedStatus,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.success),
            ),
          ),
          const SizedBox(height: 8),
          _leftAligned(_offerPrice(context, message.offerAmount!)),
        ] else if (isOffer) ...[
          _leftAligned(
            Text(
              // Tin giá cố định: thẻ "Tôi muốn mua", giá hiện bên dưới
              message.buyRequest
                  ? l.buyRequestCard
                  : note.isEmpty
                  ? l.sellerOfferNote
                  : note,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          const SizedBox(height: 16),
          _leftAligned(
            _offerPrice(
              context,
              message.offerAmount!,
              key: ValueKey('offer-price-${message.id}'),
            ),
          ),
          if (tradePanel != null) ...[const SizedBox(height: 12), tradePanel!],
        ] else if (message.mediaName != null)
          ChatAttachment(thread: thread, message: message)
        else
          _leftAligned(Text(message.text)),
        const SizedBox(height: 3),
        _MessageStatus(message: message, mine: mine, seen: seen),
        if (message.isFailed) _RetryLine(message),
      ],
    );
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: isOffer ? 320 : 285),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(
          color: mine ? AppColors.actionSoft : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(16),
        ),
        // Bong bóng chữ thường co theo nội dung, chữ canh trái còn giờ gửi
        // canh phải
        child: plainText ? IntrinsicWidth(child: content) : content,
      ),
    );
  }
}

Widget _leftAligned(Widget child) =>
    Align(alignment: Alignment.centerLeft, child: child);

/// Giá của tin trả giá, chữ lớn màu xanh
Text _offerPrice(BuildContext context, num amount, {Key? key}) => Text(
  CurrencyFormatter.formatVnd(
    amount,
    locale: Localizations.localeOf(context).toLanguageTag(),
  ),
  key: key,
  style: const TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.success,
  ),
);

/// Giờ gửi, kèm Đã gửi / Đã xem ở tin cuối của mình và đồng hồ khi đang gửi
class _MessageStatus extends StatelessWidget {
  const _MessageStatus({
    required this.message,
    required this.mine,
    required this.seen,
  });
  final ChatMessage message;
  final bool mine;
  final bool? seen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final time = message.createdAt;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          [
            '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
            if (seen case final seen?) seen ? l.chatSeen : l.chatSent,
          ].join(' | '),
          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
        ),
        if (mine && message.isSending) ...[
          const SizedBox(width: 4),
          Tooltip(
            message: l.chatMessageSending,
            child: const Icon(
              Icons.schedule,
              size: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
        if (seen == true) ...[
          const SizedBox(width: 3),
          const Icon(
            Icons.check_circle,
            size: 11,
            color: AppColors.textSecondary,
          ),
        ],
      ],
    );
  }
}

/// Dòng báo gửi lỗi; bấm để gửi lại khi lỗi cho phép thử lại
class _RetryLine extends StatelessWidget {
  const _RetryLine(this.message);
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: InkWell(
        onTap: message.retryable
            ? () => context.read<ConversationCubit>().retry(message.id)
            : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Text(
            l.chatSendError(
              chatApiErrorMessage(
                    message.failureCode,
                    message.failureMessage,
                    l,
                  ) ??
                  l.chatTapToRetry,
            ),
            style: const TextStyle(fontSize: 11, color: AppColors.error),
          ),
        ),
      ),
    );
  }
}

/// Nội dung bong bóng kết quả đề nghị: giá đã nằm ở bong bóng đề nghị phía trên
/// nên chỉ ghi kết quả, kèm hạn đánh giá khi chấp nhận
class _OfferResultBody extends StatelessWidget {
  const _OfferResultBody(this.result);
  final ChatOfferResult result;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final (icon, color, title) = result.accepted
        ? (AppIcons.checkCircleActive, AppColors.success, l.offerResultAccepted)
        : result.rejected
        ? (AppIcons.remove, AppColors.error, l.offerResultRejected)
        : (Icons.undo_rounded, AppColors.textSecondary, l.offerResultCancelled);
    final deadline = result.accepted ? result.reviewDeadline : null;
    return Column(
      key: ValueKey('offer-result-${result.status}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
        if (deadline != null) ...[
          const SizedBox(height: 4),
          Text(
            l.offerResultReviewUntil(DateFormat('dd/MM/yyyy').format(deadline)),
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
