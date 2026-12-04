import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:restore/core/ui/responsive/responsive_content.dart';
import 'package:restore/modules/professional/views/professional/professional_view.dart';
import 'package:restore/modules/auth/bloc/auth/auth_bloc.dart';
import 'package:restore/modules/auth/bloc/auth/auth_event.dart';
import 'package:restore/modules/auth/utils/auth_validators.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../services/media_picker_service.dart';
import '../../../../shared/widgets/app_action_buttons.dart';
import '../../../../shared/widgets/app_option_sheet.dart';

import '../../../../shared/widgets/image_crop/image_crop.dart';
import '../../../../shared/widgets/image_crop/image_crop_view.dart';
import '../../bloc/user_profile/user_profile_cubit.dart';
import '../../bloc/user_profile/user_profile_state.dart';
import '../../models/profile_models.dart';
import 'widgets/edit_profile_avatar.dart';
import 'widgets/profile_photo_sheet.dart';
import 'widgets/edit_profile_banner.dart';
import 'widgets/email_change_flow.dart';
import 'widgets/phone_verify_flow.dart';
import 'package:restore/core/routes/profile_path.dart';
import 'package:restore/services/phone_otp_service.dart';

export 'package:restore/core/utils/helpers/phone_number.dart'
    show normalizePhone;

enum _PhotoKind { avatar, cover }

class EditProfileMobileView extends StatefulWidget {
  const EditProfileMobileView({super.key, this.picker});

  final MediaPickerService? picker;

  @override
  State<EditProfileMobileView> createState() => _EditProfileMobileViewState();
}

class _EditProfileMobileViewState extends State<EditProfileMobileView> {
  late final ProfileData? _profile = context
      .read<UserProfileCubit>()
      .state
      .profile;
  late final _name = TextEditingController(text: _profile?.fullName);
  late final _username = TextEditingController(text: _profile?.username);
  late final _bio = TextEditingController(text: _profile?.bio ?? '');

  /// Ảnh đại diện / ảnh bìa đang dùng. Đổi ảnh thì tải lên và lưu ngay (như
  /// các ứng dụng khác), không chờ bấm Lưu thay đổi.
  late String? _avatarUrl = _profile?.avatarUrl;
  late String? _coverUrl = _profile?.coverUrl;

  /// Ảnh vừa cắt đang tải lên: hiện ngay thay cho ảnh cũ
  Uint8List? _avatarPreview, _coverPreview;
  bool _loadingAvatar = false, _loadingCover = false;
  bool _saving = false, _showErrors = false;
  String? _usernameError;

