import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/features/boost/bloc/boost_listing_cubit.dart';
import 'package:flutter/material.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/boost/models/listing_promotion.dart';
import 'package:restore/features/boost/repositories/promotion_repository.dart';
import 'package:restore/features/boost/widgets/listing_placement_view.dart';

import 'product_detail_section.dart';

/// "Vị trí tin đăng" trên trang chi tiết, chỉ chủ tin thấy: tin đang ở trang
/// mấy của danh mục, kèm nút đẩy tin khi chưa ở trang đầu. Không tải được
/// hoặc tin không hiển thị thì ẩn.
class ProductDetailPlacement extends StatelessWidget {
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
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        BoostListingCubit(listingId: listingId, repository: repository),
    child: _ProductDetailPlacementBody(onBoost: onBoost),
  );
}

class _ProductDetailPlacementBody extends StatefulWidget {
  const _ProductDetailPlacementBody({required this.onBoost});
  final VoidCallback onBoost;
  @override
  State<_ProductDetailPlacementBody> createState() =>
      _ProductDetailPlacementState();
}

class _ProductDetailPlacementState extends State<_ProductDetailPlacementBody> {
  late final _placement = context.read<BoostListingCubit>().loadPlacement();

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
