import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_icons.dart';

import '../../../../l10n/app_localizations.dart';
import '../../bloc/forms/auth_form_cubit.dart';
import '../../bloc/forms/auth_form_cubits.dart';
import '../../utils/auth_error_text.dart';
import '../../widgets/auth_screen.dart';
import '../../widgets/otp_form.dart';

/// Quên mật khẩu, bước 2: nhập mã gửi qua email. Mã đúng thì sang
/// /reset-password kèm resetToken.
class ForgotPasswordOtpMobileView extends StatelessWidget {
  const ForgotPasswordOtpMobileView({required this.email, super.key});
  final String email;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<VerifyResetCodeCubit>();
    return BlocConsumer<VerifyResetCodeCubit, AuthFormState<String>>(
      listener: (context, state) {
        if (state.isSuccess) {
          context.push('/reset-password', extra: state.result);
        }
      },
      builder: (context, state) => AuthScreen(
        title: l10n.verifyOtpTitle,
        onBack: () => context.pop(),
        child: OtpForm(
          icon: AppIcons.mail,
          heading: l10n.checkYourEmail,
          email: email,
          verifyLabel: l10n.verifyOtpButton,
          verifyingLabel: l10n.authVerifying,
          info: l10n.otpExpireInfo,
          isLoading: state.isLoading,
          error: authFormErrorText(l10n, state),
          onVerify: (otp) => cubit.verify(email, otp),
          onResend: () => cubit.resend(email),
        ),
      ),
    );
  }
}
