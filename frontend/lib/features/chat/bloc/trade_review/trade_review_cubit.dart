import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/features/chat/repositories/chat_repository.dart';
import 'trade_review_state.dart';

class TradeReviewCubit extends Cubit<TradeReviewState> {
  TradeReviewCubit({ApiChatRepository? repository})
    : _repository = repository ?? ApiChatRepository(),
      super(TradeReviewState.editing);
  final ApiChatRepository _repository;

  Future<void> submitReview(
    String id, {
    required int stars,
    required List<String> tags,
    required String comment,
  }) async {
    emit(TradeReviewState.submitting);
    try {
      await _repository.submitReview(
        id,
        stars: stars,
        tags: tags,
        comment: comment,
      );
    } finally {
      if (!isClosed) emit(TradeReviewState.editing);
    }
  }
}
