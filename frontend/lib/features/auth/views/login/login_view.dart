import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/ui/layouts/t_responsive_layout.dart';

import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_state.dart';
import '../../bloc/forms/auth_form_cubits.dart';
import '../../repositories/auth_repository.dart';
import '../../utils/auth_route_guard.dart';
import '../../widgets/login_dialog.dart';
import 'login_mobile_view.dart';

/// Trang /login: tạo [LoginCubit], chọn layout (desktop mở hộp đăng nhập thay
/// cho trang riêng) và chuyển trang khi vừa đăng nhập xong
class LoginView extends StatelessWidget {
  const LoginView({this.repository, super.key});

  /// Test truyền bản giả; app dùng API thật
  final AuthRepository? repository;

  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => LoginCubit(repository), child: _buildPage());

  Widget _buildPage() => BlocListener<AuthBloc, AuthState>(
    listenWhen: (previous, current) =>
        previous is! AuthAuthenticated && current is AuthAuthenticated,
    listener: (context, state) {
      // Dùng đích của trang đăng nhập đang hiển thị khi phiên vừa được lưu.
      if (ModalRoute.of(context)?.isCurrent != true) return;
      final destination = authRouteRedirect(
        state,
        GoRouterState.of(context).uri,
      );
      if (destination != null) context.go(destination);
    },
    child: const TResponsiveLayout(
      mobile: LoginMobileView(),
      desktop: _DesktopLoginRedirect(),
    ),
  );
}

/// Desktop không có trang đăng nhập riêng: thay /login bằng trang đang xem
/// (hoặc trang chủ) rồi mở hộp đăng nhập đè lên trên
class _DesktopLoginRedirect extends StatefulWidget {
  const _DesktopLoginRedirect();

  @override
  State<_DesktopLoginRedirect> createState() => _DesktopLoginRedirectState();
}

class _DesktopLoginRedirectState extends State<_DesktopLoginRedirect> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        _openInDialog(
          GoRouter.of(context),
          context.read<AuthBloc>(),
          GoRouterState.of(context).uri,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) =>
      const Scaffold(backgroundColor: AppColors.background);
}

Future<void> _openInDialog(
  GoRouter router,
  AuthBloc authBloc,
  Uri loginUri,
) async {
  final (:page, :target) = desktopLoginFallback(loginUri);
  router.go(page);
  // Đợi trang mới thay hẳn trang /login rồi mới mở hộp, kẻo hộp bị gỡ theo
  await _untilLeft(router, '/login');
  await WidgetsBinding.instance.endOfFrame;
  final context = router.routerDelegate.navigatorKey.currentContext;
  if (context == null || !context.mounted) return;
  if (authBloc.state is! AuthUnauthenticated) return;
  await showLoginDialog(context);
  if (authBloc.state is AuthAuthenticated && target != page) {
    router.go(target);
  }
}

Future<void> _untilLeft(GoRouter router, String path) {
  final delegate = router.routerDelegate;
  if (delegate.state.uri.path != path) return Future.value();
  final left = Completer<void>();
  void listener() {
    if (delegate.state.uri.path == path) return;
    delegate.removeListener(listener);
    left.complete();
  }

  delegate.addListener(listener);
  return left.future;
}
