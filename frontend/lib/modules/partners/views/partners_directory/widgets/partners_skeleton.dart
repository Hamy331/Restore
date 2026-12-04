import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/shared/widgets/listing/app_listing_grid_skeleton.dart';

import '../../../widgets/partner_poster_carousel.dart';
import 'partner_card.dart';
import 'partners_responsive.dart';

/// Khung chờ khi đang tải trang: banner, dải tóm tắt, một hàng thẻ Đối tác và
/// lưới tin. Chia cột theo bề ngang giống trang thật để không nhảy bố cục.
class PartnersSkeleton extends StatelessWidget {
  const PartnersSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    Widget block({double? width, required double height, double radius = 18}) =>
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: AppColors.fill,
            borderRadius: BorderRadius.circular(radius),
          ),
        );

    /// Hàng [count] khối cùng cỡ chia đều bề ngang
    Widget row(int count, {required double height, double radius = 18}) => Row(
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(
            child: block(height: height, radius: radius),
          ),
        ],
      ],
    );

    return LayoutBuilder(
      builder: (context, box) {
        final bannerColumns = PartnerPosterCarousel.columnsFor(box.maxWidth);
        final partnerColumns = partnerGridColumns(
          box.maxWidth - 32,
          minWidth: 260,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: row(bannerColumns, height: 184, radius: 22),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: block(height: 40, radius: 16),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: block(width: 180, height: 18, radius: 8),
              ),
            ),
            const SizedBox(height: 12),
            if (partnerColumns == null)
              SizedBox(
                height: PartnerCard.height,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: 2,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (_, _) => block(
                    width: PartnerCard.width,
                    height: PartnerCard.height,
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: row(partnerColumns, height: PartnerCard.height),
              ),
            const SizedBox(height: 24),
            const AppListingGridSkeleton(rows: 1),
          ],
        );
      },
    );
  }
}
