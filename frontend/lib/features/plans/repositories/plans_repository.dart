import 'package:dio/dio.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/services/payment_return_links.dart';

import '../models/plan_package.dart';

/// Gói tài khoản: xem gói, báo giá, mua / gia hạn / nâng cấp bằng xu.
/// Hợp đồng API: `/stores/packages`, `/stores/me`, `/stores/quote`,
/// `/stores/subscribe`, `/stores/me/renewal`.
abstract class PlansRepository {
  factory PlansRepository() =>
      ApiPlansRepository();

  Future<List<PlanPackage>> packages();

  Future<CurrentPlan> current();

  /// Lỗi 409 ném [PlanActionException]
  Future<PlanQuote> quote(String packageId, {int periodMonths = 1});

  /// Trả xu và kích hoạt gói ngay; [autoRenew] bật thì hết hạn tự trừ xu
  /// gia hạn. Lỗi 409 / 400 ném [PlanActionException]
  Future<void> subscribe(
    String packageId, {
    int periodMonths = 1,
    bool autoRenew = true,
  });

  /// Trả gói qua VNPAY: tạo đơn đúng số tiền cần trả, trả về mã đơn để mở màn
  /// thanh toán (`/credits/topup?order=&pay=1`). VNPAY xác nhận thì gói kích
  /// hoạt ngay. Bản mock kích hoạt luôn và trả null (không có trang để trả).
  /// Lỗi 409 / 400 ném [PlanActionException]
  Future<String?> subscribeVnpay(
    String packageId, {
    int periodMonths = 1,
    bool autoRenew = true,
  });

  /// Chọn kỳ sau của gói đang dùng: tắt tự gia hạn, hoặc hẹn hạ / đổi sang
  /// [packageId] kỳ [periodMonths] từ ngày hết hạn. Lỗi ném
  /// [PlanActionException]
  Future<PlanRenewal> setRenewal({
    required bool autoRenew,
    String? packageId,
    int? periodMonths,
  });
}

class ApiPlansRepository implements PlansRepository {
  ApiPlansRepository({ApiClient? apiClient})
    : _dio = (apiClient ?? ApiClient()).dio;

  final Dio _dio;

  Map<String, dynamic> _data(Response<Map<String, dynamic>> response) {
    final data = response.data?['data'];
    if (data is! Map) throw const FormatException('Missing response data');
    return Map<String, dynamic>.from(data);
  }

  @override
  Future<List<PlanPackage>> packages() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/stores/packages',
      queryParameters: {'includeFree': true},
    );
    final data = response.data?['data'];
    return [
      for (final item in data is List ? data : const [])
        PlanPackage.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  @override
  Future<CurrentPlan> current() async => CurrentPlan.fromJson(
    _data(await _dio.get<Map<String, dynamic>>('/stores/me')),
  );

  @override
  Future<PlanQuote> quote(String packageId, {int periodMonths = 1}) =>
      _conflicts(
        () async => PlanQuote.fromJson(
          _data(
            await _dio.get<Map<String, dynamic>>(
              '/stores/quote',
              queryParameters: {
                'packageId': packageId,
                'periodMonths': periodMonths,
              },
            ),
          ),
        ),
      );

  @override
  Future<void> subscribe(
    String packageId, {
    int periodMonths = 1,
    bool autoRenew = true,
  }) => _conflicts(
    () => _dio.post<void>(
      '/stores/subscribe',
      data: {
        'packageId': packageId,
        'periodMonths': periodMonths,
        'autoRenew': autoRenew,
      },
    ),
  );

  @override
  Future<String?> subscribeVnpay(
    String packageId, {
    int periodMonths = 1,
    bool autoRenew = true,
  }) => _conflicts(
    () async =>
        '${_data(await _dio.post<Map<String, dynamic>>('/stores/subscribe/vnpay', data: {'packageId': packageId, 'periodMonths': periodMonths, 'autoRenew': autoRenew, 'client': PaymentReturnLinks.client}))['id']}',
  );

  @override
  Future<PlanRenewal> setRenewal({
    required bool autoRenew,
    String? packageId,
    int? periodMonths,
  }) => _conflicts(
    () async => PlanRenewal.fromJson(
      _data(
        await _dio.put<Map<String, dynamic>>(
          '/stores/me/renewal',
          data: {
            'autoRenew': autoRenew,
            'packageId': ?packageId,
            'periodMonths': ?periodMonths,
          },
        ),
      ),
    ),
  );

  /// Đổi lỗi nghiệp vụ (400 / 409 có mã) thành [PlanActionException]
  Future<T> _conflicts<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      final data = error.response?.data;
      if ((status != 409 && status != 400) || data is! Map) rethrow;
      final details = data['details'];
      throw PlanActionException(
        '${data['code']}',
        message: data['error'] as String?,
        details: details is Map ? Map<String, dynamic>.from(details) : const {},
      );
    }
  }
}
