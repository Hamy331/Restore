import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../utils/auth_error_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../repositories/auth_repository.dart';
import '../../widgets/auth_screen.dart';
import '../../widgets/auth_primitives.dart';
import '../../widgets/auth_text_field.dart';
import '../../utils/auth_validators.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_event.dart';

class ResetPasswordMobileView extends StatefulWidget {
  const ResetPasswordMobileView({required this.resetToken, super.key});
  final String resetToken;

  @override
  State<ResetPasswordMobileView> createState() =>
      _ResetPasswordMobileViewState();
}

class _ResetPasswordMobileViewState extends State<ResetPasswordMobileView> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _authRepository = AuthRepository();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AuthScreen(
      title: l10n.authNewPassword,
      onBack: () => context.pop(),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AuthContextIcon(AppIcons.password),
            const SizedBox(height: 13),
            Text(
              l10n.authCreateNewPassword,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 13),
            Text(
              l10n.authResetPasswordSubtitle,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 13),
            AuthTextField(
              label: l10n.authNewPassword,
              hintText: l10n.authPasswordHint,
              controller: _password,
              obscureText: true,
              validator: (v) => AuthValidators.password(v, l10n),
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 13),
            AuthTextField(
              label: l10n.authConfirmPassword,
              hintText: l10n.authConfirmNewPasswordHint,
              controller: _confirmation,
              obscureText: true,
              validator: (value) =>
                  AuthValidators.confirmation(value, _password.text, l10n),
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 13),
            Text(
              l10n.authPasswordRule,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              l10n.authPasswordMatchRule,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 13),
              AuthFeedback(message: _error!),
            ],
            const SizedBox(height: 26),
            AppButton(
              label: _isLoading
                  ? l10n.authProcessing
                  : l10n.authResetPasswordTitle,
              isLoading: _isLoading,
              onPressed: _isLoading ? null : _submit,
            ),
          ],
        ),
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
      await _authRepository.resetPassword(widget.resetToken, _password.text);
      if (mounted) {
        context.read<AuthBloc>().add(LoggedOut());
        context.go('/password-reset-success');
      }
    } catch (e) {
      setState(() => _error = authErrorOf(AppLocalizations.of(context)!, e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