  // Ảnh bìa: chỉ người bán Professional đổi được
  late final bool _isProfessional = _profile?.isProfessional ?? false;

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _bio.dispose();
    super.dispose();
  }

  bool get _photoBusy => _loadingAvatar || _loadingCover;

  /// Bấm ảnh đại diện / ảnh bìa: chụp ảnh, chọn từ thư viện hoặc xoá ảnh
  Future<void> _changePhoto(_PhotoKind kind) async {
    if (_saving || _photoBusy) return;
    final l = AppLocalizations.of(context)!;
    final avatar = kind == _PhotoKind.avatar;
    final action = await showProfilePhotoSheet(
      context,
      title: avatar ? l.accChangeProfilePhoto : l.msChangeCover,
      canRemove: avatar ? _avatarUrl != null : _coverUrl != null,
    );
    if (action == null || !mounted) return;
    if (action == ProfilePhotoAction.remove) return _savePhoto(kind, null);
    final Uint8List source;
    try {
      final paths = await (widget.picker ?? MediaPickerService()).pickImages(
        source: action == ProfilePhotoAction.camera
            ? MediaSource.camera
            : MediaSource.gallery,
        limit: 1,
      );
      if (paths.isEmpty || !mounted) return;
      source = await XFile(paths.first).readAsBytes();
    } on PlatformException {
      return; // người dùng từ chối quyền truy cập ảnh / camera: giữ nguyên
    } catch (_) {
      if (mounted) _error(l.feedPhotoError);
      return;
    }
    if (!mounted) return;
    final cropped = await ImageCropView.open(
      context,
      source,
      frame: avatar ? CropFrame.avatar : CropFrame.profileCover,
      title: avatar ? l.accAvatarCropTitle : l.msCoverCropTitle,
      simple: true,
    );
    if (cropped != null && mounted) await _savePhoto(kind, cropped);
  }

  /// Tải ảnh [bytes] lên rồi lưu vào hồ sơ ngay; [bytes] null là xoá ảnh
  Future<void> _savePhoto(_PhotoKind kind, Uint8List? bytes) async {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<UserProfileCubit>();
    final avatar = kind == _PhotoKind.avatar;
    setState(() {
      if (avatar) {
        _loadingAvatar = true;
        _avatarPreview = bytes;
      } else {
        _loadingCover = true;
        _coverPreview = bytes;
      }
    });
    var saved = false;
    try {
      final url = bytes == null
          ? null
          : avatar
          ? await cubit.uploadAvatar(bytes)
          : await cubit.uploadCover(bytes);
      if (!mounted || cubit.isClosed) return;
      saved =
          await cubit.update({avatar ? 'avatarUrl' : 'coverUrl': url}) ==
          ProfileSaveResult.saved;
    } catch (_) {
      saved = false;
    }
    if (!mounted) return;
    final profile = cubit.state.profile;
    setState(() {
      _loadingAvatar = _loadingCover = false;
      _avatarPreview = _coverPreview = null;
      if (saved) {
        _avatarUrl = profile?.avatarUrl;
        _coverUrl = profile?.coverUrl;
      }
    });
    if (!saved) {
      _error(bytes == null ? l.accSaveError : l.accAvatarUploadError);
      return;
    }
    if (avatar) _syncIdentity();
    TSnackBarHelper.showSuccess(
      context,
      message: bytes == null
          ? l.accPhotoRemoved
          : avatar
          ? l.accAvatarUpdated
          : l.accCoverUpdated,
    );
  }

  /// Báo phần đăng nhập (ảnh / tên trên thanh đầu trang) hồ sơ vừa đổi
  void _syncIdentity({String? email}) {
    final profile = context.read<UserProfileCubit>().state.profile;
    if (profile == null) return;
    try {
      context.read<AuthBloc>().add(
        ProfileIdentityUpdated(
          id: profile.id,
          fullName: profile.fullName,
          username: profile.username,
          avatarUrl: profile.avatarUrl,
          email: email ?? profile.email,
          phone: profile.phone,
        ),
      );
    } catch (_) {
      // Trang mở riêng (test) không có AuthBloc
    }
  }

  void _error(String message) =>
      TSnackBarHelper.showError(context, message: message);

  bool get _nameValid => _name.text.trim().isNotEmpty;
  // Tên đang dùng (có thể đặt trước khi có luật mới) không kiểm lại, chỉ kiểm khi đổi
  bool get _usernameValid =>
      _username.text.trim() == _profile?.username ||
      AuthValidators.usernamePattern.hasMatch(_username.text.trim());

  Future<void> _save() async {
    if (_saving || _photoBusy) return;
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<UserProfileCubit>();
    setState(() {
      _showErrors = true;
      _usernameError = null;
    });
    if (!_nameValid || !_usernameValid) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _saving = true);
    // Ảnh đại diện / ảnh bìa đã lưu ngay lúc đổi, ở đây chỉ gửi phần chữ
    final changes = <String, dynamic>{
      if (_name.text.trim() != _profile?.fullName)
        'fullName': _name.text.trim(),
      if (_username.text.trim() != _profile?.username)
        'username': _username.text.trim(),
      if (_bio.text.trim() != (_profile?.bio ?? '')) 'bio': _bio.text.trim(),
    };
    if (changes.isEmpty) {
      context.pop();
      return;
    }
    final result = await cubit.update(changes);
    if (!mounted) return;
    switch (result) {
      case ProfileSaveResult.saved:
        context.pop(true);
      case ProfileSaveResult.usernameTaken:
        setState(() {
          _saving = false;
          _usernameError = l.accUsernameTaken;
        });
      case ProfileSaveResult.invalidUsername:
        setState(() {
          _saving = false;
          _usernameError = l.accUsernameInvalid;
        });
      case ProfileSaveResult.usernameChangeTooSoon:
        setState(() {
          _saving = false;
          _usernameError = l.accUsernameChangeTooSoon;
        });
      case ProfileSaveResult.invalidPhone || ProfileSaveResult.failed:
        setState(() => _saving = false);
        _error(l.accSaveError);
    }
  }

  bool get _hasChanges =>
      _name.text.trim() != (_profile?.fullName ?? '') ||
      _username.text.trim() != (_profile?.username ?? '') ||
      _bio.text.trim() != (_profile?.bio ?? '');

  String _t(String vn, String en) => _vi ? vn : en;

  /// Bấm ảnh bìa: người bán Professional đổi / xoá; người dùng khác được
  /// nhắc rằng ảnh bìa dành cho người bán Professional
  Future<void> _onBannerTap() async {
    if (_saving || _photoBusy) return;
    if (!_isProfessional) {
      final goPro = await showAppOptionSheet<bool>(
        context,
        title: _t(
          'Ảnh bìa dành cho người bán Professional',
          'Cover photos are for Professional sellers',
        ),
        subtitle: _t(
          'Tài khoản thường dùng bìa mặc định. Chuyển sang Professional để đặt ảnh bìa riêng.',
          'Regular accounts use the default cover. Go Professional to set your own.',
        ),
        icon: AppIcons.verified,
        options: [
          AppSheetOption(
            true,
            AppLocalizations.of(context)!.professionalActivate,
            icon: AppIcons.verified,
          ),
        ],
      );
      if (goPro == true && mounted) context.push(ProfessionalView.path);
      return;
    }
    await _changePhoto(_PhotoKind.cover);
  }

  /// Thông tin tài khoản mở sẵn; thông tin riêng tư thu gọn
  bool _accountOpen = true, _privateOpen = false;

  bool get _vi => Localizations.localeOf(context).languageCode == 'vi';

  /// Thêm, đổi hoặc xác minh số điện thoại: chỉ lưu số đã xác minh bằng OTP
  /// (lưu ngay, không cần bấm Lưu thay đổi). [phone] là số điền sẵn.
  Future<void> _verifyPhone(String? phone) async {
    final otp = FirebasePhoneOtpService();
    if (!otp.supported) {
      _error(
        _vi
            ? 'Hãy xác minh số điện thoại trên ứng dụng Android hoặc trang web.'
            : 'Verify your phone number in the Android app or on the website.',
      );
      return;
    }
    final cubit = context.read<UserProfileCubit>();
    final verified = await showPhoneVerifyFlow(context, cubit, phone, otp: otp);
    if (verified == null || !mounted) return;
    setState(() {});
    TSnackBarHelper.showSuccess(
      context,
      message: _vi ? 'Đã xác minh số $verified' : 'Verified $verified',
    );
  }

  /// Dòng số điện thoại (như dòng email): chưa có số thì nút Thêm số; có số
  /// thì hiện số, dấu đã xác minh và nút Cập nhật (chưa xác minh thì Xác minh)
  Widget _phoneRow(
    ProfileData? live,
    AppLocalizations l,
    String Function(String, String) t,
  ) {
    final phone = live?.phone ?? '';
    final verified = live?.phoneVerified == true;
    if (phone.isEmpty) {
      return Padding(
        key: const ValueKey('edit-profile-phone-row'),
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.phone,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Transform.translate(
              // Chữ nút thẳng mép trái với nhãn phía trên
              offset: const Offset(-8, 0),
              child: AppLinkButton(
                key: const ValueKey('edit-profile-phone-add'),
                icon: Icons.add,
                label: t('Thêm số điện thoại', 'Add number'),
                onPressed: _saving ? null : () => _verifyPhone(null),
              ),
            ),
          ],
        ),
      );
    }
    return _ReadOnlyRow(
      fieldKey: 'edit-profile-phone-row',
      label: l.phone,
      value: phone,
      verified: verified,
      caption: verified
          ? t(
              'Người mua gọi cho bạn qua số này khi bạn có tin đang bán.',
              'Buyers can call you on this number while you have listings for sale.',
            )
          : t(
              'Chưa xác minh. Xác minh để nhận huy hiệu đã xác minh.',
              'Not verified. Verify to get the verified badge.',
            ),
      action: AppLinkButton(
        key: const ValueKey('edit-profile-phone-update'),
        label: verified ? t('Cập nhật', 'Update') : t('Xác minh', 'Verify'),
        onPressed: _saving ? null : () => _verifyPhone(phone),
      ),
    );
  }

  /// Đổi email: bảng 2 bước (email mới + mật khẩu, rồi mã OTP gửi tới email
  /// mới). Email đổi ngay trên server nên báo luôn cho phần đăng nhập.
  Future<void> _changeEmail() async {
    final cubit = context.read<UserProfileCubit>();
    final email = await showEmailChangeFlow(context, cubit);
    if (email == null || !mounted) return;
    _syncIdentity(email: email);
    setState(() {});
    TSnackBarHelper.showSuccess(
      context,
      message: _vi ? 'Đã đổi email thành $email' : 'Email changed to $email',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final vi = Localizations.localeOf(context).languageCode == 'vi';
    String t(String vn, String en) => vi ? vn : en;
    final usernameError =
        _usernameError ??
        (_showErrors && !_usernameValid ? l.accUsernameInvalid : null);
    final liveProfile = context.watch<UserProfileCubit>().state.profile;
    final email = liveProfile?.email ?? '';
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const Icon(AppIcons.back, color: AppColors.textPrimary),
            onPressed: _saving ? null : () => context.pop(),
          ),
          centerTitle: true,
          title: Text(
            l.accEditTitle,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        bottomNavigationBar: ColoredBox(
          color: AppColors.surface,
          child: SafeArea(
            top: false,
            child: Align(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: AppPrimaryActionButton(
                    key: const ValueKey('edit-profile-save'),
                    label: l.saveChanges,
                    isLoading: _saving,
                    onPressed: _saving || _photoBusy || !_hasChanges
                        ? null
                        : _save,
                  ),
                ),
              ),
            ),
          ),
        ),
        body: ResponsiveContent(
          maxWidth: 680,
          padding: EdgeInsets.zero,
          child: AbsorbPointer(
            absorbing: _saving,
            child: ListView(
              key: const ValueKey('edit-profile-list'),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                // Ảnh bìa (chỉ người bán Professional đổi được); ảnh đại diện đè lên mép dưới
                EditProfileBanner(
                  editable: _isProfessional,
                  url: _coverUrl,
                  bytes: _coverPreview,
                  busy: _loadingCover,
                  onTap: _onBannerTap,
                  changeLabel: l.msChangeCover,
                  lockedLabel: t(
                    'Chỉ dành cho người bán Professional',
                    'Professional sellers only',
                  ),
                  avatar: EditProfileAvatar(
                    bytes: _avatarPreview,
                    url: _avatarUrl,
                    busy: _loadingAvatar,
                    onTap: () => _changePhoto(_PhotoKind.avatar),
                  ),
                ),
                const SizedBox(height: 24),
                // Thông tin tài khoản (hiện trên hồ sơ công khai)
                _Section(
                  key: const ValueKey('edit-profile-account'),
                  title: t('Thông tin tài khoản', 'Account details'),
                  icon: Icons.visibility_outlined,
                  caption: t(
                    'Hiện trên hồ sơ công khai của bạn',
                    'This info appears on your public profile',
                  ),
                  open: _accountOpen,
                  onToggle: () => setState(() => _accountOpen = !_accountOpen),
                  children: [
                    _Field(
                      fieldKey: 'edit-profile-username',
                      controller: _username,
                      label: l.accUsername,
                      prefix: '@',
                      maxLength: 30,
                      helper:
                          '${t('Hồ sơ công khai', 'Public profile')}: '
                          '${kIsWeb ? Uri.base.origin : ''}'
                          '${profilePath(id: _profile?.id ?? '', username: _username.text.trim())}\n'
                          '${l.accUsernameHelper}',
                      error: usernameError,
                      onChanged: (_) => setState(() => _usernameError = null),
                    ),
                    _Field(
                      fieldKey: 'edit-profile-name',
                      controller: _name,
                      label: l.accDisplayName,
                      hint: l.accDisplayNameHint,
                      maxLength: 80,
                      error: _showErrors && !_nameValid
                          ? l.accNameRequired
                          : null,
                      onChanged: (_) => setState(() {}),
                    ),
                    _Field(
                      fieldKey: 'edit-profile-bio',
                      controller: _bio,
                      label: l.accBio,
                      hint: l.accBioHint,
                      maxLength: 300,
                      showCounter: true,
                      multiline: true,
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Thông tin riêng tư (chỉ mình người dùng thấy)
                _Section(
                  key: const ValueKey('edit-profile-private'),
                  title: t('Thông tin riêng tư', 'Private details'),
                  icon: AppIcons.lock,
                  caption: t('Chỉ mình bạn thấy', 'Only you can see this'),
                  open: _privateOpen,
                  onToggle: () => setState(() => _privateOpen = !_privateOpen),
                  children: [
                    _ReadOnlyRow(
                      fieldKey: 'edit-profile-email-row',
                      label: l.email,
                      value: email.isEmpty
                          ? l.accNotProvided
                          : maskEmail(email),
                      verified: email.isNotEmpty,
                      caption: t(
                        'Dùng để đăng nhập. Đổi email cần mã xác nhận gửi tới email mới.',
                        'Used to sign in. Changing it needs a code sent to the new email.',
                      ),
                      action: AppLinkButton(
                        key: const ValueKey('edit-profile-email-update'),
                        label: t('Cập nhật', 'Update'),
                        onPressed: _changeEmail,
                      ),
                    ),
                    _phoneRow(liveProfile, l, t),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Che bớt phần trước @ của email: giữ 2 ký tự đầu và 2 ký tự cuối
/// (VD `22****59@student.edu.vn`), tên quá ngắn thì chỉ giữ ký tự đầu.
String maskEmail(String email) {
  final at = email.indexOf('@');
  if (at <= 0) return email;
  final name = email.substring(0, at), domain = email.substring(at);
  if (name.length <= 4) return '${name[0]}***$domain';
  return '${name.substring(0, 2)}****${name.substring(name.length - 2)}$domain';
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
  );
}

/// Nhóm thông tin thu gọn / mở ra: tiêu đề, một dòng ghi chú có icon (ai thấy
/// được) và mũi tên bên phải
class _Section extends StatelessWidget {
  const _Section({
    super.key,
    required this.title,
    required this.icon,
    required this.caption,
    required this.open,
    required this.onToggle,
    required this.children,
  });

  final String title, caption;
  final IconData icon;
  final bool open;
  final VoidCallback onToggle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionTitle(title),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(icon, size: 15, color: AppColors.textSecondary),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            caption,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                open ? Icons.expand_less : Icons.expand_more,
                color: AppColors.textPrimary,
              ),
            ],
          ),
        ),
      ),
      if (open) ...[const SizedBox(height: 8), ...children],
    ],
  );
}

