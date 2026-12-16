import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ui/layouts/t_responsive_layout.dart';
import '../../bloc/forms/auth_form_cubits.dart';
import 'email_verification_mobile_view.dart';

/// Trang /verify-email: tạo cubit của trang, chọn layout
class EmailVerificationView extends StatelessWidget {
  const EmailVerificationView({required this.email, super.key});
  final String email;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => VerifyEmailCubit(),
    child: TResponsiveLayout(mobile: EmailVerificationMobileView(email: email)),
  );
}
