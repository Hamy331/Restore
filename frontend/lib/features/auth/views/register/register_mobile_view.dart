import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/helpers/t_snackbar_helper.dart';
import '../../utils/auth_error_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../utils/auth_validators.dart';
import '../../bloc/register/register_bloc.dart';
import '../../bloc/register/register_event.dart';
import '../../bloc/register/register_state.dart';
import '../../widgets/auth_google_sign_in.dart';
import '../../widgets/auth_primitives.dart';
import '../../widgets/auth_text_field.dart';

class RegisterMobileView extends StatelessWidget {
  const RegisterMobileView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: true,
    backgroundColor: AppColors.surface,
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontalPadding = constraints.maxWidth >= 600 ? 24.0 : 20.0;
          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              0,
              horizontalPadding,
              24,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: AppLocalizations.of(context)!.back,
                            padding: EdgeInsets.zero,
                            alignment: Alignment.centerLeft,
                            onPressed: () => context.canPop()
                                ? context.pop()
                                : context.go('/login'),
                            icon: const Icon(AppIcons.back, size: 23),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            AppLocalizations.of(context)!.authSignUp,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    const RegisterForm(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

/// Form đăng ký, dùng chung cho trang /register và hộp thoại đăng nhập trên
/// desktop. Cần [RegisterBloc] ở trên.
///
/// [onLogin]: quay về đăng nhập (hộp thoại đổi bước, trang thì chuyển trang).
/// [onRegistered]: đăng ký xong, cần nhập mã gửi tới email; null thì mở trang
/// xác minh email.
class RegisterForm extends StatefulWidget {
  const RegisterForm({this.onLogin, this.onRegistered, super.key});

  final VoidCallback? onLogin;
  final void Function(String email)? onRegistered;

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _acceptedTerms = false;

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    _username.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<RegisterBloc, RegisterState>(
      listener: (context, state) {
        if (state is! RegisterSuccess) return;
        final email = _email.text.trim();
        if (widget.onRegistered != null) {
          widget.onRegistered!(email);
        } else {
          context.go('/verify-email?email=${Uri.encodeComponent(email)}');
        }
      },
      builder: (context, state) => Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.authRegisterTitle,
              style: const TextStyle(
                fontSize: 27,
                height: 1.15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.authRegisterSubtitle,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 26),
            AuthTextField(
              label: l10n.authFullName,
              hintText: l10n.authFullNameHint,
              borderRadius: 14,
              controller: _fullName,
              validator: (v) => AuthValidators.fullName(v, l10n),
              autofillHints: const [AutofillHints.name],
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 18),
            AuthTextField(
              label: l10n.authUsername,
              hintText: l10n.authUsernameHint,
              borderRadius: 14,
              controller: _username,
              validator: (v) => AuthValidators.username(v, l10n),
              autofillHints: const [AutofillHints.newUsername],
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 18),
            AuthTextField(
              label: 'Email',
              hintText: 'email@example.com',
              borderRadius: 14,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              validator: (v) => AuthValidators.email(v, l10n),
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 18),
            AuthTextField(
              label: l10n.password,
              hintText: l10n.authPasswordHint,
              borderRadius: 14,
              controller: _password,
              obscureText: true,
              validator: (v) => AuthValidators.password(v, l10n),
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 18),
            AuthTextField(
              label: l10n.authConfirmPassword,
              hintText: l10n.authConfirmPasswordHint,
              borderRadius: 14,
              controller: _confirmation,
              obscureText: true,
              validator: (value) =>
                  AuthValidators.confirmation(value, _password.text, l10n),
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 14),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 42),
              child: Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: _acceptedTerms,
                      activeColor: AppColors.primary,
                      checkColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      onChanged: (value) =>
                          setState(() => _acceptedTerms = value ?? false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                        children: [
                          TextSpan(text: l10n.authAgreePrefix),
                          TextSpan(
                            text: l10n.authAgreeTerms,
                            style: TextStyle(color: AppColors.primaryDark),
                          ),
                          TextSpan(text: l10n.authAgreeAnd),
                          TextSpan(
                            text: l10n.authAgreePrivacy,
                            style: TextStyle(color: AppColors.primaryDark),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (state is RegisterFailure) ...[
              const SizedBox(height: 10),
              AuthFeedback(
                message: authErrorText(
                  l10n,
                  code: state.code,
                  message: state.error,
                ),
              ),
            ],
            const SizedBox(height: 12),
            AppButton(
              label: state is RegisterLoading
                  ? l10n.authProcessing
                  : l10n.authSignUp,
              isLoading: state is RegisterLoading,
              height: authActionButtonHeight,
              borderRadius: authActionButtonRadius,
              onPressed: _submit,
            ),
            const AuthGoogleSignIn(spacing: 15),
            const SizedBox(height: 18),
            AuthSwitchPrompt(
              question: l10n.authHaveAccount,
              action: l10n.signIn,
              onPressed: widget.onLogin ?? () => context.go('/login'),
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptedTerms) {
      TSnackBarHelper.showWarning(
        context,
        message: AppLocalizations.of(context)!.authAcceptTermsRequired,
      );
      return;
    }
    context.read<RegisterBloc>().add(
      SubmitRegisterEvent(
        fullName: _fullName.text,
        username: _username.text,
        email: _email.text,
        password: _password.text,
      ),
    );
  }
}
