import 'package:restore/core/network/api_client.dart';
import 'package:restore/data/models/saved_address_model.dart';


/// Sổ địa chỉ: địa chỉ đã dùng khi đăng tin để chọn lại, tối đa 5 mỗi người.
/// Backend tự lưu khi đăng / sửa tin, app chỉ đọc, đặt tên và xoá.
abstract class SavedAddressRepository {
  /// Mới dùng gần nhất trước
  Future<List<SavedAddressModel>> getAll();

  /// Đặt tên (null hoặc rỗng = bỏ tên)
  Future<SavedAddressModel> rename(String id, String? label);

  Future<void> delete(String id);
}
/// `GET /users/me/addresses` → `{ data: [SavedAddress] }`,
/// `PATCH /users/me/addresses/:id { label }`, `DELETE /users/me/addresses/:id`
class ApiSavedAddressRepository implements SavedAddressRepository {
  ApiSavedAddressRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  @override
  Future<List<SavedAddressModel>> getAll() async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '/users/me/addresses',
    );
    final data = response.data?['data'];
    if (data is! List) throw const FormatException('Missing response data');
    return [
      for (final item in data)
        SavedAddressModel.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  @override
  Future<SavedAddressModel> rename(String id, String? label) async {
    final value = label?.trim();
    final response = await _apiClient.dio.patch<Map<String, dynamic>>(
      '/users/me/addresses/$id',
      data: {'label': value == null || value.isEmpty ? null : value},
    );
    final data = response.data?['data'];
    if (data is! Map) throw const FormatException('Missing response data');
    return SavedAddressModel.fromJson(Map<String, dynamic>.from(data));
  }

  @override
  Future<void> delete(String id) =>
      _apiClient.dio.delete<void>('/users/me/addresses/$id');
}
