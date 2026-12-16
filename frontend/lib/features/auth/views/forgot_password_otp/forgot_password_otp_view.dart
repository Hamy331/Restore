import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ui/layouts/t_responsive_layout.dart';
import '../../bloc/forms/auth_form_cubits.dart';
import 'forgot_password_otp_mobile_view.dart';

/// Trang /forgot-password/otp: tạo cubit của trang, chọn layout
class ForgotPasswordOtpView extends StatelessWidget {
  const ForgotPasswordOtpView({required this.email, super.key});
  final String email;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => VerifyResetCodeCubit(),
    child: TResponsiveLayout(mobile: ForgotPasswordOtpMobileView(email: email)),
  );
}
