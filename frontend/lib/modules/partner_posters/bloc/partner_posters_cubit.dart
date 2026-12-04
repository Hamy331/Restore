import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/blocs/safe_emit.dart';

import '../models/partner_poster.dart';
import '../models/partner_poster_overview.dart';
import '../repositories/partner_poster_repository.dart';

enum PartnerPostersStatus { loading, ready, failure }

/// Bộ lọc danh sách poster
enum PosterFilter { all, running, pending, scheduled, rejected, ended }

extension PosterFilterMatch on PosterFilter {
  bool matches(PartnerPoster poster) => switch (this) {
    PosterFilter.all => true,
    PosterFilter.running => poster.state == PartnerPosterState.running,
    PosterFilter.pending => poster.state == PartnerPosterState.pending,
    PosterFilter.scheduled => poster.state == PartnerPosterState.scheduled,
    PosterFilter.rejected => poster.state == PartnerPosterState.rejected,
    PosterFilter.ended =>
      poster.state == PartnerPosterState.ended ||
          poster.state == PartnerPosterState.stopped,
  };
}

class PartnerPostersState extends Equatable {
  const PartnerPostersState({
    this.status = PartnerPostersStatus.loading,
    this.overview,
    this.filter = PosterFilter.all,
    this.busyId,
  });

  final PartnerPostersStatus status;
  final PartnerPosterOverview? overview;
  final PosterFilter filter;

  /// Poster đang được dừng (khóa nút để không bấm hai lần)
  final String? busyId;

  List<PartnerPoster> get visible => [
    for (final poster in overview?.posters ?? const <PartnerPoster>[])
      if (filter.matches(poster)) poster,
  ];

  int count(PosterFilter filter) =>
      (overview?.posters ?? const <PartnerPoster>[])
          .where(filter.matches)
          .length;

  PartnerPostersState copyWith({
    PartnerPostersStatus? status,
    PartnerPosterOverview? overview,
    PosterFilter? filter,
    String? busyId,
    bool clearBusy = false,
  }) => PartnerPostersState(
    status: status ?? this.status,
    overview: overview ?? this.overview,
    filter: filter ?? this.filter,
    busyId: clearBusy ? null : busyId ?? this.busyId,
  );

  @override
  List<Object?> get props => [status, overview, filter, busyId];
}

/// Trang quản lý poster: tải danh sách + hạn mức, lọc, dừng poster
class PartnerPostersCubit extends Cubit<PartnerPostersState>
    with SafeEmit<PartnerPostersState> {
  PartnerPostersCubit({required PartnerPosterRepository repository})
    : _repository = repository,
      super(const PartnerPostersState());

  final PartnerPosterRepository _repository;

  PartnerPosterRepository get repository => _repository;

  Future<void> load() async {
    emit(state.copyWith(status: PartnerPostersStatus.loading));
    await refresh();
  }

  Future<void> refresh() async {
    try {
      final overview = await _repository.overview();
      emit(
        state.copyWith(status: PartnerPostersStatus.ready, overview: overview),
      );
    } catch (_) {
      emit(state.copyWith(status: PartnerPostersStatus.failure));
    }
  }

  void setFilter(PosterFilter filter) => emit(state.copyWith(filter: filter));

  /// Dừng / hủy poster. Trả về mã lỗi (null nếu thành công) và số xu được hoàn
  Future<({String? error, int refunded})> stop(String id) async {
    if (state.busyId != null) return (error: null, refunded: 0);
    emit(state.copyWith(busyId: id));
    try {
      final result = await _repository.stop(id);
      await refresh();
      return (error: null, refunded: result.refunded);
    } on PartnerPosterException catch (error) {
      await refresh();
      return (error: error.code, refunded: 0);
    } catch (_) {
      return (error: 'NETWORK', refunded: 0);
    } finally {
      emit(state.copyWith(clearBusy: true));
    }
  }
}
