import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../repositories/auth_repository.dart';
import '../../widgets/auth_primitives.dart';
import '../../widgets/auth_screen.dart';
import '../../widgets/auth_text_field.dart';
import '../../utils/auth_validators.dart';

class ForgotPasswordMobileView extends StatefulWidget {
  const ForgotPasswordMobileView({super.key});

  @override
  State<ForgotPasswordMobileView> createState() =>
      _ForgotPasswordMobileViewState();
}

class _ForgotPasswordMobileViewState extends State<ForgotPasswordMobileView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _authRepository = AuthRepository();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthScreen(
    title: 'Quên mật khẩu',
    onBack: () => context.go('/login'),
    child: Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthContextIcon(AppIcons.lock),
          const SizedBox(height: 13),
          const Text(
            'Đặt lại mật khẩu',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 13),
          const Text(
            'Nhập email đã đăng ký. RoundStore sẽ gửi mã xác minh để bạn tạo mật khẩu mới.',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 13),
          AuthTextField(
            label: 'Email',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            validator: AuthValidators.email,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
          ),
          if (_error != null) ...[
            const SizedBox(height: 13),
            AuthFeedback(message: _error!),
          ],
          const SizedBox(height: 13),
          AppButton(
            label: _isLoading ? 'Đang gửi...' : 'Gửi mã OTP',
            isLoading: _isLoading,
            onPressed: _isLoading ? null : _submit,
          ),
          const SizedBox(height: 13),
          Center(
            child: TextButton(
              onPressed: () => context.go('/login'),
              child: const Text(
                'Nhớ mật khẩu?  Đăng nhập',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await _authRepository.forgotPassword(_email.text);
      if (mounted) {
        context.push(
          '/forgot-password/otp?email=${Uri.encodeComponent(_email.text)}',
        );
      }
    } catch (e) {
      setState(() => _error = e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
