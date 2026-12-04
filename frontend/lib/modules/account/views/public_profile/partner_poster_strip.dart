import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/data/models/running_poster_model.dart';

import '../../../partners/widgets/partner_poster_carousel.dart';

/// Poster đang chạy của Đối tác (`storefront.posters`), ngay dưới phần đầu
/// trang cá nhân. Không có poster thì không hiện gì.
class PartnerPosterStrip extends StatelessWidget {
  const PartnerPosterStrip({super.key, required this.posters});

  final List<RunningPosterModel> posters;

  @override
  Widget build(BuildContext context) {
    if (posters.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 12),
      child: PartnerPosterCarousel(
        key: const ValueKey('partner-poster-strip'),
        posters: posters,
        // Poster gắn tin thì mở tin; không gắn thì đang ở chính trang cá nhân
        onTap: (poster) {
          final listingId = poster.listingId;
          if (listingId != null) context.push('/listings/$listingId');
        },
      ),
    );
  }
}
