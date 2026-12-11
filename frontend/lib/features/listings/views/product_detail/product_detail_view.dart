import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/ui/layouts/t_responsive_layout.dart';
import 'package:restore/data/models/listing_model.dart';

import '../../bloc/listing_route/listing_route_cubit.dart';
import '../../bloc/product_detail/product_detail_cubit.dart';
import '../../repositories/product_detail_repository.dart';
import 'product_detail_mobile_view.dart';
import 'product_detail_desktop_view.dart';
import 'package:restore/core/routes/slug.dart';

/// Route `/listings/:id`. [preview] là tin từ thẻ vừa bấm (truyền qua
/// `extra`) để hiện ngay ảnh bìa trong lúc tải chi tiết.
class ProductDetailView extends StatelessWidget {
  final String listingId;
  final ListingModel? preview;

  const ProductDetailView({super.key, required this.listingId, this.preview});

  static const String path = '/listings/:id';

  /// Đường dẫn mở tin [id]; có [title] thì URL kèm tên dễ đọc
  static String location(String id, {String? title, int? shortId}) =>
      slugPath('/listings', shortId?.toString() ?? id, title);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductDetailCubit(
        listingId: listingId,
        preview: preview,
        repository: ApiProductDetailRepository(),
      )..load(),
      child: const TResponsiveLayout(
        mobile: ProductDetailMobileView(),
        desktop: ProductDetailDesktopView(),
      ),
    );
  }
}

/// Route `/listings/:id`: `:id` là `<tên>-<mã số ngắn>` (hoặc UUID kiểu cũ).
/// Có [preview] hoặc UUID thì mở thẳng; chỉ có mã số ngắn thì hỏi server đổi
/// sang mã tin (khi mở link trực tiếp / tải lại trang).
class ListingRouteView extends StatelessWidget {
  const ListingRouteView({super.key, required this.param, this.preview});

  final String param;
  final ListingModel? preview;

  @override
  Widget build(BuildContext context) {
    final preview = this.preview;
    if (preview != null) {
      return ProductDetailView(listingId: preview.id, preview: preview);
    }
    if (hasUuid(param)) {
      return ProductDetailView(listingId: idFromSlug(param));
    }
    final shortId = shortIdFromSlug(param);
    if (shortId == null) return ProductDetailView(listingId: param);
    return BlocProvider(
      create: (_) =>
          ListingRouteCubit(ApiProductDetailRepository(), shortId)..resolve(),
      child: BlocBuilder<ListingRouteCubit, ListingRouteState>(
        builder: (context, state) {
          final id = state.listingId;
          if (id != null) return ProductDetailView(listingId: id);
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: state.failed
                  ? TextButton(
                      onPressed: context.read<ListingRouteCubit>().resolve,
                      child: const Text('Retry'),
                    )
                  : const CircularProgressIndicator(),
            ),
          );
        },
      ),
    );
  }
}
