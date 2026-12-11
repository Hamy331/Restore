import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/features/content/repositories/support_repository.dart';
import 'package:restore/features/content/models/support_ticket.dart';
import 'support_state.dart';

class SupportCubit extends Cubit<SupportState> {
  SupportCubit({SupportRepository? repository})
    : _repository = repository ?? SupportRepository(),
      super(const SupportState());
  final SupportRepository _repository;
  Future<List<SupportTicket>> tickets() => _repository.tickets();
  Future<SupportTicket?> ticket(String id) => _repository.ticket(id);
  Future<void> reply(String id, String text) => _repository.reply(id, text);
  Future<String> create(
    String subject,
    String content, {
    required List<String> images,
  }) => _repository.create(subject, content, images: images);
  Future<void> search(String query) async {
    if (state.searching || query.length < 2) return;
    final previous = state;
    emit(
      SupportState(
        results: previous.results,
        query: previous.query,
        searching: true,
      ),
    );
    try {
      final results = await _repository.search(query);
      if (!isClosed) emit(SupportState(results: results, query: query));
    } on SupportException {
      if (!isClosed) {
        emit(
          SupportState(
            results: previous.results,
            query: previous.query,
            failed: true,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) emit(previous);
      rethrow;
    }
  }
}
