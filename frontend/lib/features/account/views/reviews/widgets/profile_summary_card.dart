import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/listing/listing_partner_badge.dart';

import '../../../models/profile_models.dart';
import '../../../widgets/profile_header.dart';
import '../../public_profile/seller_profile_summary.dart';

/// Thẻ hồ sơ ở đầu trang đánh giá: avatar, tên kèm dấu đã xác minh số điện
/// thoại, nhãn Professional / Đối tác, điểm đánh giá, số đơn đã bán và thời
/// gian ở RoundStore.
class ProfileSummaryCard extends StatelessWidget {
  const ProfileSummaryCard({super.key, required this.profile});

  final ProfileData profile;

  static const _bodyHeight = 160.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _bodyHeight,
    child: _Face(
      background: const [Color(0xfff7f7f9), Color(0xffeef0f6)],
      child: _Front(profile: profile),
    ),
  );
}

class _Face extends StatelessWidget {
  const _Face({required this.child, required this.background});
  final Widget child;
  final List<Color> background;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(
          color: Color(0x14000000),
          blurRadius: 16,
          offset: Offset(0, 6),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          SizedBox(
            height: ProfileSummaryCard._bodyHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: background,
                    ),
                  ),
                ),
                // Vệt sáng trang trí góc phải
                Positioned(
                  right: -40,
                  top: -30,
                  child: Container(
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.45),
                    ),
                  ),
                ),
                Padding(padding: const EdgeInsets.all(18), child: child),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Front extends StatelessWidget {
  const _Front({required this.profile});
  final ProfileData profile;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!, p = profile, s = p.storefront;
    final theme = Theme.of(context).textTheme;
    final name = storefrontName(p);
    Widget stat(Widget value, String label) => Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          value,
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
    final bold = theme.titleMedium?.copyWith(fontWeight: FontWeight.w600);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ProfileAvatar(
              radius: 24,
              url: p.avatarUrl,
              initials: ProfileHeader.initials(name),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: name),
                        // Professional / Đối tác chỉ mang dấu cửa hàng, dấu tích
                        // xanh dành cho người bán chưa có gói
                        if (p.phoneVerified &&
                            !(s.isProfessional || s.isPartner))
                          const WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: Padding(
                              padding: EdgeInsets.only(left: 6),
                              child: Icon(
                                AppIcons.verified,
                                size: 20,
                                color: AppColors.success,
                              ),
                            ),
                          ),
                        if (s.isProfessional || s.isPartner)
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: SellerBadge(
                                isProfessional: s.isProfessional,
                                isPartner: s.isPartner,
                              ),
                            ),
                          ),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  // Dòng 2: chip Đối tác
                  if (s.isPartner) ...[
                    const SizedBox(height: 4),
                    const ListingPartnerBadge(key: ValueKey('partner-badge')),
                  ],
                ],
              ),
            ),
          ],
        ),
        const Spacer(),
        Row(
          children: [
            stat(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    p.ratingCount > 0
                        ? p.ratingAverage.toStringAsFixed(1)
                        : '—',
                    style: bold,
                  ),
                  const Icon(
                    Icons.star_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ],
              ),
              l.reviewCount(p.ratingCount),
            ),
            stat(Text('${s.sold}', style: bold), l.revOrders),
            if (p.joined != null)
              stat(
                Text(profileTenure(l, p.joined!), style: bold),
                l.profOnRestore,
              ),
          ],
        ),
      ],
    );
  }
}
