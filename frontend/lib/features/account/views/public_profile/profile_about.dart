import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/utils/formatters/time_ago_formatter.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/listing/listing_partner_badge.dart';
import 'package:restore/features/account/models/profile_models.dart';

/// Tab Giới thiệu: bio, nhãn (đã xác minh, Professional, Đối tác
/// kèm chính sách) và thông tin tài khoản (ngày tham gia, người theo dõi, tin đăng)
class ProfileAbout extends StatefulWidget {
  const ProfileAbout({
    super.key,
    required this.profile,
    required this.followerCount,
    this.onFollowers,
    this.onFollowing,
  });

  final ProfileData profile;
  final int followerCount;
  final VoidCallback? onFollowers, onFollowing;

  @override
  State<ProfileAbout> createState() => _ProfileAboutState();
}

class _ProfileAboutState extends State<ProfileAbout>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final p = widget.profile, s = p.storefront;
    final l = AppLocalizations.of(context)!;
    final policy = s.isPartner ? s.partnerPolicy : null;
    final bio = p.bio?.trim() ?? '';
    const heading = TextStyle(fontSize: 17, fontWeight: FontWeight.w600);
    return ListView(
      key: const ValueKey('profile-about'),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
      children: [
        if (bio.isNotEmpty) ...[
          Text(
            bio,
            key: const ValueKey('about-bio'),
            style: const TextStyle(fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 16),
        ],
        if (p.phoneVerified)
          _Row(
            key: const ValueKey('about-verified'),
            icon: AppIcons.verified,
            color: AppColors.success,
            title: l.sellerBadgeVerifiedTitle,
            subtitle: l.sellerBadgeVerifiedBody,
          ),
        if (s.isPartner)
          _Row(
            key: const ValueKey('about-partner'),
            icon: AppIcons.shield,
            color: const Color(0xFF2563EB),
            title: l.sellerPartnerBadge,
            subtitle: policy != null
                ? l.partnerPolicyLine(policy.warrantyMonths, policy.returnDays)
                : l.sellerBadgePartnerBody,
          )
        else if (s.isProfessional)
          _Row(
            key: const ValueKey('about-professional'),
            icon: AppIcons.pro,
            leading: const Align(
              alignment: Alignment.centerLeft,
              child: ProfessionalMark(size: 22),
            ),
            title: l.sellerProfessionalBadge,
            subtitle: l.sellerBadgeProfessionalBody,
          ),
        if (p.phoneVerified || s.isProfessional || s.isPartner)
          const SizedBox(height: 16),
        Text(l.profAccountDetails, style: heading),
        const SizedBox(height: 6),
        if (p.joined != null)
          _Row(
            icon: AppIcons.calendar,
            title: l.productSellerJoined(
              DateFormat.yMMM(l.localeName).format(p.joined!.toLocal()),
            ),
          ),
        _Row(
          icon: AppIcons.user,
          title: l.profFollowers(widget.followerCount),
          onTap: widget.onFollowers,
        ),
        _Row(
          icon: Icons.person_outline,
          title: l.profFollowing(p.followingCount),
          onTap: widget.onFollowing,
        ),
        _Row(icon: AppIcons.listings, title: l.profSelling(s.listings, s.sold)),
        if (p.lastActive != null)
          _Row(
            icon: Icons.circle,
            iconSize: 10,
            color: p.online ? AppColors.success : AppColors.textSecondary,
            title:
                '${l.sellerActivity} · ${TimeAgoFormatter.format(p.lastActive!, l)}',
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.color = AppColors.textSecondary,
    this.iconSize = 22,
    this.onTap,
    this.leading,
  });

  /// Hình tự vẽ thay cho [icon] (VD dấu Professional)
  final Widget? leading;
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color color;
  final double iconSize;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            height: 22,
            child: leading ?? Icon(icon, size: iconSize, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 15)),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      subtitle!,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
              ],
            ),
          ),
          if (onTap != null)
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: AppColors.textSecondary,
            ),
        ],
      ),
    ),
  );
}
