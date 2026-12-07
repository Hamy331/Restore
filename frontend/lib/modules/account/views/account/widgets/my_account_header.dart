import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';
import 'package:restore/shared/widgets/listing/listing_partner_badge.dart';

import '../../../models/profile_models.dart';
import '../../../widgets/profile_header.dart';

/// Đầu trang "Tài khoản của tôi": avatar bên trái có nút "Xem trang" mở hồ
/// sơ công khai, bên phải tên và nhãn người bán, @username, rồi đánh giá; dưới là số liệu theo
/// dõi và tin đăng.
class MyAccountHeader extends StatelessWidget {
  const MyAccountHeader({
    super.key,
    required this.profile,
    required this.extraStat,
    this.onViewProfile,
    this.onRatingTap,
    this.onFollowingTap,
    this.onFollowersTap,
  });

  final ProfileData? profile;
  final Widget extraStat;
  final VoidCallback? onViewProfile, onRatingTap;
  final VoidCallback? onFollowingTap, onFollowersTap;

  static const _avatarRadius = 44.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final profile = this.profile;
    final fullName = profile?.fullName.trim() ?? '';
    final name = profile == null
        ? l.accLoading
        : fullName.isEmpty
        ? profile.username
        : fullName;
    final desktop = isDesktopLayout(context);
    final rated = (profile?.ratingCount ?? 0) > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              key: const ValueKey('account-view-profile'),
              onTap: onViewProfile,
              child: SizedBox(
                width: _avatarRadius * 2 + 6,
                height: _avatarRadius * 2 + 14,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.topCenter,
                  children: [
                    ProfileAvatar(
                      radius: _avatarRadius,
                      url: profile?.avatarUrl,
                      initials: ProfileHeader.initials(name),
                    ),
                    Positioned(
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xe6222222),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          l.productSellerProfile,
                          maxLines: 1,
                          style: const TextStyle(
                            fontFamily: profileFontFamily,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: profileFontFamily,
                          fontSize: desktop ? 18 : 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (profile != null &&
                          (profile.isProfessional || profile.isPartner))
                        SellerBadge(
                          isProfessional: profile.isProfessional,
                          isPartner: profile.isPartner,
                        ),
                    ],
                  ),
                  if (profile != null) ...[
                    if (profile.username.isNotEmpty || profile.isPartner) ...[
                      const SizedBox(height: 2),
                      // Dòng 2: chip Đối tác rồi đến @tên người dùng
                      Row(
                        children: [
                          if (profile.isPartner) ...[
                            const ListingPartnerBadge(
                              key: ValueKey('partner-badge'),
                            ),
                            const SizedBox(width: 6),
                          ],
                          if (profile.username.isNotEmpty)
                            Flexible(
                              child: Text(
                                '@${profile.username}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: profileFontFamily,
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: onRatingTap,
                      borderRadius: BorderRadius.circular(6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            AppIcons.star,
                            size: 16,
                            color: rated
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              rated
                                  ? l.accRating(
                                      profile.ratingAverage.toStringAsFixed(1),
                                      profile.ratingCount,
                                    )
                                  : l.accNoRating,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: profileFontFamily,
                                fontSize: 14,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          const Icon(
                            AppIcons.chevronRight,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: desktop
                ? desktopContentRadius
                : BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Expanded(
                child: ProfileStat(
                  value: '${profile?.followingCount ?? 0}',
                  label: l.accFollowing,
                  onTap: onFollowingTap,
                ),
              ),
              Expanded(
                child: ProfileStat(
                  value: '${profile?.followerCount ?? 0}',
                  label: l.accFollowers,
                  onTap: onFollowersTap,
                ),
              ),
              Expanded(child: extraStat),
            ],
          ),
        ),
      ],
    );
  }
}
