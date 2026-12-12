// Dữ liệu giả cho test: tách từ lib/features/partners/repositories/partner_program_repository.dart
import 'dart:typed_data';
import 'package:restore/data/models/partner_policy.dart';
import 'package:restore/features/partners/models/my_partner.dart';
import 'package:restore/features/partners/repositories/partner_program_repository.dart';
import 'package:restore/features/professional/models/professional.dart';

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
