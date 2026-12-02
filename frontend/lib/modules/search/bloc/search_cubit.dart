import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/search_history_entry.dart';
import '../repositories/search_repository.dart';
import 'search_state.dart';

/// Trang tìm kiếm: gợi ý tìm nhanh, lịch sử và gợi ý theo nội dung đang gõ
class SearchCubit extends Cubit<SearchState> {
  SearchCubit({
    required SearchRepository searchRepository,
    String query = '',
    this.showHistory = true,
    this.historyOwner,
  }) : _repository = searchRepository,
       super(
         SearchState(
           query: query.trim(),
           trending: _lastTrending,
           history: showHistory && historyOwner != null
               ? _lastHistory[historyOwner] ?? const []
               : const [],
         ),
       );

  final SearchRepository _repository;

  /// Lịch sử tìm kiếm lưu theo tài khoản: khách không có lịch sử
  final bool showHistory;

  /// Tài khoản của lịch sử (id người dùng): có thì lần mở sau hiện ngay
  /// lịch sử lần trước trong lúc tải lại
  final String? historyOwner;

  /// Gợi ý tìm nhanh và lịch sử lần mở trước (trong phiên chạy app): mở lại
  /// trang thì hiện ngay thay vì trống rồi các phần lần lượt đẩy nhau xuống
  static List<String> _lastTrending = const [];
  static final Map<String, List<SearchHistoryEntry>> _lastHistory = {};

  @visibleForTesting
  static void clearCache() {
    _lastTrending = const [];
    _lastHistory.clear();
  }

  /// Chờ người dùng ngừng gõ một chút rồi mới hỏi gợi ý
  static const Duration _debounce = Duration(milliseconds: 250);
  Timer? _debounceTimer;

  @override
  void emit(SearchState state) {
    // Bỏ qua kết quả về muộn sau khi trang đã đóng
    if (isClosed) return;
    super.emit(state);
    _lastTrending = state.trending;
    final owner = historyOwner;
    if (showHistory && owner != null) _lastHistory[owner] = state.history;
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }

  /// Mở trang: tải gợi ý tìm nhanh và lịch sử. Lỗi thì giữ phần đó như cũ
  /// (trống nếu chưa từng tải), ô tìm kiếm vẫn dùng được.
  Future<void> start() async {
    if (state.isTyping) _loadAll(state.query);
    // Đợi cả hai rồi cập nhật một lần: lịch sử về trước rồi gợi ý tìm nhanh
    // chen lên trên làm danh sách nhảy hai lần ngay lúc mở trang
    final (trending, history) = await (_fetchTrending(), _fetchHistory()).wait;
    emit(state.copyWith(trending: trending, history: history));
  }

  Future<void> loadHistory() async {
    final history = await _fetchHistory();
    if (history != null) emit(state.copyWith(history: history));
  }

  /// null khi khách hoặc lỗi (giữ lịch sử đang hiện)
  Future<List<SearchHistoryEntry>?> _fetchHistory() async {
    if (!showHistory) return null;
    try {
      return await _repository.getHistory();
    } catch (_) {
      return null;
    }
  }

  /// null khi lỗi (giữ gợi ý đang hiện)
  Future<List<String>?> _fetchTrending() async {
    try {
      return await _repository.getTrending();
    } catch (_) {
      return null;
    }
  }

  void queryChanged(String text) {
    final query = text.trim();
    if (query == state.query) return;
    emit(state.copyWith(query: query));
    _debounceTimer?.cancel();
    if (query.isEmpty) {
      emit(
        state.copyWith(
          suggestions: const [],
          suggestionsQuery: '',
          shops: const [],
          users: const [],
          accountsQuery: '',
        ),
      );
      return;
    }
    _debounceTimer = Timer(_debounce, () => _loadAll(query));
  }

  /// Xoá ngay trên UI, lỗi API thì trả lại như cũ
  Future<void> removeHistory(SearchHistoryEntry entry) async {
    final before = state.history;
    emit(state.copyWith(history: [...before]..remove(entry)));
    try {
      await _repository.deleteHistory(entry.id);
    } catch (_) {
      emit(state.copyWith(history: before));
    }
  }

  Future<void> clearHistory() async {
    final before = state.history;
    emit(state.copyWith(history: const []));
    try {
      await _repository.clearHistory();
    } catch (_) {
      emit(state.copyWith(history: before));
    }
  }

  void _loadAll(String query) {
    _loadSuggestions(query);
    _loadAccounts(query);
  }

  /// Vài cửa hàng và người dùng khớp nội dung đang gõ. Lỗi thì ẩn phần này
  Future<void> _loadAccounts(String query) async {
    const limit = SearchRepository.accountSuggestionLimit;
    try {
      final (shops, users) = await (
        _repository.searchShops(query, limit: limit),
        _repository.searchUsers(query, limit: limit),
      ).wait;
      if (query != state.query) return;
      emit(
        state.copyWith(
          shops: shops.items,
          users: users.items,
          accountsQuery: query,
        ),
      );
    } catch (_) {
      if (query != state.query) return;
      emit(
        state.copyWith(shops: const [], users: const [], accountsQuery: query),
      );
    }
  }

  Future<void> _loadSuggestions(String query) async {
    try {
      final suggestions = await _repository.getSuggestions(query);
      // Người dùng đã gõ tiếp thì bỏ kết quả cũ
      if (query != state.query) return;
      emit(state.copyWith(suggestions: suggestions, suggestionsQuery: query));
    } catch (_) {
      // Không có gợi ý vẫn tìm được bằng nút "Tìm ..."
    }
  }
}
