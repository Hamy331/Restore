import 'package:flutter/material.dart';

import 'package:restore/data/models/partner_model.dart';
import '../../../widgets/partner_section_header.dart';
import 'partner_card.dart';
import 'partners_responsive.dart';

/// Một khu Đối tác (Đối tác nổi bật, Đối tác mới...): tiêu đề kèm nhãn
/// màu của khu và hàng thẻ Đối tác cuộn ngang
class PartnerCarousel extends StatelessWidget {
  final String title;
  final String subtitle;
  final String eyebrow;
  final Color accent;
  final List<PartnerModel> partners;
  final ValueChanged<PartnerModel> onPartnerTap;
  final ValueChanged<PartnerModel> onFollowTap;

  const PartnerCarousel({
    super.key,
    required this.title,
    required this.subtitle,
    required this.eyebrow,
    required this.accent,
    required this.partners,
    required this.onPartnerTap,
    required this.onFollowTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PartnerSectionHeader(
          title: title,
          subtitle: subtitle,
          eyebrow: eyebrow,
          accent: accent,
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, box) {
            final columns = partnerGridColumns(
              box.maxWidth - 32,
              minWidth: 260,
            );
            // Điện thoại: hàng cuộn ngang. Tablet / desktop: lưới, không cuộn
            if (columns == null) {
              return SizedBox(
                // Chừa chỗ cho bóng của thẻ
                height: PartnerCard.height + 4,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: partners.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 14),
                  itemBuilder: (_, index) {
                    final item = partners[index];
                    return Align(
                      alignment: Alignment.topCenter,
                      child: PartnerCard(
                        item: item,
                        onTap: () => onPartnerTap(item),
                        onFollowTap: () => onFollowTap(item),
                      ),
                    );
                  },
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 4),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  mainAxisExtent: PartnerCard.height,
                ),
                itemCount: partners.length,
                itemBuilder: (_, index) {
                  final item = partners[index];
                  return PartnerCard(
                    item: item,
                    expand: true,
                    onTap: () => onPartnerTap(item),
                    onFollowTap: () => onFollowTap(item),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}
