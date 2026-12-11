import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/features/account/bloc/change_password/change_password_state.dart';
import 'package:restore/features/account/bloc/change_password/change_password_cubit.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';
import 'package:restore/shared/widgets/desktop/desktop_page_title.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../auth/repositories/auth_repository.dart';
import '../../../auth/utils/auth_validators.dart';

/// Đổi mật khẩu khi đang đăng nhập (mở từ dòng Mật khẩu ở Sửa hồ sơ).
///
/// Ba ô: mật khẩu hiện tại, mật khẩu mới, nhập lại. Tài khoản chỉ đăng nhập
/// Google chưa có mật khẩu ([firstPassword], `?first=1`) thì không hỏi mật
/// khẩu hiện tại. Lưu xong máy chủ đăng xuất các thiết bị khác, máy này nhận
/// phiên mới; trang đóng lại với kết quả `true`.
class ChangePasswordView extends StatelessWidget {
  const ChangePasswordView({
    super.key,
    this.firstPassword = false,
    this.repository,
  });

  static const String path = '/profile/password';

  /// Đường dẫn mở trang; [hasPassword] false thì vào chế độ đặt mật khẩu đầu
  static String location({required bool hasPassword}) =>
      hasPassword ? path : '$path?first=1';

  final bool firstPassword;

  /// Test truyền repository mẫu; mặc định gọi API
  final AuthRepository? repository;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ChangePasswordCubit(repository: repository),
    child: _ChangePasswordViewBody(firstPassword: firstPassword),
  );
}

class _ChangePasswordViewBody extends StatefulWidget {
  const _ChangePasswordViewBody({required this.firstPassword});
  final bool firstPassword;
  @override
  State<_ChangePasswordViewBody> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<_ChangePasswordViewBody> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  String? _currentError, _nextError, _confirmError, _error;

  bool get _first => widget.firstPassword;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  /// Kiểm tra như backend trước khi gửi; trả false nếu có ô sai
  bool _validate(AppLocalizations l) {
    final current = _current.text, next = _next.text;
    setState(() {
      _error = null;
      _currentError = !_first && current.isEmpty ? l.pwCurrentRequired : null;
      _nextError = AuthValidators.password(next, l) != null
          ? l.pwWeak
          : (!_first && next == current ? l.pwSameAsCurrent : null);
      _confirmError = _confirm.text != next ? l.pwMismatch : null;
    });
    return _currentError == null && _nextError == null && _confirmError == null;
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context)!;
    if (context.read<ChangePasswordCubit>().state ==
            ChangePasswordState.saving ||
        !_validate(l)) {
      return;
    }
    try {
      await context.read<ChangePasswordCubit>().changePassword(
        currentPassword: _first ? null : _current.text,
        newPassword: _next.text,
      );
      if (!mounted) return;
      TSnackBarHelper.showSuccess(
        context,
        message: _first ? l.pwSetDone : l.pwChanged,
      );
      if (context.canPop()) {
        context.pop(true);
      } else {
        context.go('/account');
      }
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        switch (error.code) {
          case 'WRONG_PASSWORD':
            _currentError = l.pwWrongCurrent;
          case 'PASSWORD_REQUIRED':
            _currentError = l.pwCurrentRequired;
          case 'SAME_PASSWORD':
            _nextError = l.pwSameAsCurrent;
          case 'WEAK_PASSWORD':
            _nextError = l.pwWeak;
          // Câu của máy chủ có thời gian phải chờ
          case 'RATE_LIMITED':
            _error = error.message;
          default:
            _error = l.pwFailed;
        }
      });
    } catch (_) {
      if (mounted) setState(() => _error = l.pwFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final busy =
        context.watch<ChangePasswordCubit>().state ==
        ChangePasswordState.saving;
    final theme = Theme.of(context).textTheme;
    final title = _first ? l.pwSetTitle : l.pwChangeTitle;
    return Scaffold(
      appBar: isDesktopLayout(context)
          ? DesktopSectionBar(title: title)
          : AppBar(title: Text(title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: AutofillGroup(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                children: [
                  Text(
                    _first ? l.pwSetIntro : l.pwChangeIntro,
                    key: const ValueKey('change-password-intro'),
                    style: theme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (!_first) ...[
                    _PasswordField(
                      fieldKey: 'change-password-current',
                      controller: _current,
                      label: l.pwCurrent,
                      error: _currentError,
                      autofill: AutofillHints.password,
                    ),
                    const SizedBox(height: 14),
                  ],
                  _PasswordField(
                    fieldKey: 'change-password-new',
                    controller: _next,
                    label: l.pwNew,
                    helper: l.pwRules,
                    error: _nextError,
                    autofill: AutofillHints.newPassword,
                  ),
                  const SizedBox(height: 14),
                  _PasswordField(
                    fieldKey: 'change-password-confirm',
                    controller: _confirm,
                    label: l.pwConfirm,
                    error: _confirmError,
                    autofill: AutofillHints.newPassword,
                    onSubmitted: _submit,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      key: const ValueKey('change-password-error'),
                      style: const TextStyle(
                        color: AppColors.error,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  FilledButton(
                    key: const ValueKey('change-password-submit'),
                    onPressed: busy ? null : _submit,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                    ),
                    child: busy
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l.pwSubmit),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ô mật khẩu có nút hiện / ẩn
class _PasswordField extends StatefulWidget {
  const _PasswordField({
    required this.fieldKey,
    required this.controller,
    required this.label,
    required this.autofill,
    this.helper,
    this.error,
    this.onSubmitted,
  });

  final String fieldKey, label, autofill;
  final TextEditingController controller;
  final String? helper, error;
  final VoidCallback? onSubmitted;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => TextField(
    key: ValueKey(widget.fieldKey),
    controller: widget.controller,
    obscureText: _hidden,
    autofillHints: [widget.autofill],
    textInputAction: widget.onSubmitted == null
        ? TextInputAction.next
        : TextInputAction.done,
    onSubmitted: (_) => widget.onSubmitted?.call(),
    decoration: InputDecoration(
      labelText: widget.label,
      helperText: widget.helper,
      helperMaxLines: 2,
      errorText: widget.error,
      errorMaxLines: 2,
      border: const OutlineInputBorder(),
      suffixIcon: IconButton(
        tooltip: _hidden
            ? AppLocalizations.of(context)!.pwShow
            : AppLocalizations.of(context)!.pwHide,
        onPressed: () => setState(() => _hidden = !_hidden),
        icon: Icon(
          _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
      ),
    ),
  );
}
