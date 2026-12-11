import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/l10n/app_localizations.dart';

import '../models/followed_partner.dart';
import 'package:restore/shared/widgets/listing/listing_partner_badge.dart';

import 'partner_avatar.dart';
import 'partner_follow_button.dart';

/// Một dòng Đối tác đang theo dõi: ảnh đại diện, tên + nhãn Đối tác, số người theo dõi,
/// số tin mới trong 7 ngày và nút theo dõi.
class FollowedPartnerTile extends StatelessWidget {
  const FollowedPartnerTile({
    super.key,
    required this.partner,
    required this.onTap,
    required this.onFollowTap,
  });

  final FollowedPartner partner;
  final VoidCallback onTap;
  final VoidCallback onFollowTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final model = partner.partner;
    final accent = PartnerAvatar.accentOf(model);
    final subtitle = l.followPartnersFollowerCount(model.followerCount);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Row(
          children: [
            PartnerAvatar(partner: model, size: 52),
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
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (model.isPartner) ...[
                        const SizedBox(width: 4),
                        // Dòng hẹp thì nhãn co lại (chữ rút gọn) thay vì tràn
                        const Flexible(child: ListingPartnerBadge()),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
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
            const SizedBox(width: 10),
            PartnerFollowButton(
              following: model.isFollowing,
              accent: accent,
              onTap: onFollowTap,
            ),
          ],
        ),
      ),
    );
  }
}

/// Viên nhỏ "N tin mới" theo màu nhận diện của Đối tác
class FollowedPartnerNewChip extends StatelessWidget {
  const FollowedPartnerNewChip({
    super.key,
    required this.count,
    required this.accent,
  });

  final int count;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        l.followPartnersNewCount(count),
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: Color.lerp(accent, Colors.black, 0.2),
        ),
      ),
    );
  }
}
