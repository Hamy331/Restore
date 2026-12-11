import 'package:restore/features/auth/bloc/password_recovery/password_recovery_state.dart';
import 'package:restore/features/auth/bloc/password_recovery/password_recovery_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_icons.dart';
import '../../utils/auth_error_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../bloc/otp/otp_cubit.dart';
import '../../bloc/otp/otp_state.dart';
import '../../widgets/auth_primitives.dart';
import '../../widgets/auth_screen.dart';
import '../../widgets/otp_input.dart';

class ForgotPasswordOtpMobileView extends StatelessWidget {
  const ForgotPasswordOtpMobileView({required this.email, super.key});
  final String email;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => PasswordRecoveryCubit(),
    child: _ForgotPasswordOtpMobileViewBody(email: email),
  );
}

class _ForgotPasswordOtpMobileViewBody extends StatefulWidget {
  const _ForgotPasswordOtpMobileViewBody({required this.email});
  final String email;
  @override
  State<_ForgotPasswordOtpMobileViewBody> createState() =>
      _ForgotPasswordOtpMobileViewState();
}

class _ForgotPasswordOtpMobileViewState
    extends State<_ForgotPasswordOtpMobileViewBody> {
  String _otp = '';
  String? _error;

  @override
  Widget build(BuildContext context) {
    final isLoading =
        context.watch<PasswordRecoveryCubit>().state ==
        PasswordRecoveryState.submitting;
    final email = widget.email.isEmpty ? '' : widget.email;
    final l10n = AppLocalizations.of(context)!;

    return AuthScreen(
      title: l10n.verifyOtpTitle,
      onBack: () => context.pop(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthContextIcon(AppIcons.mail),
          const SizedBox(height: 13),
          Text(
            l10n.checkYourEmail,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 13),
          Text(
            l10n.otpSentToEmail(email),
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 13),
          OtpInput(onChanged: (value) => _otp = value),
          const SizedBox(height: 13),
          BlocBuilder<OtpCubit, OtpState>(
            builder: (context, state) {
              return Center(
                child: Text(
                  l10n.otpValidFor(state.formattedTime),
                  style: TextStyle(
                    fontSize: 12,
                    color: state.isExpired
                        ? Colors.red
                        : AppColors.textSecondary,
                  ),
                ),
              );
            },
          ),
          if (_error != null) ...[
            const SizedBox(height: 13),
            AuthFeedback(message: _error!),
          ],
          const SizedBox(height: 13),
          AppButton(
            label: isLoading ? l10n.authVerifying : l10n.verifyOtpButton,
            isLoading: isLoading,
            onPressed: isLoading ? null : () => _verify(l10n),
          ),
          const SizedBox(height: 13),
          BlocBuilder<OtpCubit, OtpState>(
            builder: (context, state) {
              return Center(
                child: TextButton(
                  onPressed: state.isExpired ? () => _resendOtp() : null,
                  child: Text(
                    l10n.resendOtp,
                    style: TextStyle(
                      fontSize: 12,
                      color: state.isExpired
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 13),
          AuthInfoBox(message: l10n.otpExpireInfo),
        ],
      ),
    );
  }

  Future<void> _verify(AppLocalizations l10n) async {
    if (_otp.length != 6) {
      setState(() => _error = l10n.invalidOtpError);
      return;
    }

    setState(() {
      _error = null;
    });

    try {
      final resetToken = await context.read<PasswordRecoveryCubit>().verify(
        widget.email,
        _otp,
      );
      if (mounted) {
        context.push('/reset-password', extra: resetToken);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = authErrorOf(AppLocalizations.of(context)!, e));
    }
  }

  Future<void> _resendOtp() async {
    try {
      await context.read<PasswordRecoveryCubit>().resendCode(widget.email);
      if (mounted) {
        context.read<OtpCubit>().resetTimer();
        setState(() => _error = null);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = authErrorOf(AppLocalizations.of(context)!, e));
    }
  }
}
