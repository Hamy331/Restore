import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';

import '../models/followed_partner.dart';
import 'partner_avatar.dart';

/// Dải ngang các Đối tác đang theo dõi: logo, tên và chấm số tin mới
class FollowedPartnersStrip extends StatelessWidget {
  const FollowedPartnersStrip({
    super.key,
    required this.partners,
    required this.onPartnerTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  final List<FollowedPartner> partners;
  final ValueChanged<FollowedPartner> onPartnerTap;
  final EdgeInsetsGeometry padding;

  static const double _itemWidth = 72;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 98,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: partners.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = partners[index];
          final model = item.partner;
          return InkWell(
            key: ValueKey('followed-partner-${item.id}'),
            borderRadius: BorderRadius.circular(16),
            onTap: () => onPartnerTap(item),
            child: SizedBox(
              width: _itemWidth,
              child: Column(
                children: [
                  const SizedBox(height: 6),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      PartnerAvatar(partner: model, size: 56),
                      if (item.newListingCount > 0)
                        Positioned(
                          top: -5,
                          right: -7,
                          child: Container(
                            constraints: const BoxConstraints(minWidth: 20),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.error,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.surface,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              item.newListingCount > 99
                                  ? '99+'
                                  : '${item.newListingCount}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 10.5,
                                height: 1.2,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    model.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
