import 'dart:math';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/blocs/safe_emit.dart';
import '../models/assistant_reply.dart';
import '../repositories/assistant_repository.dart';

String _uuid() {
  final random = Random.secure();
  final bytes = List.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 15) | 64;
  bytes[8] = (bytes[8] & 63) | 128;
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

class AiAssistantState {
  const AiAssistantState({
    this.turns = const [],
    this.busy = false,
    this.error,
    this.stage,
  });
  final List<AssistantTurn> turns;

  /// Đang chờ máy chủ trả lời
  final bool busy;
  final String? error;

  /// Bước máy chủ đang làm (sự kiện SSE `status`), VD "searching_listings"
  final String? stage;

  /// Lượt cuối chưa có câu trả lời (lỗi): phải bấm Thử lại trước khi hỏi tiếp
  bool get canRetry => turns.isNotEmpty && turns.last.reply == null;

  /// Gửi được câu mới: không bận và không có lượt lỗi đang chờ thử lại
  bool get canSend => !busy && !canRetry;
}

class AiAssistantCubit extends Cubit<AiAssistantState>
    with SafeEmit<AiAssistantState> {
  AiAssistantCubit({AssistantRepository? repository})
    : _repository = repository ?? AssistantRepository(),
      super(const AiAssistantState());
  final AssistantRepository _repository;
  String _conversationId = _uuid();
  CancelToken? _cancel;
  DateTime? startedAt = DateTime.now();
  int historyLoads = 0;

  Future<void> restoreLatest() async {
    _update(busy: true);
    try {
      final recent = await listRecent();
      if (isClosed) return;
      if (recent.isNotEmpty) {
        await _loadHistory(recent.first.id);
      } else {
        _update();
      }
    } catch (error) {
      _update(error: _message(error));
    }
  }

  void _update({
    List<AssistantTurn>? turns,
    bool busy = false,
    String? error,
    String? stage,
  }) {
    emit(
      AiAssistantState(
        turns: turns ?? state.turns,
        busy: busy,
        error: error,
        stage: stage,
      ),
    );
  }

  /// Nhận câu hỏi từ _send() của View hoặc từ gợi ý sau câu trả lời.
  Future<void> submitted(String value) async {
    // 1. Bỏ khoảng trắng hai đầu và kiểm tra điều kiện gửi.
    final message = value.trim();
    if (!state.canSend || message.isEmpty || message.length > 2000) return;

    // 2. Tạo mã cho lượt mới và hiện ngay câu hỏi trên màn hình.
    final turn = AssistantTurn(id: _uuid(), input: message);
    _update(turns: [...state.turns, turn], busy: true);

    // 3. Chờ Repository gửi câu hỏi và đọc phản hồi từ máy chủ.
    await _sendTurn(turn);
  }

  Future<void> retry() async {
    if (state.busy || !state.canRetry) return;
    _update(busy: true);
    // Giữ requestId để máy chủ có thể trả kết quả cũ nếu lượt này đã được lưu.
    await _sendTurn(state.turns.last);
  }

  /// Cả gửi mới và thử lại đều đi qua hàm này.
  Future<void> _sendTurn(AssistantTurn turn) async {
    // Khi Cubit đóng, close() dùng token này để hủy request đang chạy.
    _cancel = CancelToken();
    try {
      // 1. Gọi sendMessage() trong assistant_repository.dart và chờ sự kiện done.
      final reply = await _repository.sendMessage(
        _conversationId, // ID hội thoại nằm trên URL
        turn.id, // requestId trong JSON
        turn.input, // message trong JSON
        cancelToken: _cancel,
        // 2. Trong lúc chờ, cập nhật dòng trạng thái như “Đang tìm sản phẩm…”.
        onEvent: (event) {
          if (isClosed || event['type'] != 'status') return;
          _update(busy: true, stage: event['stage'] as String?);
        },
      );
      // 3. Thay lượt đang chờ bằng lượt có câu trả lời để View hiện AssistantAnswer.
      _update(
        turns: [
          ...state.turns.take(state.turns.length - 1),
          AssistantTurn(id: turn.id, input: turn.input, reply: reply),
        ],
      );
    } catch (error) {
      // Giữ câu hỏi chưa có phản hồi để người dùng có thể bấm Thử lại.
      _update(error: _message(error));
    } finally {
      _cancel = null;
    }
  }

  Future<List<({String id, String title})>> listRecent({String? after}) =>
      _repository.listRecent(after: after);

  Future<void> startOver() async {
    if (state.busy) return;
    _conversationId = _uuid();
    startedAt = DateTime.now();
    emit(const AiAssistantState());
  }

  Future<void> openConversation(String id) async {
    if (state.busy) return;
    _update(busy: true);
    try {
      await _loadHistory(id);
    } catch (error) {
      _update(error: _message(error));
    }
  }

  Future<void> _loadHistory(String id) async {
    final turns = await _repository.history(id);
    if (isClosed) return;
    _conversationId = id;
    startedAt = null;
    historyLoads++;
    _update(turns: turns);
  }

  String _message(Object error) {
    if (error is AssistantStreamException) {
      return error.message;
    }
    if (error is DioException) {
      final body = error.response?.data;
      if (body is Map && body['error'] is String) {
        return body['error'] as String;
      }
    }
    return 'Chưa thể kết nối với AI. Bạn có thể thử lại.';
  }

  @override
  Future<void> close() {
    _cancel?.cancel('Assistant closed');
    return super.close();
  }
}
