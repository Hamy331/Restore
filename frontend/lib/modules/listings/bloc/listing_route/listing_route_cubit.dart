import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/product_detail_repository.dart';

/// Kết quả đổi mã số ngắn sang mã tin: chưa có [listingId] và không [failed]
/// là đang hỏi máy chủ.
class ListingRouteState {
  const ListingRouteState({this.listingId, this.failed = false});

  final String? listingId;
  final bool failed;
}

/// Route `/listings/<tên>-<mã số ngắn>` khi mở link trực tiếp / tải lại trang:
/// hỏi máy chủ mã tin của [shortId] để mở trang chi tiết.
class ListingRouteCubit extends Cubit<ListingRouteState> {
  ListingRouteCubit(this._repository, this.shortId)
    : super(const ListingRouteState());

  final ProductDetailRepository _repository;
  final int shortId;

  /// Hỏi (lại) máy chủ; lỗi thì [ListingRouteState.failed] để hiện nút thử lại
  Future<void> resolve() async {
    emit(const ListingRouteState());
    try {
      final id = await _repository.resolveShortId(shortId);
      if (!isClosed) emit(ListingRouteState(listingId: id));
    } catch (_) {
      if (!isClosed) emit(const ListingRouteState(failed: true));
    }
  }
}
