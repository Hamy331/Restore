import 'package:restore/features/account/repositories/phone_verification_repository.dart';
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../services/image_upload_service.dart';
import '../../repositories/profile_repository.dart';
import '../../models/profile_models.dart';
import 'user_profile_state.dart';

/// Hồ sơ của chính người dùng (tab Tài khoản). [initial] là thông tin của
/// người đang đăng nhập (AuthBloc) để hiện ngay trong lúc tải số liệu đầy đủ.
class UserProfileCubit extends Cubit<UserProfileState> {
  UserProfileCubit(
    this._repository, {
    PhoneVerificationRepository? phoneVerification,
    ImageUploadService? uploader,
    ProfileData? initial,
  }) : _phoneVerification = phoneVerification,
       _uploader = uploader,
       super(UserProfileState(profile: initial, loading: initial == null));
  final ProfileRepository _repository;
  final ImageUploadService? _uploader;
  final PhoneVerificationRepository? _phoneVerification;

  Future<String> verifyPhone(String token) async {
    final phone = await (_phoneVerification ?? PhoneVerificationRepository())
        .verify(token);
    markPhoneVerified(phone);
    return phone;
  }

  int _revision = 0;

  /// Giữ hồ sơ đang hiển thị khi làm mới để không nháy "Đang tải…".
  Future<void> load() async {
    if (isClosed || state.saving) return;
    final revision = ++_revision;
    if (state.profile == null) emit(const UserProfileState());
    try {
      final profile = await _repository.getMe();
      if (!isClosed && revision == _revision) {
        emit(UserProfileState(profile: profile, loading: false));
      }
    } catch (_) {
      if (!isClosed && revision == _revision) {
        emit(
          UserProfileState(
            profile: state.profile,
            loading: false,
            failed: state.profile == null,
          ),
        );
      }
    }
  }

  Future<ProfileSaveResult> update(Map<String, dynamic> changes) async {
    if (isClosed || state.saving) return ProfileSaveResult.failed;
    _revision++;
    emit(
      UserProfileState(profile: state.profile, loading: false, saving: true),
    );
    try {
      final updated = await _repository.update(changes);
      final profile = updated.copyWith(
        email: updated.email ?? state.profile?.email,
        phone: updated.phone ?? state.profile?.phone,
        clearPhone: changes.containsKey('phone') && changes['phone'] == null,
        // PATCH /users/me trả địa chỉ hiện tại; mock / bản cũ không có thì giữ
        address: updated.address ?? state.profile?.address,
        clearAddress:
            changes.containsKey('address') && changes['address'] == null,
      );
      if (!isClosed) emit(UserProfileState(profile: profile, loading: false));
      return ProfileSaveResult.saved;
    } catch (error) {
      if (!isClosed) {
        emit(UserProfileState(profile: state.profile, loading: false));
      }
      final code = error is ProfileUpdateException ? error.code : null;
      return switch (code) {
        'USERNAME_TAKEN' => ProfileSaveResult.usernameTaken,
        'INVALID_USERNAME' => ProfileSaveResult.invalidUsername,
        'USERNAME_CHANGE_TOO_SOON' => ProfileSaveResult.usernameChangeTooSoon,
        'INVALID_PHONE' => ProfileSaveResult.invalidPhone,
        _ => ProfileSaveResult.failed,
      };
    }
  }

  /// Gửi mã OTP tới [email] mới; trả số giây phải chờ trước khi gửi lại.
  /// Lỗi (sai mật khẩu, email đã có người dùng...) ném [ProfileUpdateException].
  Future<int> requestEmailChange(String email, String password) =>
      _repository.requestEmailChange(email, password);

  /// Nhập đúng [otp] thì đổi email trên hồ sơ đang hiển thị, trả email mới
  Future<String> verifyEmailChange(String otp) async {
    final email = await _repository.verifyEmailChange(otp);
    final profile = state.profile;
    if (!isClosed && profile != null) {
      emit(
        UserProfileState(
          profile: profile.copyWith(email: email),
          loading: false,
        ),
      );
    }
    return email;
  }

  /// Đã xác minh [phone] bằng OTP: cập nhật số và trạng thái trên hồ sơ đang
  /// hiển thị
  void markPhoneVerified(String phone) {
    final profile = state.profile;
    if (isClosed || profile == null) return;
    emit(
      UserProfileState(
        profile: profile.copyWith(phone: phone, phoneVerified: true),
        loading: false,
      ),
    );
  }

  /// Đã đặt / đổi mật khẩu: tài khoản Google vừa đặt mật khẩu đầu tiên thì
  /// dòng Mật khẩu chuyển sang "Đổi"
  void markHasPassword() {
    final profile = state.profile;
    if (isClosed || profile == null || profile.hasPassword) return;
    emit(
      UserProfileState(
        profile: profile.copyWith(hasPassword: true),
        loading: false,
      ),
    );
  }

  /// Tải ảnh đại diện đã cắt lên và trả về URL để lưu cùng các trường khác.
  Future<String> uploadAvatar(Uint8List bytes) =>
      (_uploader ?? ImageUploadService()).uploadBytes(
        bytes,
        purpose: ImagePurpose.avatar,
      );

  /// Ảnh bìa trang cá nhân (chỉ người bán Professional lưu được)
  Future<String> uploadCover(Uint8List bytes) =>
      (_uploader ?? ImageUploadService()).uploadBytes(
        bytes,
        purpose: ImagePurpose.cover,
      );
}
