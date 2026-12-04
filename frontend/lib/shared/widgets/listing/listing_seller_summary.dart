import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/data/models/listing_model.dart';
import 'package:restore/modules/account/widgets/profile_header.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'listing_partner_badge.dart';

/// Thông tin người bán trên thẻ dạng danh sách: avatar, tên, nhãn
/// Professional / Đối tác, điểm đánh giá và số đơn đã bán.
class ListingSellerSummary extends StatelessWidget {
  const ListingSellerSummary({super.key, required this.listing});
  final ListingModel listing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = listing.sellerName.trim();
    final rating = listing.sellerRating;
    final sold = listing.sellerSoldCount;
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
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  name.isEmpty ? l10n.sellerTitle : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (listing.isPartner || listing.isProfessional) ...[
                const SizedBox(width: 4),
                listing.isPartner
                    ? const ListingPartnerBadge()
                    : const ProfessionalBadge(compact: true),
              ],
            ],
          );
          final stats = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                rating?.toStringAsFixed(1) ?? '—',
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.star_rounded,
                size: 14,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '${sold ?? '—'} ${l10n.sellerSold}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          );
          if (constraints.maxWidth < 400) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [identity, const SizedBox(height: 2), stats],
            );
          }
          return Row(
            children: [
              Flexible(child: identity),
              const SizedBox(width: 14),
              stats,
            ],
          );
        },
      ),
    );
  }
}
