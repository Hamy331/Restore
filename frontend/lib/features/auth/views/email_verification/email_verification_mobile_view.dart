import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/data/models/user_model.dart';

import '../../../../l10n/app_localizations.dart';
import '../../bloc/forms/auth_form_cubit.dart';
import '../../bloc/forms/auth_form_cubits.dart';
import '../../utils/auth_error_text.dart';
import '../../widgets/auth_screen.dart';
import '../../widgets/otp_form.dart';

/// Nhập mã xác minh email sau khi đăng ký. Mã đúng thì phiên đã được lưu,
/// sang /email-verified.
class EmailVerificationMobileView extends StatelessWidget {
  const EmailVerificationMobileView({required this.email, super.key});
  final String email;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<VerifyEmailCubit>();
    return BlocConsumer<VerifyEmailCubit, AuthFormState<UserModel>>(
      listener: (context, state) {
        if (state.isSuccess) context.go('/email-verified');
      },
      builder: (context, state) => AuthScreen(
        title: l10n.verifyEmailTitle,
        onBack: () => context.go('/register'),
        child: OtpForm(
          icon: AppIcons.mailOpen,
          heading: l10n.enterVerificationCode,
          email: email,
          verifyLabel: l10n.verifyEmailButton,
          verifyingLabel: l10n.authProcessing,
          info: l10n.emailVerifyInfo,
          isLoading: state.isLoading,
          error: authFormErrorText(l10n, state),
          onVerify: (otp) => cubit.verify(email, otp),
          onResend: () => cubit.resend(email),
        ),
      ),
    );
  }
}
