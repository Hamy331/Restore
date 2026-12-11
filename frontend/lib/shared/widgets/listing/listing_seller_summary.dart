import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/data/models/listing_model.dart';
import 'package:restore/features/account/widgets/profile_header.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'listing_partner_badge.dart';

/// Thông tin người bán trên thẻ dạng danh sách: avatar, tên, dấu
/// Professional / Đối tác (chỉ icon), điểm đánh giá và số đơn đã bán khi có.
class ListingSellerSummary extends StatelessWidget {
  const ListingSellerSummary({super.key, required this.listing});
  final ListingModel listing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = listing.sellerName.trim();
    final rating = listing.sellerRating;
    final sold = listing.sellerSoldCount ?? 0;
    const muted = TextStyle(fontSize: 12, color: AppColors.textSecondary);
    // Chỉ hiện điểm / số đã bán khi có, không ghi "—" hay "0 đã bán"
    final stats = <Widget>[
      if (rating != null) ...[
        const Icon(Icons.star_rounded, size: 14, color: AppColors.primary),
        const SizedBox(width: 2),
        Text(
          NumberFormat(
            '0.0',
            Localizations.localeOf(context).toString(),
          ).format(rating),
          style: muted,
        ),
      ],
      if (rating != null && sold > 0) const Text(' · ', style: muted),
      if (sold > 0)
        Flexible(
          child: Text(
            '$sold ${l10n.sellerSold}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: muted,
          ),
        ),
    ];
    return InkWell(
      onTap: () => context.push('/users/${listing.ownerId}'),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final identity = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ProfileAvatar(
                radius: 11,
                url: listing.sellerAvatarUrl,
                initials: name.characters.take(1).toString().toUpperCase(),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  name.isEmpty ? l10n.sellerTitle : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (listing.isPartner || listing.isProfessional) ...[
                const SizedBox(width: 4),
                listing.isPartner
                    ? const PartnerMark()
                    : const ProfessionalBadge(compact: true),
              ],
            ],
          );
          if (stats.isEmpty) return identity;
          final statsRow = Row(mainAxisSize: MainAxisSize.min, children: stats);
          if (constraints.maxWidth < 400) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                identity,
                const SizedBox(height: 2),
                Padding(
                  // Thẳng hàng với tên (avatar 22 + khoảng 6)
                  padding: const EdgeInsets.only(left: 28),
                  child: statsRow,
                ),
              ],
            );
          }
          return Row(
            children: [
              Flexible(child: identity),
              const SizedBox(width: 14),
              statsRow,
            ],
          );
        },
      ),
    );
  }
}
