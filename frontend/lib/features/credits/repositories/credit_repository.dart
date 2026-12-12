import 'package:dio/dio.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/data/models/credit_package_model.dart';
import 'package:restore/data/models/credit_topup_model.dart';
import 'package:restore/data/models/credit_transaction_model.dart';
import 'package:restore/data/models/enums/credit_enums.dart';
import 'package:restore/services/payment_return_links.dart';
import 'package:restore/shared/models/paged_result.dart';

import '../models/credit_history_filter.dart';
import '../models/credit_wallet.dart';

/// Lỗi nghiệp vụ từ API xu, [code] là mã lỗi backend
/// (VD `TOPUP_TOO_MANY_PENDING`), null khi lỗi mạng hoặc không rõ.
class CreditException implements Exception {
  final String? code;

  const CreditException([this.code]);

  @override
  String toString() => 'CreditException($code)';
}

/// Ví Xu RoundStore (tên trong code: credit). Hợp đồng API: `/credits/*`.
abstract class CreditRepository {
  static const int pageSize = 20;

  Future<CreditWallet> getWallet();

  Future<List<CreditPackageModel>> getPackages();

  /// Lịch sử xu, mới trước, [page] bắt đầu từ 1
  Future<PagedResult<CreditTransactionModel>> getTransactions({
    int page = 1,
    int limit = pageSize,
    CreditHistoryFilter filter = CreditHistoryFilter.all,
  });

  /// Tạo đơn nạp chờ trả (hết hạn sau 15 phút)
  Future<CreditTopupModel> createTopup(
    String packageId,
    CreditPayMethod method,
  );

  Future<CreditTopupModel> getTopup(String id);

  Future<void> cancelTopup(String id);

  /// Giả lập kết quả thanh toán [success] trong sandbox.
  Future<CreditTopupModel> simulate(String id, {required bool success});
}
/// Gọi API backend `/credits/*`
class ApiCreditRepository implements CreditRepository {
  ApiCreditRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Dio get _dio => _apiClient.dio;

  /// Chạy [request], đổi lỗi API thành [CreditException] kèm mã lỗi
  Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (error) {
      final body = error.response?.data;
      throw CreditException(body is Map ? body['code'] as String? : null);
    }
  }

  Map<String, dynamic> _data(Response<Map<String, dynamic>> response) {
    final data = response.data?['data'];
    if (data is! Map) throw const FormatException('Missing response data');
    return Map<String, dynamic>.from(data);
  }

  @override
  Future<CreditWallet> getWallet() => _call(() async {
    final response = await _dio.get<Map<String, dynamic>>('/credits/wallet');
    return CreditWallet.fromJson(_data(response));
  });

  @override
  Future<List<CreditPackageModel>> getPackages() => _call(() async {
    final response = await _dio.get<Map<String, dynamic>>('/credits/packages');
    final data = response.data?['data'];
    if (data is! List) throw const FormatException('Missing response data');
    return [
      for (final item in data)
        CreditPackageModel.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  });

  @override
  Future<PagedResult<CreditTransactionModel>> getTransactions({
    int page = 1,
    int limit = CreditRepository.pageSize,
    CreditHistoryFilter filter = CreditHistoryFilter.all,
  }) => _call(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/credits/transactions',
      queryParameters: {
        'page': page,
        'limit': limit,
        if (filter.apiValue != null) 'type': filter.apiValue,
      },
    );
    return PagedResult.fromJson(
      response.data ?? const {},
      CreditTransactionModel.fromJson,
      page: page,
      pageSize: limit,
    );
  });

  @override
  Future<CreditTopupModel> createTopup(
    String packageId,
    CreditPayMethod method,
  ) => _call(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/credits/topups',
      data: {
        'packageId': packageId,
        'method': method.apiValue,
        'client': PaymentReturnLinks.client,
      },
    );
    return CreditTopupModel.fromJson(_data(response));
  });

  @override
  Future<CreditTopupModel> getTopup(String id) => _call(() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/credits/topups/$id',
    );
    return CreditTopupModel.fromJson(_data(response));
  });

  @override
  Future<void> cancelTopup(String id) => _call(() async {
    await _dio.post<Map<String, dynamic>>('/credits/topups/$id/cancel');
  });

  @override
  Future<CreditTopupModel> simulate(String id, {required bool success}) =>
      _call(() async {
        final response = await _dio.post<Map<String, dynamic>>(
          '/credits/topups/$id/sandbox',
          data: {'result': success ? 'success' : 'fail'},
        );
        // Giả lập thất bại trả { id, status }, đọc lại đơn cho đủ thông tin
        return success
            ? CreditTopupModel.fromJson(_data(response))
            : getTopup(id);
      });
}
