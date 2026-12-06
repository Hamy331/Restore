import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../utils/auth_error_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../repositories/auth_repository.dart';
import '../../widgets/auth_primitives.dart';
import '../../widgets/auth_screen.dart';
import '../../widgets/auth_text_field.dart';
import '../../utils/auth_validators.dart';

class ForgotPasswordMobileView extends StatelessWidget {
  const ForgotPasswordMobileView({super.key});

  @override
  Widget build(BuildContext context) => AuthScreen(
    title: AppLocalizations.of(context)!.authForgotPasswordTitle,
    onBack: () => context.go('/login'),
    child: const ForgotPasswordForm(),
  );
}

/// Form gửi mã đặt lại mật khẩu, dùng chung cho trang /forgot-password và
/// hộp thoại đăng nhập trên desktop.
///
/// [onLogin]: quay về đăng nhập (hộp thoại đổi bước, trang thì chuyển trang).
/// [onSent]: đã gửi mã tới email; null thì mở trang nhập mã.
class ForgotPasswordForm extends StatefulWidget {
  const ForgotPasswordForm({
    this.onLogin,
    this.onSent,
    this.repository,
    super.key,
  });

  final VoidCallback? onLogin;
  final void Function(String email)? onSent;

  /// Test truyền bản giả; app dùng API thật
  final AuthRepository? repository;

  @override
  State<ForgotPasswordForm> createState() => _ForgotPasswordFormState();
}

class _ForgotPasswordFormState extends State<ForgotPasswordForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  late final _authRepository = widget.repository ?? AuthRepository();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthContextIcon(AppIcons.lock),
          const SizedBox(height: 16),
          Text(
            l10n.authResetPasswordTitle,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.authForgotPasswordSubtitle,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          AuthTextField(
            label: 'Email',
            hintText: 'email@example.com',
            borderRadius: 14,
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            validator: (v) => AuthValidators.email(v, l10n),
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
          ),
          if (_error != null) ...[
            const SizedBox(height: 13),
            AuthFeedback(message: _error!),
          ],
          const SizedBox(height: 24),
          AppButton(
            label: _isLoading ? l10n.authSending : l10n.authSendCode,
            isLoading: _isLoading,
            height: 52,
            borderRadius: 28,
            onPressed: _isLoading ? null : _submit,
          ),
          const SizedBox(height: 18),
          AuthSwitchPrompt(
            question: l10n.authRememberPassword,
            action: l10n.signIn,
            onPressed: widget.onLogin ?? () => context.go('/login'),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final email = _email.text.trim();
      await _authRepository.forgotPassword(email);
      if (!mounted) return;
      if (widget.onSent != null) {
        widget.onSent!(email);
      } else {
        context.push(
          '/forgot-password/otp?email=${Uri.encodeComponent(email)}',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = authErrorOf(AppLocalizations.of(context)!, e));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
