import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/listing/listing_partner_badge.dart';
import 'package:restore/shared/widgets/app_local_image.dart';

import 'package:restore/data/models/partner_model.dart';
import '../../../widgets/partner_follow_button.dart';
import '../../../widgets/partner_avatar.dart';
import '../../../widgets/partner_stats_row.dart';

/// Thẻ Đối tác trong hàng cuộn ngang: ảnh bìa, ảnh đại diện nổi lên mép bìa,
/// nút theo dõi, tên kèm nhãn Đối tác, chính sách bảo hành / đổi trả và số liệu
class PartnerCard extends StatelessWidget {
  final PartnerModel item;
  final VoidCallback onTap;
  final VoidCallback onFollowTap;

  /// Trong lưới (tablet / desktop): thẻ giãn theo ô thay vì rộng cố định
  final bool expand;

  const PartnerCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onFollowTap,
    this.expand = false,
  });

  static const double width = 280;
  static const double height = 232;
  static const double _coverHeight = 100;
  static const double _logoSize = 60;
  static const double _padding = 16;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final accent = PartnerAvatar.accentOf(item);
    final coverUrl = item.coverUrl;
    final policy = item.partnerPolicy;

    return SizedBox(
      width: expand ? null : width,
      height: height,
      child: Material(
        color: AppColors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.border.withValues(alpha: 0.8)),
        ),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              // Bìa: ảnh bìa trang cá nhân hoặc dải màu nhận diện có hoạ tiết khiên
              SizedBox(
                height: _coverHeight,
                width: double.infinity,
                child: coverUrl != null
                    ? AppLocalImage(path: coverUrl, cacheWidth: 700)
                    : DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color.lerp(accent, Colors.white, 0.55)!,
                              Color.lerp(accent, Colors.white, 0.82)!,
                            ],
                          ),
                        ),
                        child: Align(
                          alignment: const Alignment(1.15, -1.6),
                          child: Icon(
                            AppIcons.shield,
                            size: 88,
                            color: accent.withValues(alpha: 0.14),
                          ),
                        ),
                      ),
              ),
              Positioned(
                left: _padding,
                top: _coverHeight - _logoSize / 2,
                child: PartnerAvatar(partner: item, size: _logoSize),
              ),
              Positioned(
                right: _padding,
                top: _coverHeight + 12,
                child: PartnerFollowButton(
                  following: item.isFollowing,
                  accent: accent,
                  onTap: onFollowTap,
                ),
              ),
              Positioned(
                left: _padding,
                right: _padding,
                bottom: _padding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            item.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const ListingPartnerBadge(),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      policy != null
                          ? l.partnerPolicyLine(
                              policy.warrantyMonths,
                              policy.returnDays,
                            )
                          : '@${item.username}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    PartnerStatsRow(partner: item),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
