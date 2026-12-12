// Dữ liệu giả cho test: tách từ lib/features/notifications/repositories/notification_repository.dart
import 'package:restore/data/models/notification_model.dart';
import 'notification_mock_data.dart';
import 'package:restore/features/notifications/models/notification_filter.dart';
import 'package:restore/features/notifications/models/notification_settings.dart';
import 'package:restore/features/notifications/repositories/notification_repository.dart';
import 'package:restore/shared/models/paged_result.dart';

/// Dữ liệu mẫu giữ trong bộ nhớ (đọc / xoá còn nguyên khi mở lại trang)
class MockNotificationRepository implements NotificationRepository {
  MockNotificationRepository({
    this.latency = const Duration(milliseconds: 300),
  });

  final Duration latency;

  static List<Map<String, dynamic>>? _rows;

  /// Xoá dữ liệu đã đổi (dùng trong test)
  static void reset() => _rows = null;

  List<Map<String, dynamic>> get _all =>
      _rows ??= NotificationMockData.notifications(DateTime.now());

  Future<void> _wait() => Future<void>.delayed(latency);

  bool _matches(Map<String, dynamic> row, NotificationFilter filter) {
    if (filter.unreadOnly) return row['readAt'] == null;
    final group = filter.group;
    return group == null || row['group'] == group.apiValue;
  }

  @override
  Future<PagedResult<NotificationModel>> getNotifications({
    int page = 1,
    int limit = NotificationRepository.pageSize,
    NotificationFilter filter = NotificationFilter.all,
  }) async {
    await _wait();
    final rows = [
      for (final row in _all)
        if (_matches(row, filter)) row,
    ];
    final start = (page - 1) * limit;
    return PagedResult(
      items: [
        for (final row in rows.skip(start).take(limit))
          NotificationModel.fromJson(row),
      ],
      page: page,
      hasMore: start + limit < rows.length,
      totalItems: rows.length,
    );
  }

  @override
  Future<int> getUnreadCount() async {
    await _wait();
    return _all.where((row) => row['readAt'] == null).length;
  }

  @override
  Future<void> markRead(String id) async {
    await _wait();
    for (final row in _all) {
      if (row['id'] == id) row['readAt'] ??= DateTime.now().toIso8601String();
    }
  }

  @override
  Future<void> markAllRead() async {
    await _wait();
    final now = DateTime.now().toIso8601String();
    for (final row in _all) {
      row['readAt'] ??= now;
    }
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    _all.removeWhere((row) => row['id'] == id);
  }

  /// Dữ liệu mẫu không có push
  @override
  Future<void> registerPushDevice(String token, String platform) async {}

  @override
  Future<void> unregisterPushDevice(String token) async {}

  static NotificationSettings _settings = NotificationSettings.allOn;

  @override
  Future<NotificationSettings> getSettings() async {
    await _wait();
    return _settings;
  }

  @override
  Future<NotificationSettings> updateSetting(
    PushCategory category,
    bool on,
  ) async {
    await _wait();
    return _settings = _settings.copyWith(category, on);
  }
}
