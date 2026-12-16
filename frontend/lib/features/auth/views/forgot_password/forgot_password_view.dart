import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/ui/layouts/t_responsive_layout.dart';

import '../../bloc/forms/auth_form_cubits.dart';
import 'forgot_password_mobile_view.dart';

/// Trang /forgot-password: tạo cubit của trang, chọn layout
class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ForgotPasswordCubit(),
    child: const TResponsiveLayout(mobile: ForgotPasswordMobileView()),
  );
}
