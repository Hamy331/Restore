import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/features/content/repositories/report_repository.dart';
import 'report_state.dart';

class ReportCubit extends Cubit<ReportState> {
  ReportCubit({ReportRepository? repository})
    : _repository = repository ?? ReportRepository(),
      super(const ReportState());
  final ReportRepository _repository;
  Future<List<ListingReportReason>> loadReasons() async {
    emit(ReportState(reasons: state.reasons));
    try {
      final reasons = await _repository.getReasons();
      if (!isClosed) emit(ReportState(reasons: reasons, loading: false));
      return reasons;
    } catch (_) {
      if (!isClosed) {
        emit(ReportState(reasons: state.reasons, loading: false, failed: true));
      }
      rethrow;
    }
  }

  Future<void> submitListing({
    required String listingId,
    required ListingReportReason reason,
    required String phone,
    required String email,
  }) => _repository.submitListing(
    listingId: listingId,
    reason: reason,
    phone: phone,
    email: email,
  );
  Future<void> submitUser({
    required String userId,
    required String username,
    required String reason,
  }) => _repository.submitUser(
    userId: userId,
    username: username,
    reason: reason,
  );
}
