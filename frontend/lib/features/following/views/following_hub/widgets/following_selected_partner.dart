import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/partners/models/followed_partner.dart';
import 'package:restore/features/partners/widgets/followed_partner_tile.dart';
import 'package:restore/features/partners/widgets/partner_avatar.dart';
import 'package:restore/shared/widgets/listing/listing_partner_badge.dart';

/// Đang lọc một Đối tác: thẻ nhỏ giới thiệu Đối tác và nút mở trang cá nhân
class FollowingSelectedPartner extends StatelessWidget {
  const FollowingSelectedPartner({
    super.key,
    required this.partner,
    required this.onOpen,
  });

  final FollowedPartner partner;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final model = partner.partner;
    final accent = PartnerAvatar.accentOf(model);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          PartnerAvatar(partner: model, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        model.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (model.isPartner) ...[
                      const SizedBox(width: 4),
                      const ListingPartnerBadge(),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  l.followPartnersFollowerCountText(
                    NumberFormat.decimalPattern(
                      Localizations.localeOf(context).toLanguageTag(),
                    ).format(model.followerCount),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (partner.newListingCount > 0) ...[
                  const SizedBox(height: 6),
                  FollowedPartnerNewChip(
                    count: partner.newListingCount,
                    accent: accent,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            key: const ValueKey('following-open-partner'),
            onPressed: onOpen,
            style: OutlinedButton.styleFrom(
              foregroundColor: Color.lerp(accent, Colors.black, 0.2),
              side: BorderSide(color: accent.withValues(alpha: 0.5)),
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            child: Text(l.followingHubOpenProfile),
          ),
        ],
      ),
    );
  }
}
