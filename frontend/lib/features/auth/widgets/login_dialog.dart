import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';

import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_state.dart';
import '../bloc/forms/auth_form_cubits.dart';
import '../repositories/auth_repository.dart';
import '../views/forgot_password/forgot_password_mobile_view.dart';
import '../views/login/login_mobile_view.dart';
import '../views/register/register_mobile_view.dart';

/// Hộp đăng nhập nổi giữa màn hình (desktop): người dùng ở lại trang đang xem,
/// đăng nhập xong hộp tự đóng.
Future<void> showLoginDialog(BuildContext context) => showDialog<void>(
  context: context,
  barrierColor: Colors.black54,
  builder: (_) => const LoginDialog(),
);

enum _Step { login, register, forgotPassword }

/// Đăng nhập, đăng ký và quên mật khẩu đổi qua lại ngay trong hộp. Chỉ khi
/// cần nhập mã gửi qua email thì hộp đóng và mở trang nhập mã.
class LoginDialog extends StatefulWidget {
  const LoginDialog({this.repository, super.key});

  /// Test truyền bản giả; app dùng API thật
  final AuthRepository? repository;

  @override
  State<LoginDialog> createState() => _LoginDialogState();
}

class _LoginDialogState extends State<LoginDialog> {
  late final _repository = widget.repository ?? AuthRepository();
  var _step = _Step.login;

  void _go(_Step step) => setState(() => _step = step);

  /// Lấy router trước khi đóng hộp (context không còn dùng được sau đó)
  void _closeThen(void Function(GoRouter router) navigate) {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    navigate(router);
  }

  String _title(AppLocalizations l10n) => switch (_step) {
    _Step.login => l10n.signIn,
    _Step.register => l10n.authSignUp,
    _Step.forgotPassword => l10n.authForgotPasswordTitle,
  };

  Widget _form() => switch (_step) {
    _Step.login => LoginForm(
      key: const ValueKey(_Step.login),
      onLeave: () => Navigator.of(context).pop(),
      onRegister: () => _go(_Step.register),
      onForgotPassword: () => _go(_Step.forgotPassword),
    ),
    _Step.register => RegisterForm(
      key: const ValueKey(_Step.register),
      onLogin: () => _go(_Step.login),
      onRegistered: (email) => _closeThen(
        (router) =>
            router.go('/verify-email?email=${Uri.encodeComponent(email)}'),
      ),
    ),
    _Step.forgotPassword => ForgotPasswordForm(
      key: const ValueKey(_Step.forgotPassword),
      onLogin: () => _go(_Step.login),
      onSent: (email) => _closeThen(
        (router) => router.push(
          '/forgot-password/otp?email=${Uri.encodeComponent(email)}',
        ),
      ),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height - 48;
    final atLogin = _step == _Step.login;
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (_, current) => current is AuthAuthenticated,
      listener: (context, _) => Navigator.of(context).pop(),
      child: Dialog(
        backgroundColor: AppColors.surface,
        insetPadding: const EdgeInsets.all(24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 440, maxHeight: maxHeight),
          child: MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => LoginCubit(_repository)),
              BlocProvider(create: (_) => RegisterCubit(_repository)),
              BlocProvider(create: (_) => ForgotPasswordCubit(_repository)),
            ],
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(atLogin ? 24 : 8, 12, 8, 0),
                  child: Row(
                    children: [
                      if (!atLogin)
                        IconButton(
                          tooltip: l10n.authBackToSignIn,
                          onPressed: () => _go(_Step.login),
                          icon: const Icon(AppIcons.back, size: 22),
                        ),
                      Expanded(
                        child: Text(
                          _title(l10n),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).closeButtonTooltip,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(AppIcons.close, size: 22),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                    // Đổi bước: hộp co giãn mượt theo chiều cao form mới
                    child: AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOut,
                      alignment: Alignment.topCenter,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        layoutBuilder: (current, previous) => Stack(
                          alignment: Alignment.topCenter,
                          children: [...previous, ?current],
                        ),
                        child: _form(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
