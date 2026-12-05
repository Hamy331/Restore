import 'package:restore/shared/widgets/listing/spotlight_label.dart';
import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/models/listing_card_item.dart';

import 'app_listing_card.dart';

/// Mục Spotlight: nhãn Spotlight và dải Spotlight (FEATURED) cuộn ngang, đặt
/// trong khung bo góc viền xám như các khung khác. Dùng ở trang chủ và đầu trang
/// chuyên mục. Không có tin thì ẩn hẳn.
class AppHotSaleSection extends StatelessWidget {
  const AppHotSaleSection({
    super.key,
    required this.items,
    required this.onTap,
    required this.onFavoriteTap,
    this.onSeeAll,
    this.cardWidth = 164,
    this.sidePadding = 16,
    this.spacing = 12,
    this.margin,
  });

  /// Lề ngoài của khung; bỏ trống thì lùi nửa [sidePadding] (trang mobile)
  final EdgeInsetsGeometry? margin;

  final List<ListingCardItem> items;
  final ValueChanged<ListingCardItem> onTap;
  final ValueChanged<ListingCardItem> onFavoriteTap;
  final VoidCallback? onSeeAll;
  final double cardWidth;
  final double sidePadding;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    // Khung lùi vào nửa lề màn hình; nội dung trong khung lùi thêm nửa còn lại
    // (margin truyền vào thì khung đặt theo lề đó, nội dung lùi trọn inset)
    final inset = margin == null ? sidePadding / 2 : sidePadding;
    return Container(
      key: const ValueKey('spotlight-frame'),
      margin: margin ?? EdgeInsets.symmetric(horizontal: inset),
      padding: const EdgeInsets.only(top: 4, bottom: 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(inset, 0, 4, 0),
            child: SizedBox(
              height: 44,
              child: Row(
                children: [
                  Semantics(
                    label: l10n.hotSaleTitle,
                    excludeSemantics: true,
                    child: const SpotlightLabel(),
                  ),
                  const Spacer(),
                  if (onSeeAll != null)
                    TextButton(
                      onPressed: onSeeAll,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.error,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        visualDensity: VisualDensity.compact,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.homeSeeAll,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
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
          const SizedBox(height: 8),
          SizedBox(
            height: AppListingCard.heightFor(cardWidth),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: inset),
              itemCount: items.length,
              separatorBuilder: (_, _) => SizedBox(width: spacing),
              itemBuilder: (_, index) {
                final item = items[index];
                return SizedBox(
                  width: cardWidth,
                  child: AppListingCard(
                    item: item,
                    onTap: () => onTap(item),
                    onFavoriteTap: () => onFavoriteTap(item),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
