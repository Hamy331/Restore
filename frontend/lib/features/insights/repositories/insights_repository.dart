import 'package:restore/core/network/api_client.dart';

import '../models/seller_insights.dart';

/// Nguồn dữ liệu trang Thống kê
abstract class InsightsRepository {
  factory InsightsRepository() => ApiInsightsRepository();

  Future<SellerInsights> load(int days);
}

/// `GET /listings/insights?days=7|30`
class ApiInsightsRepository implements InsightsRepository {
  ApiInsightsRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  @override
  Future<SellerInsights> load(int days) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '/listings/insights',
      queryParameters: {'days': 7},
    );
    final data = response.data?['data'];
    if (data is! Map) throw const FormatException('Missing insights data');
    return SellerInsights.fromJson(Map<String, dynamic>.from(data));
  }
}
