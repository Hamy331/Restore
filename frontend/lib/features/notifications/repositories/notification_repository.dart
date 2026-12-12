import 'package:dio/dio.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/data/models/notification_model.dart';
import 'package:restore/shared/models/paged_result.dart';

import '../models/notification_filter.dart';
import '../models/notification_settings.dart';

/// Thông báo trong app. Hợp đồng API: `/notifications`.
abstract class NotificationRepository {
  static const int pageSize = 20;

  /// Thông báo của tôi, mới trước, [page] bắt đầu từ 1
  Future<PagedResult<NotificationModel>> getNotifications({
    int page = 1,
    int limit = pageSize,
    NotificationFilter filter = NotificationFilter.all,
  });

  /// Số chưa đọc (chấm đỏ trên chuông)
  Future<int> getUnreadCount();

  Future<void> markRead(String id);

  Future<void> markAllRead();

  Future<void> delete(String id);

  /// Lưu token push (FCM) của thiết bị này cho người đang đăng nhập.
  /// [platform]: android | ios | web
  Future<void> registerPushDevice(String token, String platform);

  /// Gỡ token push của thiết bị này
  Future<void> unregisterPushDevice(String token);

  /// Nhóm thông báo đẩy đang bật / tắt (Cài đặt > Thông báo)
  Future<NotificationSettings> getSettings();

  /// Bật / tắt push một nhóm; trả về tùy chọn sau khi lưu
  Future<NotificationSettings> updateSetting(PushCategory category, bool on);
}
/// Gọi API backend `/notifications`
class ApiNotificationRepository implements NotificationRepository {
  ApiNotificationRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Dio get _dio => _apiClient.dio;

  @override
  Future<PagedResult<NotificationModel>> getNotifications({
    int page = 1,
    int limit = NotificationRepository.pageSize,
    NotificationFilter filter = NotificationFilter.all,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/notifications',
      queryParameters: {
        'page': page,
        'limit': limit,
        if (filter.group != null) 'group': filter.group!.apiValue,
        if (filter.unreadOnly) 'unread': true,
      },
    );
    return PagedResult.fromJson(
      response.data ?? const {},
      NotificationModel.fromJson,
      page: page,
      pageSize: limit,
    );
  }

  @override
  Future<int> getUnreadCount() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/notifications/unread-count',
    );
    final data = response.data?['data'];
    return data is Map && data['count'] is num
        ? (data['count'] as num).toInt()
        : 0;
  }

  @override
  Future<void> markRead(String id) =>
      _dio.post<void>('/notifications/$id/read');

  @override
  Future<void> markAllRead() => _dio.post<void>('/notifications/read-all');

  @override
  Future<void> delete(String id) => _dio.delete<void>('/notifications/$id');

  @override
  Future<void> registerPushDevice(String token, String platform) =>
      _dio.post<void>(
        '/notifications/devices',
        data: {'token': token, 'platform': platform},
      );

  @override
  Future<void> unregisterPushDevice(String token) =>
      _dio.delete<void>('/notifications/devices', data: {'token': token});

  @override
  Future<NotificationSettings> getSettings() async => _settingsOf(
    await _dio.get<Map<String, dynamic>>('/notifications/settings'),
  );

  @override
  Future<NotificationSettings> updateSetting(
    PushCategory category,
    bool on,
  ) async => _settingsOf(
    await _dio.patch<Map<String, dynamic>>(
      '/notifications/settings',
      data: {category.apiValue: on},
    ),
  );

  NotificationSettings _settingsOf(Response<Map<String, dynamic>> response) {
    final data = response.data?['data'];
    return data is Map
        ? NotificationSettings.fromJson(Map<String, dynamic>.from(data))
        : NotificationSettings.allOn;
  }
}
