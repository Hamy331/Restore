import 'package:dio/dio.dart';
import 'package:restore/core/network/api_client.dart';
import '../models/address_info.dart';
import 'package:restore/data/models/administrative_unit_model.dart';
import 'package:restore/shared/models/geo_point.dart';

/// Nguồn dữ liệu địa chỉ hành chính Việt Nam (2 cấp: tỉnh/thành - phường/xã)
abstract class LocationRepository {
  Future<List<AdministrativeUnitModel>> getProvinces();
  Future<List<AdministrativeUnitModel>> getWards(String provinceCode);

  /// Đổi toạ độ GPS thành tỉnh/thành + phường/xã gần nhất
  Future<AddressInfo?> reverseGeocode(GeoPoint point);
}
/// Gọi backend. Hợp đồng API xem tài liệu listing-api-contract.md.
class ApiLocationRepository implements LocationRepository {
  ApiLocationRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  @override
  Future<List<AdministrativeUnitModel>> getProvinces() =>
      _getUnits('/catalog/locations/provinces');

  @override
  Future<List<AdministrativeUnitModel>> getWards(String provinceCode) =>
      _getUnits('/catalog/locations/provinces/$provinceCode/wards');

  @override
  Future<AddressInfo?> reverseGeocode(GeoPoint point) async {
    try {
      final response = await _apiClient.dio.get<Map<String, dynamic>>(
        '/catalog/locations/reverse-geocode',
        queryParameters: point.toJson(),
      );
      final data = response.data?['data'];
      if (data is! Map) return null;
      return AddressInfo.fromJson({
        ...Map<String, dynamic>.from(data),
        'geoPoint': point.toJson(),
        'isGeoPointFromDevice': true,
      });
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<List<AdministrativeUnitModel>> _getUnits(String path) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(path);
    final data = response.data?['data'];
    if (data is! List) throw const FormatException('Missing response data');
    return [
      for (final item in data)
        AdministrativeUnitModel.fromJson(
          Map<String, dynamic>.from(item as Map),
        ),
    ];
  }
}
