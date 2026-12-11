import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/widgets/listing/app_listing_card.dart';

import '../../../models/partners_overview.dart';
import '../../../widgets/partner_avatar.dart';
import 'package:restore/shared/widgets/listing/listing_partner_badge.dart';

import '../../../widgets/partner_stats_row.dart';

/// Khối sản phẩm của một Đối tác: nền nhạt theo màu nhận diện, đầu khối có
/// ảnh đại diện, tên, số liệu và nút "Xem trang", bên dưới là hàng thẻ tin cuộn ngang
class PartnerShowcaseBlock extends StatelessWidget {
  final PartnerShowcase showcase;
  final VoidCallback onPartnerTap;
  final ValueChanged<ListingCardItem> onListingTap;
  final ValueChanged<ListingCardItem> onFavoriteTap;

  /// Lề hai bên của khối; trong lưới nhiều cột trang tự chia lề nên truyền 0
  final EdgeInsetsGeometry padding;

  /// Màn rộng (tablet / desktop): hàng tin không cuộn ngang mà chia đều
  /// các thẻ vừa khung, bấm "Xem trang" để xem hết
  final bool fit;

  const PartnerShowcaseBlock({
    super.key,
    required this.showcase,
    required this.onPartnerTap,
    required this.onListingTap,
    required this.onFavoriteTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.fit = false,
  });

  static const double _cardWidth = 150;
  static const double _cardGap = 10;
  static const double _rowPadding = 12;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final partner = showcase.partner;
    final accent = PartnerAvatar.accentOf(partner);

    return Padding(
      padding: padding,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(accent, Colors.white, 0.88)!,
              Color.lerp(accent, Colors.white, 0.96)!,
            ],
          ),
          border: Border.all(color: accent.withValues(alpha: 0.12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: onPartnerTap,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 6, 10),
                child: Row(
                  children: [
                    PartnerAvatar(partner: partner, size: 42),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  partner.fullName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const ListingPartnerBadge(),
                            ],
                          ),
                          const SizedBox(height: 2),
                          PartnerStatsRow(
                            partner: partner,
                            showFollowers: false,
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: onPartnerTap,
                      style: TextButton.styleFrom(
                        foregroundColor: accent,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        visualDensity: VisualDensity.compact,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.partnersViewProfile,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Icon(AppIcons.chevronRight, size: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (fit)
              LayoutBuilder(
                builder: (context, box) {
                  final inner = box.maxWidth - _rowPadding * 2;
                  // Số thẻ vừa khung (mỗi thẻ ít nhất 140), tối thiểu 2
                  final count = ((inner + _cardGap) / (140 + _cardGap))
                      .floor()
                      .clamp(2, 5);
                  final width = (inner - _cardGap * (count - 1)) / count;
                  final items = showcase.listings.take(count).toList();
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: _rowPadding,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < count; i++) ...[
                          if (i > 0) const SizedBox(width: _cardGap),
                          SizedBox(
                            width: width,
                            height: AppListingCard.heightFor(width),
                            child: i < items.length
                                ? AppListingCard(
                                    item: items[i],
                                    onTap: () => onListingTap(items[i]),
                                    onFavoriteTap: () =>
                                        onFavoriteTap(items[i]),
                                  )
                                : null,
                          ),
                        ],
                      ],
                    ),
                  );
                },
              )
            else
              SizedBox(
                height: AppListingCard.heightFor(_cardWidth),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: _rowPadding),
                  itemCount: showcase.listings.length,
                  separatorBuilder: (_, _) => const SizedBox(width: _cardGap),
                  itemBuilder: (_, index) {
                    final item = showcase.listings[index];
                    return SizedBox(
                      width: _cardWidth,
                      child: AppListingCard(
                        item: item,
                        onTap: () => onListingTap(item),
                        onFavoriteTap: () => onFavoriteTap(item),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
