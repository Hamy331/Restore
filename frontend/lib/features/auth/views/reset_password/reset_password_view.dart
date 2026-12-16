import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/ui/layouts/t_responsive_layout.dart';

import '../../bloc/forms/auth_form_cubits.dart';
import 'reset_password_mobile_view.dart';

/// Trang /reset-password: tạo cubit của trang, chọn layout
class ResetPasswordView extends StatelessWidget {
  const ResetPasswordView({super.key, required this.resetToken});
  final String resetToken;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ResetPasswordCubit(),
    child: TResponsiveLayout(
      mobile: ResetPasswordMobileView(resetToken: resetToken),
    ),
  );
}
