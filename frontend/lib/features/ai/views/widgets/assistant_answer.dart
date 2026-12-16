import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../models/assistant_reply.dart';
import 'chat_bubble.dart';
import 'listing_result_card.dart';

/// Một câu trả lời của trợ lý, từ trên xuống: chữ → thẻ tin (tin cùng loại
/// đứng sau, có nhãn riêng) → gợi ý nhanh (chỉ ở câu mới nhất) → nguồn tài liệu
class AssistantAnswer extends StatelessWidget {
  const AssistantAnswer({
    super.key,
    required this.reply,
    required this.latest,
    this.onSuggestion,
  });
  final AssistantReply reply;

  /// Câu trả lời mới nhất: chỉ câu này mới hiện gợi ý nhanh
  final bool latest;

  /// Bấm gợi ý thì gửi luôn câu đó; null = đang bận, gợi ý bị mờ
  final ValueChanged<String>? onSuggestion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onSuggestion = this.onSuggestion;
    final listings = reply.listings;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ChatBubble(child: SelectableText(reply.text)),
          for (final (index, listing) in listings.indexed) ...[
            // Nhãn "Cùng loại" đặt trước thẻ related đầu tiên
            if (listing.isRelated &&
                (index == 0 || !listings[index - 1].isRelated))
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
                child: Text(
                  l10n.aiRelatedListings,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ListingResultCard(listing: listing, number: index + 1),
          ],
          if (latest && reply.suggestions.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final suggestion in reply.suggestions)
                  ActionChip(
                    label: Text(suggestion),
                    onPressed: onSuggestion == null
                        ? null
                        : () => onSuggestion(suggestion),
                  ),
              ],
            ),
          for (final source in reply.sources)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(
                l10n.aiSourceLabel(source.title),
                style: const TextStyle(fontSize: 13),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SelectableText(source.text),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
