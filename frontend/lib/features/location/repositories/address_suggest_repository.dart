import 'package:restore/core/network/api_client.dart';

import '../models/address_suggestion.dart';

/// Gợi ý số nhà, tên đường cho ô địa chỉ
abstract class AddressSuggestRepository {
  /// Gõ ít hơn số ký tự này thì chưa gợi ý
  static const int minQueryLength = 2;
  static const int limit = 6;

  /// Gợi ý cho [query], ưu tiên quanh phường/tỉnh đang chọn
  Future<List<AddressSuggestion>> suggest(
    String query, {
    String? provinceCode,
    String? wardCode,
  });
}
/// `GET /catalog/locations/address-suggest?q=&provinceCode=&wardCode=&limit=`
/// → `{ data: [{ label, description, provinceCode?, wardCode?, latitude?, longitude? }] }`.
/// Backend lấy gợi ý từ Photon (OpenStreetMap, miễn phí, không cần key).
class ApiAddressSuggestRepository implements AddressSuggestRepository {
  ApiAddressSuggestRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  @override
  Future<List<AddressSuggestion>> suggest(
    String query, {
    String? provinceCode,
    String? wardCode,
  }) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '/catalog/locations/address-suggest',
      queryParameters: {
        'q': query,
        if (provinceCode != null) 'provinceCode': provinceCode,
        if (wardCode != null) 'wardCode': wardCode,
        'limit': AddressSuggestRepository.limit,
      },
    );
    final data = response.data?['data'];
    if (data is! List) throw const FormatException('Missing response data');
    return [
      for (final item in data)
        AddressSuggestion.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }
}
