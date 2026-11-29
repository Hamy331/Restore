import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/blocs/safe_emit.dart';

import '../repositories/plans_repository.dart';
import '../utils/plan_session.dart';
import 'plans_state.dart';

/// Trang gói Business: danh sách so sánh, kỳ mua và gói đang dùng.
class PlansCubit extends Cubit<PlansState> with SafeEmit<PlansState> {
  PlansCubit({PlansRepository? repository})
    : repository = repository ?? PlansRepository(),
      super(const PlansState());

  final PlansRepository repository;

  Future<void> load({bool showLoading = true}) async {
    if (showLoading) emit(state.copyWith(status: PlansStatus.loading));
    try {
      final results = await (repository.packages(), repository.current()).wait;
      if (isClosed) return;
      final (packages, current) = results;
      PlanSession.apply(current);
      emit(
        state.copyWith(
          status: PlansStatus.ready,
          packages: [...packages]
            ..sort((a, b) => a.priorityLevel.compareTo(b.priorityLevel)),
          current: current,
        ),
      );
    } catch (_) {
      emit(state.copyWith(status: PlansStatus.failure));
    }
  }

  /// Giữ kỳ đang chọn khi làm mới danh sách hoặc quay lại sau thanh toán.
  void selectPeriod(int periodMonths) {
    if (periodMonths != 1 && periodMonths != 12) return;
    emit(state.copyWith(periodMonths: periodMonths));
  }

  /// Trả xu và kích hoạt gói rồi tải lại; lỗi nghiệp vụ được chuyển cho màn gọi.
  Future<void> subscribe(String packageId, {int periodMonths = 1}) async {
    await repository.subscribe(packageId, periodMonths: periodMonths);
    if (isClosed) return;
    await load(showLoading: false);
  }
}
