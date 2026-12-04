import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';

import '../../../bloc/followed_partners/followed_partners_cubit.dart';
import '../../../bloc/followed_partners/followed_partners_state.dart';
import '../../../models/followed_partner.dart';
import '../../../widgets/followed_partners_strip.dart';
import '../../../widgets/partner_section_header.dart';

/// Khu "Đối tác bạn theo dõi" đầu trang Đối Tác RoundStore. Ẩn khi chưa theo dõi Đối tác
/// nào hoặc chưa tải được (VD chưa đăng nhập).
class FollowedPartnersSection extends StatelessWidget {
  const FollowedPartnersSection({
    super.key,
    required this.onPartnerTap,
    required this.onSeeAll,
  });

  final ValueChanged<FollowedPartner> onPartnerTap;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return BlocBuilder<FollowedPartnersCubit, FollowedPartnersState>(
      builder: (context, state) {
        final partners = [
          for (final item in state.partners)
            if (item.partner.isFollowing) item,
        ];
        if (partners.isEmpty) return const SizedBox.shrink();
        final fresh = partners.fold(
          0,
          (sum, item) => sum + item.newListingCount,
        );
        return Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PartnerSectionHeader(
                title: l.followPartnersFeedTitle,
                subtitle: fresh > 0
                    ? l.followPartnersFeedNew(fresh)
                    : l.followPartnersCount(state.total),
                highlightSubtitle: fresh > 0,
                trailing: TextButton.icon(
                  key: const ValueKey('followed-partners-see-all'),
                  onPressed: onSeeAll,
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(AppIcons.chevronRight, size: 16),
                  label: Text(l.followPartnersFeedCta),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryDark,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              FollowedPartnersStrip(
                partners: partners,
                onPartnerTap: onPartnerTap,
              ),
            ],
          ),
        );
      },
    );
  }
}
