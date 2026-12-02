import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/services/google_sign_in_service.dart';

import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/google/google_auth_cubit.dart';
import '../repositories/auth_repository.dart';
import 'auth_primitives.dart';

/// Vạch "hoặc" + nút "Tiếp tục với Google" của trang đăng nhập / đăng ký.
///
/// Đăng nhập xong thì báo [AuthBloc] ([LoggedIn]); router tự chuyển trang như
/// đăng nhập bằng mật khẩu. Trên web di động, trang quay về từ Google cũng tự
/// hoàn tất ở đây. Nền tảng không hỗ trợ (iOS, desktop) thì không hiện gì.
class AuthGoogleSignIn extends StatelessWidget {
  const AuthGoogleSignIn({
    this.spacing = 16,
    this.repository,
    this.service,
    super.key,
  });

  final double spacing;

  /// Test truyền bản giả; app dùng API và Firebase thật
  final AuthRepository? repository;
  final GoogleSignInService? service;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => GoogleAuthCubit(
      repository ?? AuthRepository(),
      service ?? FirebaseGoogleSignInService(),
    )..resumeRedirect(),
    child: _GoogleSignInBody(spacing: spacing),
  );
}

class _GoogleSignInBody extends StatelessWidget {
  const _GoogleSignInBody({required this.spacing});
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<GoogleAuthCubit>();
    if (!cubit.supported) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<GoogleAuthCubit, GoogleAuthState>(
      listenWhen: (previous, current) =>
          current.status == GoogleAuthStatus.success &&
          previous.status != GoogleAuthStatus.success,
      listener: (context, state) =>
          context.read<AuthBloc>().add(LoggedIn(state.user!)),
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: spacing),
          const AuthDivider(),
          SizedBox(height: spacing),
          AuthGoogleButton(
            borderRadius: 28,
            height: 52,
            label: state.isLoading
                ? l10n.authGoogleLoading
                : l10n.authGoogleContinue,
            isLoading: state.isLoading,
            // Gọi thẳng, không bọc async: trình duyệt chỉ cho mở cửa sổ
            // đăng nhập trong lượt bấm
            onPressed:
                state.isLoading || state.status == GoogleAuthStatus.success
                ? null
                : cubit.signIn,
          ),
          if (state.status == GoogleAuthStatus.failure) ...[
            const SizedBox(height: 12),
            AuthFeedback(message: googleErrorMessage(l10n, state)),
          ],
        ],
      ),
    );
  }
}

/// Câu báo lỗi theo [GoogleAuthState.errorCode]; lỗi backend chưa có câu
/// riêng thì dùng câu backend trả về
String googleErrorMessage(AppLocalizations l10n, GoogleAuthState state) =>
    switch (state.errorCode) {
      'popup-blocked' => l10n.authGooglePopupBlocked,
      'network' || 'NETWORK_ERROR' => l10n.authGoogleNetwork,
      'unavailable' ||
      'GOOGLE_SIGN_IN_UNAVAILABLE' => l10n.authGoogleUnavailable,
      'ACCOUNT_DISABLED' => l10n.authGoogleAccountDisabled,
      'GOOGLE_ACCOUNT_CONFLICT' => l10n.authGoogleAccountConflict,
      'failed' || 'INVALID_GOOGLE_TOKEN' || null => l10n.authGoogleFailed,
      _ => state.serverMessage ?? l10n.authGoogleFailed,
    };
