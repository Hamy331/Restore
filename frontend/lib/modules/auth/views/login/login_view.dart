import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/ui/layouts/t_responsive_layout.dart';

import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_state.dart';
import '../../utils/auth_route_guard.dart';
import 'login_mobile_view.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) => BlocListener<AuthBloc, AuthState>(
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
    child: const TResponsiveLayout(mobile: LoginMobileView()),
  );
}
