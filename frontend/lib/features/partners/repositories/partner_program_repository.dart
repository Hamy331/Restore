import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:restore/core/config/app_environment.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/data/models/partner_policy.dart';
import 'package:restore/features/professional/models/professional.dart';
import 'package:restore/services/image_upload_service.dart';

import '../models/my_partner.dart';

/// Cam kết Đối tác hiện hành khi dùng dữ liệu mẫu (khớp PARTNER_TERMS_VERSION ở backend)
const partnerTermsVersion = '2026-12-partner';

/// Hồ sơ Đối tác RoundStore của tôi: xem trạng thái, gửi hồ sơ, sửa chính sách
abstract class PartnerProgramRepository {
  factory PartnerProgramRepository() => AppEnvironment.useMockData
      ? MockPartnerProgramRepository()
      : ApiPartnerProgramRepository();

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

/// Dữ liệu mẫu trong bộ nhớ: người bán Professional chưa gửi hồ sơ
class MockPartnerProgramRepository implements PartnerProgramRepository {
  MockPartnerProgramRepository({MyPartner? initial, this.autoApprove = false})
    : _current =
          initial ??
          MyPartner(
            professional: ProfessionalAccess(
              status: ProfessionalStatus.active,
              active: true,
              endsAt: DateTime.now().add(const Duration(days: 60)),
            ),
            businessActive: true,
            businessEndsAt: DateTime.now().add(const Duration(days: 30)),
            termsVersion: partnerTermsVersion,
            canApply: true,
          );

  /// Gửi xong là duyệt luôn (xem giao diện Đối tác)
  final bool autoApprove;
  MyPartner _current;
  var _uploads = 0;

  @override
  Future<MyPartner> load() async => _current;

  @override
  Future<String> uploadDocument(Uint8List bytes) async =>
      '/api/v1/media/verifications/mock_${_uploads++}.jpg';

  MyPartner _with(PartnerState state, PartnerApplication application) =>
      MyPartner(
        state: state,
        professional: _current.professional,
        businessActive: _current.businessActive,
        businessEndsAt: _current.businessEndsAt,
        termsVersion: _current.termsVersion,
        application: application,
        canApply: false,
      );

  @override
  Future<MyPartner> apply(PartnerApplicationDraft draft) async {
    if (!_current.professional.active) {
      throw const PartnerActionException('PROFESSIONAL_REQUIRED');
    }
    if (_current.state == PartnerState.pending) {
      throw const PartnerActionException('PARTNER_PENDING');
    }
    if (draft.termsVersion != _current.termsVersion) {
      throw const PartnerActionException('TERMS_NOT_ACCEPTED');
    }
    final now = DateTime.now();
    return _current = _with(
      autoApprove ? PartnerState.approved : PartnerState.pending,
      PartnerApplication(
        businessName: draft.businessName,
        taxCode: draft.taxCode,
        documentUrls: draft.documentUrls,
        policy: draft.policy,
        submittedAt: now,
        approvedAt: autoApprove ? now : null,
      ),
    );
  }

  @override
  Future<MyPartner> updatePolicy(PartnerPolicy policy) async {
    final application = _current.application;
    if (application == null || !_current.canEditPolicy) {
      throw const PartnerActionException('PARTNER_REQUIRED');
    }
    return _current = _with(
      _current.state,
      PartnerApplication(
        businessName: application.businessName,
        taxCode: application.taxCode,
        documentUrls: application.documentUrls,
        policy: policy,
        submittedAt: application.submittedAt,
        approvedAt: application.approvedAt,
      ),
    );
  }
}
