import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_button.dart';
import '../bloc/otp/otp_countdown_cubit.dart';
import '../utils/auth_error_text.dart';
import 'auth_primitives.dart';
import 'otp_input.dart';

/// Phần thân chung của hai trang nhập mã OTP gửi qua email: xác minh email khi
/// đăng ký (/verify-email) và quên mật khẩu (/forgot-password/otp).
///
/// Tự lo ô nhập 6 số, đồng hồ chờ gửi lại ([OtpCountdownCubit]) và nút gửi
/// lại. Trang chỉ truyền chữ hiển thị và hai việc:
/// - [onVerify]: gửi mã đã nhập đủ 6 số (trang gọi cubit của mình).
/// - [onResend]: gửi lại mã; lỗi ném ra thì form tự hiện.
class OtpForm extends StatefulWidget {
  const OtpForm({
    required this.icon,
    required this.heading,
    required this.email,
    required this.verifyLabel,
    required this.verifyingLabel,
    required this.info,
    required this.isLoading,
    required this.error,
    required this.onVerify,
    required this.onResend,
    super.key,
  });

  final IconData icon;
  final String heading;
  final String email;
  final String verifyLabel;

  /// Chữ trên nút lúc đang gửi
  final String verifyingLabel;

  /// Ô ghi chú cuối form
  final String info;
  final bool isLoading;

  /// Lỗi xác minh từ cubit của trang (đã đổi ra câu báo)
  final String? error;
  final ValueChanged<String> onVerify;
  final Future<void> Function() onResend;

  @override
  State<OtpForm> createState() => _OtpFormState();
}

class _OtpFormState extends State<OtpForm> {
  final _countdown = OtpCountdownCubit()..start();
  String _otp = '';

  /// Lỗi tại chỗ (mã chưa đủ 6 số, gửi lại thất bại), ưu tiên hơn [OtpForm.error]
  String? _localError;

  @override
  void dispose() {
    _countdown.close();
    super.dispose();
  }

  void _verify() {
    if (_otp.length != 6) {
      setState(
        () => _localError = AppLocalizations.of(context)!.invalidOtpError,
      );
      return;
    }
    setState(() => _localError = null);
    widget.onVerify(_otp);
  }

  Future<void> _resend() async {
    try {
      await widget.onResend();
      if (!mounted) return;
      _countdown.start();
      setState(() => _localError = null);
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _localError = authErrorOf(AppLocalizations.of(context)!, error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final error = _localError ?? widget.error;
    return BlocBuilder<OtpCountdownCubit, OtpCountdownState>(
      bloc: _countdown,
      builder: (context, countdown) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AuthContextIcon(widget.icon),
          const SizedBox(height: 13),
          Text(
            widget.heading,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 13),
          Text(
            l10n.otpSentToEmail(widget.email),
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 13),
          OtpInput(onChanged: (value) => _otp = value),
          const SizedBox(height: 13),
          Center(
            child: Text(
              l10n.otpValidFor(countdown.formattedTime),
              style: TextStyle(
                fontSize: 12,
                color: countdown.canResend
                    ? Colors.red
                    : AppColors.textSecondary,
              ),
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 13),
            AuthFeedback(message: error),
          ],
          const SizedBox(height: 13),
          AppButton(
            label: widget.isLoading
                ? widget.verifyingLabel
                : widget.verifyLabel,
            isLoading: widget.isLoading,
            onPressed: widget.isLoading ? null : _verify,
          ),
          const SizedBox(height: 13),
          Center(
            child: TextButton(
              onPressed: countdown.canResend ? _resend : null,
              child: Text(
                l10n.resendOtp,
                style: TextStyle(
                  fontSize: 12,
                  color: countdown.canResend
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 13),
          AuthInfoBox(message: widget.info),
        ],
      ),
    );
  }
}
