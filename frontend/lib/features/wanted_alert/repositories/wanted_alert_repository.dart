import 'package:restore/core/network/api_client.dart';
import 'package:restore/shared/models/paged_result.dart';

import '../models/wanted_alert_draft.dart';
import '../models/wanted_alert_item.dart';
import '../models/wanted_alert_match.dart';

/// Nguồn dữ liệu tính năng "Báo khi có hàng" (wanted alert).
/// Hợp đồng API và cách backend so khớp: `backend/docs/wanted-alerts.md`.
abstract class WantedAlertRepository {
  /// Số tin khớp mỗi lượt tải ở trang chi tiết
  static const int pageSize = 10;

  /// Số tin gợi ý tối đa khi soạn thông báo
  static const int previewLimit = 20;

  /// Thông báo của người dùng, mới tạo trước
  Future<List<WantedAlertItem>> getAlerts();

  Future<WantedAlertItem> getAlert(String id);

  /// Tin đang có gần giống [draft] (cùng cách chấm điểm với lúc báo tin
  /// mới), điểm cao trước
  Future<List<WantedAlertMatch>> preview(WantedAlertDraft draft);

  Future<WantedAlertItem> create(WantedAlertDraft draft);

  /// Xoá là dừng hẳn, backend không gửi thêm thông báo nào cho [id]
  Future<void> delete(String id);

  /// Tin đã khớp [alertId], khớp gần nhất trước, [page] bắt đầu từ 1
  Future<PagedResult<WantedAlertMatch>> getMatches(
    String alertId, {
    int page = 1,
  });

  /// Đánh dấu đã xem mọi tin khớp (xoá nhãn "Mới" và số đếm)
  Future<void> markSeen(String alertId);

  Future<void> setFavorite(String listingId, bool favorite);
}
/// Gọi backend (cần đăng nhập):
/// - `GET /wanted-alerts` → `{ data: [WantedAlert + category, matchCount,
///   newMatchCount, previewImages] }`
/// - `GET /wanted-alerts/:id` → `{ data: WantedAlert + ... }`
/// - `POST /wanted-alerts/preview` body [WantedAlertDraft.toJson]
///   → `{ data: [Listing + areaLabel, isFavorite, score] }`
/// - `POST /wanted-alerts` body [WantedAlertDraft.toJson] → `{ data: ... }`
/// - `DELETE /wanted-alerts/:id`
/// - `GET /wanted-alerts/:id/matches?page=&limit=`
///   → `{ data: [Listing + ..., score, matchedAt, isNew], meta: { hasMore } }`
/// - `POST /wanted-alerts/:id/seen`
class ApiWantedAlertRepository implements WantedAlertRepository {
  ApiWantedAlertRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  static const String _path = '/wanted-alerts';

  @override
  Future<List<WantedAlertItem>> getAlerts() async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(_path);
    return [
      for (final json in _list(response.data)) WantedAlertItem.fromJson(json),
    ];
  }

  @override
  Future<WantedAlertItem> getAlert(String id) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '$_path/$id',
    );
    return WantedAlertItem.fromJson(_object(response.data));
  }

  @override
  Future<List<WantedAlertMatch>> preview(WantedAlertDraft draft) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      '$_path/preview',
      data: draft.toJson(),
      queryParameters: {'limit': WantedAlertRepository.previewLimit},
    );
    return [
      for (final json in _list(response.data)) WantedAlertMatch.fromJson(json),
    ];
  }

  @override
  Future<WantedAlertItem> create(WantedAlertDraft draft) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      _path,
      data: draft.toJson(),
    );
    return WantedAlertItem.fromJson(_object(response.data));
  }

  @override
  Future<void> delete(String id) => _apiClient.dio.delete<void>('$_path/$id');

  @override
  Future<PagedResult<WantedAlertMatch>> getMatches(
    String alertId, {
    int page = 1,
  }) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '$_path/$alertId/matches',
      queryParameters: {'page': page, 'limit': WantedAlertRepository.pageSize},
    );
    return PagedResult.fromJson(
      response.data ?? const {},
      WantedAlertMatch.fromJson,
      page: page,
      pageSize: WantedAlertRepository.pageSize,
    );
  }

  @override
  Future<void> markSeen(String alertId) =>
      _apiClient.dio.post<void>('$_path/$alertId/seen');

  @override
  Future<void> setFavorite(String listingId, bool favorite) async {
    final path = '/listings/$listingId/favorite';
    favorite
        ? await _apiClient.dio.post<void>(path)
        : await _apiClient.dio.delete<void>(path);
  }

  List<Map<String, dynamic>> _list(Map<String, dynamic>? json) {
    final data = json?['data'];
    if (data is! List) throw const FormatException('Missing response data');
    return [for (final item in data) Map<String, dynamic>.from(item as Map)];
  }

  Map<String, dynamic> _object(Map<String, dynamic>? json) {
    final data = json?['data'];
    if (data is! Map) throw const FormatException('Missing response data');
    return Map<String, dynamic>.from(data);
  }
}
