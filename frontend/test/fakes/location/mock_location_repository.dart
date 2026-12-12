// Dữ liệu giả cho test: tách từ lib/features/location/repositories/location_repository.dart
import 'package:restore/data/models/administrative_unit_model.dart';
import 'location_mock_data.dart';
import 'package:restore/features/location/models/address_info.dart';
import 'package:restore/features/location/repositories/location_repository.dart';
import 'package:restore/shared/models/geo_point.dart';

/// Đọc bộ dữ liệu địa chỉ thật đóng gói trong app (34 tỉnh, 3.321 phường/xã),
/// có độ trễ giả lập để UI xử lý được trạng thái tải
class MockLocationRepository implements LocationRepository {
  MockLocationRepository({this.latency = const Duration(milliseconds: 300)});

  final Duration latency;

  /// GPS xa tâm phường gần nhất quá mức này thì coi như ngoài Việt Nam.
  /// Bản mock chỉ có tâm phường (không có ranh giới như backend) nên lấy phường gần nhất.
  static const double _maxReverseDistanceKm = 30;

  @override
  Future<List<AdministrativeUnitModel>> getProvinces() async {
    await Future<void>.delayed(latency);
    return (await LocationMockData.load()).provinces;
  }

  @override
  Future<List<AdministrativeUnitModel>> getWards(String provinceCode) async {
    await Future<void>.delayed(latency);
    return (await LocationMockData.load()).wardsByProvince[provinceCode] ??
        const [];
  }

  @override
  Future<AddressInfo?> reverseGeocode(GeoPoint point) async {
    await Future<void>.delayed(latency);
    final data = await LocationMockData.load();
    AdministrativeUnitModel? nearest;
    var nearestDistance = double.infinity;
    for (final ward in data.allWards) {
      final distance = ward.center?.distanceTo(point) ?? double.infinity;
      if (distance < nearestDistance) {
        nearest = ward;
        nearestDistance = distance;
      }
    }
    if (nearest == null || nearestDistance > _maxReverseDistanceKm) return null;

    final province = data.provinceOf(nearest.parentCode!);
    if (province == null) return null;
    return AddressInfo(
      province: province,
      ward: nearest,
      geoPoint: point,
      isGeoPointFromDevice: true,
    );
  }
}
