import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_icons.dart';
import '../../../core/constants/app_colors.dart';

const authActionButtonHeight = 52.0;
const authActionButtonRadius = 28.0;

class AuthContextIcon extends StatelessWidget {
  const AuthContextIcon(this.icon, {super.key});
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      color: AppColors.primarySoft,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Icon(icon, size: 25, color: AppColors.primaryDark),
  );
}

class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key});

  @override
  Widget build(BuildContext context) => const Row(
    children: [
      Expanded(child: Divider()),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 10),
        child: Text(
          'hoặc',
          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ),
      Expanded(child: Divider()),
    ],
  );
}

/// Dòng chuyển giữa các bước đăng nhập, luôn nằm giữa: câu hỏi chữ xám, liên
/// kết chữ đậm (VD "Chưa có tài khoản? Đăng ký"). Hẹp quá thì liên kết xuống
/// dòng thay vì tràn.
class AuthSwitchPrompt extends StatelessWidget {
  const AuthSwitchPrompt({
    required this.question,
    required this.action,
    required this.onPressed,
    super.key,
  });

  final String question;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          question,
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            minimumSize: const Size(0, 36),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Text(action),
        ),
      ],
    ),
  );
}

class AuthGoogleButton extends StatelessWidget {
  const AuthGoogleButton({
    required this.onPressed,
    required this.label,
    this.isLoading = false,
    super.key,
  });

  /// `null`: nút mờ (đang xử lý hoặc nền tảng không hỗ trợ)
  final VoidCallback? onPressed;
  final String label;
  final bool isLoading;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: authActionButtonHeight,
    child: OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        disabledBackgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1F1F1F),
        disabledForegroundColor: const Color(0xFF5F6368),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        side: const BorderSide(color: Color(0xFF747775)),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(authActionButtonRadius),
          ),
        ),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLoading)
            const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Image.asset(
              'assets/images/auth/google-g.png',
              width: 20,
              height: 20,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
          const SizedBox(width: 10),
          Flexible(child: Text(label)),
        ],
      ),
    ),
  );
}

class AuthInfoBox extends StatelessWidget {
  const AuthInfoBox({required this.message, super.key});
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    constraints: const BoxConstraints(minHeight: 59),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.primarySoft,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        const Icon(AppIcons.info, size: 19, color: AppColors.primaryDark),
        const SizedBox(width: 9),
        Expanded(child: Text(message, style: const TextStyle(fontSize: 12))),
      ],
    ),
  );
}

class AuthFeedback extends StatelessWidget {
  const AuthFeedback({required this.message, super.key});
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    constraints: const BoxConstraints(minHeight: 58),
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
    decoration: BoxDecoration(
      color: AppColors.errorBg,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        const Icon(AppIcons.error, size: 19, color: AppColors.error),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.error,
            ),
          ),
        ),
      ],
    ),
  );
}

class ProtectedActionPrompt extends StatelessWidget {
  const ProtectedActionPrompt({
    required this.onLogin,
    required this.onContinueBrowsing,
    super.key,
  });

  final VoidCallback onLogin;
  final VoidCallback onContinueBrowsing;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.surface,
      border: Border.all(color: AppColors.border),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Đăng nhập để tiếp tục',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        const Text(
          'Bạn có thể xem và tìm tin không cần tài khoản. Đăng nhập để lưu tin, nhắn người bán, trả giá hoặc đăng tin.',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: onLogin,
            child: const Text('Đăng nhập'),
          ),
        ),
        Center(
          child: TextButton(
            onPressed: onContinueBrowsing,
            child: const Text(
              'Tiếp tục xem tin',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ),
      ],
    ),
  );
}
