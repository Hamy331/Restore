import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../utils/auth_validators.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_event.dart';
import '../../bloc/auth/auth_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../../bloc/login/login_bloc.dart';
import '../../bloc/login/login_event.dart';
import '../../bloc/login/login_state.dart';
import '../../widgets/auth_google_sign_in.dart';
import '../../widgets/auth_primitives.dart';
import '../../widgets/auth_screen.dart';
import '../../widgets/auth_text_field.dart';

class LoginMobileView extends StatelessWidget {
  const LoginMobileView({super.key});

  @override
  Widget build(BuildContext context) => AuthScreen(
    title: 'Đăng nhập',
    onBack: () => context.go('/welcome'),
    backgroundColor: AppColors.surface,
    child: const LoginForm(),
  );
}

/// Form đăng nhập dùng chung cho trang /login và hộp thoại đăng nhập trên
/// desktop. Cần [LoginBloc] ở trên.
///
/// [onLeave] chạy trước khi chuyển sang trang khác (quên mật khẩu, đăng ký,
/// xác minh email); hộp thoại dùng nó để tự đóng trước.
class LoginForm extends StatefulWidget {
  const LoginForm({this.onLeave, super.key});

  final VoidCallback? onLeave;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Lấy router trước khi [LoginForm.onLeave] đóng hộp thoại (context không còn dùng được sau đó)
  void _leave(void Function(GoRouter router) navigate) {
    final router = GoRouter.of(context);
    widget.onLeave?.call();
    navigate(router);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginBloc, LoginState>(
      listener: (context, state) {
        if (state is LoginSuccess) {
          // Router tự chuyển về trang đang định vào (?from=) hoặc /home
          context.read<AuthBloc>().add(LoggedIn(state.user));
        }
      },
      builder: (context, state) => Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Chào mừng trở lại',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Đăng nhập để lưu tin, nhắn tin và đăng bán.',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            // Bị đăng xuất vì phiên hết hạn (không phải tự đăng xuất)
            if (context.select<AuthBloc, bool>(
              (bloc) =>
                  bloc.state is AuthUnauthenticated &&
                  (bloc.state as AuthUnauthenticated).sessionExpired,
            )) ...[
              const SizedBox(height: 16),
              AuthFeedback(
                message: AppLocalizations.of(context)!.authSessionExpired,
              ),
            ],
            const SizedBox(height: 27),
            AuthTextField(
              label: 'Email',
              hintText: 'email@example.com',
              borderRadius: 14,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              validator: AuthValidators.email,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 18),
            AuthTextField(
              label: 'Mật khẩu',
              hintText: '••••••••',
              borderRadius: 14,
              controller: _password,
              obscureText: true,
              validator: AuthValidators.requiredPassword,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () =>
                    _leave((router) => router.push('/forgot-password')),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 14),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Quên mật khẩu?',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            if (state is LoginFailure) ...[
              const SizedBox(height: 13),
              AuthFeedback(
                message: state.error.isEmpty
                    ? 'Email hoặc mật khẩu chưa đúng. Vui lòng thử lại.'
                    : state.error,
              ),
              if (state.code == 'EMAIL_NOT_VERIFIED')
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      final email = Uri.encodeComponent(_email.text.trim());
                      _leave((router) => router.go('/verify-email?email=$email'));
                    },
                    child: const Text('Nhập mã xác minh'),
                  ),
                ),
            ],
            const SizedBox(height: 24),
            AppButton(
              label: state is LoginLoading ? 'Đang xử lý…' : 'Đăng nhập',
              isLoading: state is LoginLoading,
              height: 52,
              borderRadius: 28,
              onPressed: _submit,
            ),
            const AuthGoogleSignIn(),
            const SizedBox(height: 18),
            // Wrap: màn hẹp / chữ lớn thì "Đăng ký" xuống dòng thay vì tràn
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Chưa có tài khoản?',
                  style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                ),
                TextButton(
                  onPressed: () => _leave((router) => router.go('/register')),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.only(left: 8),
                    minimumSize: const Size(0, 24),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Đăng ký',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<LoginBloc>().add(
      SubmitLoginEvent(email: _email.text, password: _password.text),
    );
  }
}
