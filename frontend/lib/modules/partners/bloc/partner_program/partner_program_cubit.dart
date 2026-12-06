import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/blocs/safe_emit.dart';
import 'package:restore/data/models/partner_policy.dart';

import '../../models/my_partner.dart';
import '../../repositories/partner_program_repository.dart';

enum PartnerProgramStatus { loading, ready, failure }

/// Mã số thuế 10 số, chi nhánh thêm "-001" (khớp backend)
final _taxCode = RegExp(r'^\d{10}(-\d{3})?$');

class PartnerProgramState extends Equatable {
  const PartnerProgramState({
    this.status = PartnerProgramStatus.loading,
    this.partner,
    this.businessName = '',
    this.taxCode = '',
    this.documents = const [],
    this.warrantyMonths = PartnerPolicy.warrantyMinMonths,
    this.returnDays = 7,
    this.termsAccepted = false,
    this.uploading = false,
    this.submitting = false,
    this.showErrors = false,
  });

  final PartnerProgramStatus status;
  final MyPartner? partner;
  final String businessName;
  final String taxCode;

  /// Ảnh giấy phép kinh doanh đã tải lên (1-3)
  final List<String> documents;
  final int warrantyMonths;
  final int returnDays;
  final bool termsAccepted;
  final bool uploading;
  final bool submitting;
  final bool showErrors;

  static const maxDocuments = 3;

  PartnerPolicy get policy =>
      PartnerPolicy(warrantyMonths: warrantyMonths, returnDays: returnDays);

  bool get nameValid => businessName.trim().length >= 2;
  bool get taxCodeValid => _taxCode.hasMatch(taxCode.trim());
  bool get documentsValid => documents.isNotEmpty;
  bool get valid =>
      nameValid && taxCodeValid && documentsValid && termsAccepted;

  /// Chính sách đang chọn khác chính sách đã lưu
  bool get policyChanged => partner?.application?.policy != policy;

  PartnerProgramState copyWith({
    PartnerProgramStatus? status,
    MyPartner? partner,
    String? businessName,
    String? taxCode,
    List<String>? documents,
    int? warrantyMonths,
    int? returnDays,
    bool? termsAccepted,
    bool? uploading,
    bool? submitting,
    bool? showErrors,
  }) => PartnerProgramState(
    status: status ?? this.status,
    partner: partner ?? this.partner,
    businessName: businessName ?? this.businessName,
    taxCode: taxCode ?? this.taxCode,
    documents: documents ?? this.documents,
    warrantyMonths: warrantyMonths ?? this.warrantyMonths,
    returnDays: returnDays ?? this.returnDays,
    termsAccepted: termsAccepted ?? this.termsAccepted,
    uploading: uploading ?? this.uploading,
    submitting: submitting ?? this.submitting,
    showErrors: showErrors ?? this.showErrors,
  );

  @override
  List<Object?> get props => [
    status,
    partner,
    businessName,
    taxCode,
    documents,
    warrantyMonths,
    returnDays,
    termsAccepted,
    uploading,
    submitting,
    showErrors,
  ];
}

/// Trang Đối tác RoundStore của tôi: gửi / gửi lại hồ sơ, sửa chính sách
class PartnerProgramCubit extends Cubit<PartnerProgramState>
    with SafeEmit<PartnerProgramState> {
  PartnerProgramCubit(this.repository) : super(const PartnerProgramState());

  final PartnerProgramRepository repository;

  /// Điền sẵn form từ hồ sơ cũ (gửi lại sau khi bị từ chối / hết hạn)
  PartnerProgramState _fill(PartnerProgramState base, MyPartner partner) {
    final application = partner.application;
    if (application == null) return base.copyWith(partner: partner);
    return base.copyWith(
      partner: partner,
      businessName: application.businessName,
      taxCode: application.taxCode,
      documents: application.documentUrls,
      warrantyMonths: application.policy.warrantyMonths,
      returnDays: application.policy.returnDays,
    );
  }

  Future<void> load() async {
    emit(state.copyWith(status: PartnerProgramStatus.loading));
    try {
      final partner = await repository.load();
      emit(_fill(state, partner).copyWith(status: PartnerProgramStatus.ready));
    } catch (_) {
      emit(state.copyWith(status: PartnerProgramStatus.failure));
    }
  }

  void setBusinessName(String value) =>
      emit(state.copyWith(businessName: value));
  void setTaxCode(String value) => emit(state.copyWith(taxCode: value));
  void setWarranty(int months) => emit(state.copyWith(warrantyMonths: months));
  void setReturnDays(int days) => emit(state.copyWith(returnDays: days));
  void acceptTerms(bool value) => emit(state.copyWith(termsAccepted: value));

  /// Hiện lỗi của các ô đang thiếu (bấm Tiếp tục ở bước giấy tờ khi chưa đủ)
  void showErrors() => emit(state.copyWith(showErrors: true));

  void removeDocument(String url) => emit(
    state.copyWith(
      documents: [
        for (final item in state.documents)
          if (item != url) item,
      ],
    ),
  );

  /// Tải ảnh giấy phép lên. Trả về false nếu lỗi.
  Future<bool> addDocument(Uint8List bytes) async {
    if (state.uploading ||
        state.documents.length >= PartnerProgramState.maxDocuments) {
      return false;
    }
    emit(state.copyWith(uploading: true));
    try {
      final url = await repository.uploadDocument(bytes);
      emit(state.copyWith(documents: [...state.documents, url]));
      return true;
    } catch (_) {
      return false;
    } finally {
      emit(state.copyWith(uploading: false));
    }
  }

  /// Gửi hồ sơ. Trả về mã lỗi, null nếu thành công
  Future<String?> submit() async {
    final partner = state.partner;
    if (state.submitting || partner == null) return null;
    if (!partner.professional.activeAt(DateTime.now())) {
      return 'PROFESSIONAL_REQUIRED';
    }
    if (!state.valid) {
      emit(state.copyWith(showErrors: true));
      return 'INVALID';
    }
    emit(state.copyWith(submitting: true, showErrors: true));
    try {
      final updated = await repository.apply(
        PartnerApplicationDraft(
          businessName: state.businessName.trim(),
          taxCode: state.taxCode.trim(),
          documentUrls: state.documents,
          policy: state.policy,
          termsVersion: partner.termsVersion,
        ),
      );
      emit(_fill(state, updated).copyWith(termsAccepted: false));
      return null;
    } on PartnerActionException catch (error) {
      return error.code;
    } catch (_) {
      return 'NETWORK';
    } finally {
      emit(state.copyWith(submitting: false));
    }
  }

  /// Lưu chính sách bảo hành / đổi trả. Trả về mã lỗi, null nếu thành công
  Future<String?> savePolicy() async {
    if (state.submitting) return null;
    emit(state.copyWith(submitting: true));
    try {
      emit(_fill(state, await repository.updatePolicy(state.policy)));
      return null;
    } on PartnerActionException catch (error) {
      return error.code;
    } catch (_) {
      return 'NETWORK';
    } finally {
      emit(state.copyWith(submitting: false));
    }
  }
}