/// Ô nhập có nhãn nổi, viền mảnh, lỗi / gợi ý bên dưới
class _Field extends StatelessWidget {
  const _Field({
    required this.fieldKey,
    required this.controller,
    required this.label,
    required this.maxLength,
    this.hint,
    this.prefix,
    this.helper,
    this.error,
    this.showCounter = false,
    this.multiline = false,
    this.onChanged,
  });

  final String fieldKey, label;
  final TextEditingController controller;
  final int maxLength;
  final String? hint, prefix, helper, error;
  final bool showCounter, multiline;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: color),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        key: ValueKey(fieldKey),
        controller: controller,
        onChanged: onChanged,
        maxLength: maxLength,
        minLines: multiline ? 3 : 1,
        maxLines: multiline ? 6 : 1,
        textInputAction: multiline
            ? TextInputAction.newline
            : TextInputAction.next,
        style: const TextStyle(fontSize: 15),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixText: prefix,
          helperText: error == null ? helper : null,
          helperMaxLines: 4,
          errorText: error,
          errorMaxLines: 2,
          alignLabelWithHint: multiline,
          counterText: showCounter ? null : '',
          filled: false,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          border: border(AppColors.border),
          enabledBorder: border(AppColors.border),
          focusedBorder: border(AppColors.actionPrimary),
        ),
      ),
    );
  }
}

/// Dòng chỉ xem (email, số điện thoại tài khoản)
class _ReadOnlyRow extends StatelessWidget {
  const _ReadOnlyRow({
    required this.fieldKey,
    required this.label,
    required this.value,
    this.caption,
    this.verified = false,
    this.action,
  });

  final String fieldKey, label, value;
  final String? caption;
  final bool verified;

  /// Nút bên phải dòng (VD Cập nhật email)
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    key: ValueKey(fieldKey),
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            // Giá trị + dấu xác minh bên trái, nút (nếu có) sát mép phải
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      value,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (verified) ...[
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.check_circle_outline,
                      size: 17,
                      color: AppColors.success,
                    ),
                  ],
                ],
              ),
            ),
            ?action,
          ],
        ),
        if (caption != null) ...[
          const SizedBox(height: 2),
          Text(
            caption!,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    ),
  );
}
