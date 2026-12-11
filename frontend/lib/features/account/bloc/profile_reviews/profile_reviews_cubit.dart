import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/features/account/repositories/profile_repository.dart';
import 'package:restore/features/content/repositories/report_repository.dart';
import 'package:restore/features/account/models/profile_models.dart';
import 'profile_reviews_state.dart';

class ProfileReviewsCubit extends Cubit<ProfileReviewsState> {
  ProfileReviewsCubit(
    ProfileData profile, {
    ApiProfileRepository? profiles,
    ReportRepository? reports,
  }) : _profiles = profiles ?? ApiProfileRepository(),
       _reports = reports ?? ReportRepository(),
       super(
         ProfileReviewsState(
           count: profile.ratingCount,
           average: profile.ratingAverage.toDouble(),
         ),
       );
  final ApiProfileRepository _profiles;
  final ReportRepository _reports;
  int _request = 0;

  Future<void> fetch(
    String userId, {
    required String role,
    required String sort,
    bool reset = false,
  }) async {
    if (!reset && state.busy) return;
    final request = ++_request;
    emit(state.loading(reset));
    final next = state.page + 1;
    try {
      final data = await _profiles.reviews(
        userId,
        page: next,
        role: role,
        sort: sort,
      );
      if (isClosed || request != _request) return;
      emit(
        ProfileReviewsState(
          rows: [...state.rows, ...(data['items'] as List).cast<Map>()],
          tags: data['tags'] as List,
          page: next,
          count: data['count'] as int,
          average: (data['average'] as num).toDouble(),
          more: data['hasMore'] == true,
        ),
      );
    } catch (_) {
      if (!isClosed && request == _request) emit(state.failure());
    }
  }

  Future<void> replyToReview(String id, String text) =>
      _profiles.replyToReview(id, text);
  Future<void> submitReview({
    required String reviewId,
    required String reason,
  }) => _reports.submitReview(reviewId: reviewId, reason: reason);
}
