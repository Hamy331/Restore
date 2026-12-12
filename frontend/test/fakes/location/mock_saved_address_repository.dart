// Dữ liệu giả cho test: tách từ lib/features/location/repositories/saved_address_repository.dart
import 'package:restore/data/models/saved_address_model.dart';
import 'location_mock_data.dart';
import 'package:restore/features/location/repositories/saved_address_repository.dart';

/// Dữ liệu mẫu: hai địa chỉ ở TP. Hồ Chí Minh, giữ trong bộ nhớ
class MockSavedAddressRepository implements SavedAddressRepository {
  MockSavedAddressRepository({
    this.latency = const Duration(milliseconds: 250),
    List<SavedAddressModel>? initial,
  }) : _items = initial;

  final Duration latency;
  List<SavedAddressModel>? _items;

  Future<List<SavedAddressModel>> _load() async {
    final items = _items;
    if (items != null) return items;
    final data = await LocationMockData.load();
    final province = data.provinces.firstWhere((unit) => unit.code == '79');
    final wards = data.wardsByProvince['79'] ?? const [];
    SavedAddressModel sample(
      String id,
      String wardCode,
      String street,
      String? label,
      int daysAgo,
    ) {
      final ward = wards.firstWhere((unit) => unit.code == wardCode);
      return SavedAddressModel(
        id: id,
        label: label,
        province: province,
        ward: ward,
        streetAddress: street,
        geoPoint: ward.center!,
        lastUsedAt: DateTime.now().subtract(Duration(days: daysAgo)),
      );
    }

    return _items = [
      sample('mock-address-1', '26740', '12 Nguyễn Huệ', 'Nhà', 1),
      sample('mock-address-2', '25747', '45 Yersin', null, 9),
    ];
  }

  @override
  Future<List<SavedAddressModel>> getAll() async {
    await Future<void>.delayed(latency);
    return List.unmodifiable(await _load());
  }

  @override
  Future<SavedAddressModel> rename(String id, String? label) async {
    await Future<void>.delayed(latency);
    final items = await _load();
    final index = items.indexWhere((item) => item.id == id);
    if (index < 0) throw StateError('Address not found');
    final value = label?.trim();
    final updated = items[index].copyWith(
      label: () => value == null || value.isEmpty ? null : value,
    );
    _items = [...items]..[index] = updated;
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    await Future<void>.delayed(latency);
    final items = await _load();
    _items = items.where((item) => item.id != id).toList();
  }
}
