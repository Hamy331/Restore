import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/data/models/partner_policy.dart';
import 'package:restore/services/image_upload_service.dart';

import '../models/my_partner.dart';

/// Cam kết Đối tác hiện hành khi dùng dữ liệu mẫu (khớp PARTNER_TERMS_VERSION ở backend)
const partnerTermsVersion = '2026-12-partner';

/// Hồ sơ Đối tác RoundStore của tôi: xem trạng thái, gửi hồ sơ, sửa chính sách
abstract class PartnerProgramRepository {
  factory PartnerProgramRepository() => ApiPartnerProgramRepository();

  Future<MyPartner> load();

  /// Tải ảnh giấy phép kinh doanh (khu riêng, chỉ admin xem)
  Future<String> uploadDocument(Uint8List bytes);

  Future<MyPartner> apply(PartnerApplicationDraft draft);

  Future<MyPartner> updatePolicy(PartnerPolicy policy);
}

class ApiPartnerProgramRepository implements PartnerProgramRepository {
  ApiPartnerProgramRepository({
    ApiClient? apiClient,
    ImageUploadService? uploader,
  }) : _dio = (apiClient ?? ApiClient()).dio,
       _uploader = uploader;

  final Dio _dio;
  final ImageUploadService? _uploader;

  Future<MyPartner> _guard(
    Future<Response<Map<String, dynamic>>> Function() work,
  ) async {
    try {
      final data = (await work()).data?['data'];
      if (data is! Map) throw const FormatException('Missing partner data');
      return MyPartner.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (error) {
      final body = error.response?.data;
      if (body is Map && body['code'] is String) {
        throw PartnerActionException(
          body['code'] as String,
          field: body['field'] as String?,
        );
      }
      rethrow;
    }
  }

  @override
  Future<MyPartner> load() =>
      _guard(() => _dio.get<Map<String, dynamic>>('/partners/me'));

  @override
  Future<String> uploadDocument(Uint8List bytes) =>
      (_uploader ?? ImageUploadService(dio: _dio)).uploadBytes(
        bytes,
        purpose: ImagePurpose.verification,
      );

  @override
  Future<MyPartner> apply(PartnerApplicationDraft draft) => _guard(
    () => _dio.post<Map<String, dynamic>>(
      '/partners/me/application',
      data: draft.toJson(),
    ),
  );

  @override
  Future<MyPartner> updatePolicy(PartnerPolicy policy) => _guard(
    () => _dio.patch<Map<String, dynamic>>(
      '/partners/me/policy',
      data: policy.toJson(),
    ),
  );
}
