import 'package:flutter/material.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/modules/boost/models/listing_promotion.dart';
import 'package:restore/modules/boost/repositories/promotion_repository.dart';
import 'package:restore/modules/boost/widgets/listing_placement_view.dart';

import 'product_detail_section.dart';

/// "Vị trí tin đăng" trên trang chi tiết, chỉ chủ tin thấy: tin đang ở trang
/// mấy của danh mục, kèm nút đẩy tin khi chưa ở trang đầu. Không tải được
/// hoặc tin không hiển thị thì ẩn.
class ProductDetailPlacement extends StatefulWidget {
  const ProductDetailPlacement({
    super.key,
    required this.listingId,
    required this.onBoost,
    this.repository,
  });

  final String listingId;
  final VoidCallback onBoost;
  final PromotionRepository? repository;

  @override
  State<ProductDetailPlacement> createState() => _ProductDetailPlacementState();
}

class _ProductDetailPlacementState extends State<ProductDetailPlacement> {
  late final Future<ListingPlacement?> _placement = _load();

  Future<ListingPlacement?> _load() async {
    try {
      return await (widget.repository ?? PromotionRepository()).placement(
        widget.listingId,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<ListingPlacement?>(
    future: _placement,
    builder: (context, snapshot) {
      final placement = snapshot.data;
      if (placement == null) return const SizedBox.shrink();
      return ProductDetailSection(
        title: AppLocalizations.of(context)!.promoPlaceTitle,
        child: ListingPlacementView(
          placement: placement,
          onBoost: widget.onBoost,
        ),
      );
    },
  );
}
