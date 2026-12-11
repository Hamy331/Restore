import 'package:equatable/equatable.dart';
import 'package:restore/data/models/partner_policy.dart';
import 'package:restore/features/professional/models/professional.dart';

/// Trạng thái Đối tác của chính mình
enum PartnerState {
  /// Chưa gửi hồ sơ
  none,
  pending,
  approved,

  /// Đã duyệt nhưng Professional hoặc gói Business hết hạn: nhãn tạm ẩn, gia hạn trước [MyPartner.graceEndsAt] thì hiện lại
  suspended,
  rejected,

  /// Professional hoặc gói Business hết hạn quá 14 ngày: phải gửi lại hồ sơ
  expired;

  static PartnerState fromApi(Object? value) => switch (value) {
    'PENDING' => pending,
    'APPROVED' => approved,
    'SUSPENDED' => suspended,
    'REJECTED' => rejected,
    'EXPIRED' => expired,
    _ => none,
  };
}

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

/// Hồ sơ Đối tác đã gửi
class PartnerApplication extends Equatable {
  const PartnerApplication({
    required this.businessName,
    required this.taxCode,
    required this.policy,
    this.documentUrls = const [],
    this.submittedAt,
    this.reviewedAt,
    this.approvedAt,
    this.rejectNote,
  });

  final String businessName;
  final String taxCode;
  final List<String> documentUrls;
  final PartnerPolicy policy;
  final DateTime? submittedAt, reviewedAt, approvedAt;
  final String? rejectNote;

  factory PartnerApplication.fromJson(Map<String, dynamic> json) =>
      PartnerApplication(
        businessName: json['businessName'] as String? ?? '',
        taxCode: json['taxCode'] as String? ?? '',
        documentUrls: [
          for (final url in json['documentUrls'] as List? ?? const []) '$url',
        ],
        policy:
            PartnerPolicy.fromJson(json) ??
            const PartnerPolicy(
              warrantyMonths: PartnerPolicy.warrantyMinMonths,
              returnDays: 7,
            ),
        submittedAt: _date(json['submittedAt']),
        reviewedAt: _date(json['reviewedAt']),
        approvedAt: _date(json['approvedAt']),
        rejectNote: json['rejectNote'] as String?,
      );

  @override
  List<Object?> get props => [
    businessName,
    taxCode,
    documentUrls,
    policy,
    submittedAt,
    reviewedAt,
    approvedAt,
    rejectNote,
  ];
}

/// Trang Đối tác RoundStore của tôi (`GET /partners/me`)
class MyPartner extends Equatable {
  const MyPartner({
    this.state = PartnerState.none,
    this.graceEndsAt,
    this.professional = const ProfessionalAccess(),
    this.businessActive = false,
    this.businessEndsAt,
    this.termsVersion = '',
    this.application,
    this.canApply = false,
    this.warrantyMinMonths = PartnerPolicy.warrantyMinMonths,
    this.warrantyMaxMonths = PartnerPolicy.warrantyMaxMonths,
    this.returnDayOptions = PartnerPolicy.returnDayOptions,
  });

  final PartnerState state;
  final DateTime? graceEndsAt;
  final ProfessionalAccess professional;

  /// Gói Business trả phí (Basic trở lên) còn hạn: Đối tác bắt buộc có
  final bool businessActive;
  final DateTime? businessEndsAt;

  /// Cam kết Đối tác hiện hành, gửi kèm hồ sơ
  final String termsVersion;
  final PartnerApplication? application;

  /// Professional còn hạn và không có hồ sơ chờ duyệt / đang hiệu lực
  final bool canApply;
  final int warrantyMinMonths, warrantyMaxMonths;
  final List<int> returnDayOptions;

  bool get canEditPolicy =>
      state == PartnerState.approved &&
      professional.activeAt(DateTime.now()) &&
      businessActive;

  factory MyPartner.fromJson(Map<String, dynamic> json) {
    final business = json['business'] is Map
        ? Map<String, dynamic>.from(json['business'] as Map)
        : const <String, dynamic>{};
    final options = json['policyOptions'] is Map
        ? Map<String, dynamic>.from(json['policyOptions'] as Map)
        : const <String, dynamic>{};
    return MyPartner(
      state: PartnerState.fromApi(json['state']),
      graceEndsAt: _date(json['graceEndsAt']),
      professional: json['professional'] is Map
          ? ProfessionalAccess.fromJson(
              Map<String, dynamic>.from(json['professional'] as Map),
            )
          : const ProfessionalAccess(),
      businessActive: business['active'] == true,
      businessEndsAt: _date(business['endsAt']),
      termsVersion: json['termsVersion'] as String? ?? '',
      application: json['application'] is Map
          ? PartnerApplication.fromJson(
              Map<String, dynamic>.from(json['application'] as Map),
            )
          : null,
      canApply: json['canApply'] == true,
      warrantyMinMonths:
          (options['warrantyMinMonths'] as num?)?.toInt() ??
          PartnerPolicy.warrantyMinMonths,
      warrantyMaxMonths:
          (options['warrantyMaxMonths'] as num?)?.toInt() ??
          PartnerPolicy.warrantyMaxMonths,
      returnDayOptions: options['returnDays'] is List
          ? [
              for (final day in options['returnDays'] as List)
                (day as num).toInt(),
            ]
          : PartnerPolicy.returnDayOptions,
    );
  }

  @override
  List<Object?> get props => [
    state,
    graceEndsAt,
    professional,
    businessActive,
    businessEndsAt,
    termsVersion,
    application,
    canApply,
    warrantyMinMonths,
    warrantyMaxMonths,
    returnDayOptions,
  ];
}

/// Nội dung hồ sơ gửi lên `POST /partners/me/application`
class PartnerApplicationDraft extends Equatable {
  const PartnerApplicationDraft({
    required this.businessName,
    required this.taxCode,
    required this.documentUrls,
    required this.policy,
    required this.termsVersion,
  });

  final String businessName;
  final String taxCode;
  final List<String> documentUrls;
  final PartnerPolicy policy;
  final String termsVersion;

  Map<String, dynamic> toJson() => {
    'businessName': businessName,
    'taxCode': taxCode,
    'documentUrls': documentUrls,
    ...policy.toJson(),
    'termsVersion': termsVersion,
  };

  @override
  List<Object?> get props => [
    businessName,
    taxCode,
    documentUrls,
    policy,
    termsVersion,
  ];
}

class PartnerActionException implements Exception {
  const PartnerActionException(this.code, {this.field});

  final String code;
  final String? field;

  @override
  String toString() => 'PartnerActionException($code)';
}
