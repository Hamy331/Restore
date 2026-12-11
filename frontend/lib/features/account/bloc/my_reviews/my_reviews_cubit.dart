import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/my_reviews_repository.dart';
import 'my_reviews_state.dart';

/// Danh sách giao dịch của trang Đánh giá của tôi / Lịch sử giao dịch,
/// tải từng trang theo bộ lọc [MyReviewsState.status].
class MyReviewsCubit extends Cubit<MyReviewsState> {
  MyReviewsCubit(this._repository, {required MyReviewStatus status})
    : super(MyReviewsState(status: status));

  final MyReviewsRepository _repository;

  /// Lần tải mới nhất: kết quả của lần cũ hơn (đổi bộ lọc giữa chừng) bị bỏ
  int _request = 0;

  /// [reset]: tải lại từ trang 1; không thì tải trang kế tiếp.
  Future<void> load({bool reset = false}) async {
    if (state.loading && !reset) return;
    final request = ++_request;
    final page = reset ? 1 : state.page + 1;
    emit(
      reset
          ? state.copyWith(
              loading: true,
              failed: false,
              page: 0,
              items: const [],
              hasMore: false,
            )
          : state.copyWith(loading: true, failed: false),
    );
    try {
      final result = await _repository.fetch(state.status, page);
      if (isClosed || request != _request) return;
      emit(
        state.copyWith(
          items: [...state.items, ...result.items],
          page: page,
          hasMore: result.hasMore,
          loading: false,
        ),
      );
    } catch (_) {
      if (isClosed || request != _request) return;
      emit(state.copyWith(failed: true, loading: false));
    }
  }

  /// Đổi bộ lọc rồi tải lại từ đầu
  Future<void> setStatus(MyReviewStatus status) {
    emit(state.copyWith(status: status));
    return load(reset: true);
  }
}
