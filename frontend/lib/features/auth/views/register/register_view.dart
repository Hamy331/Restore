import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/ui/layouts/t_responsive_layout.dart';

import '../../bloc/forms/auth_form_cubits.dart';
import '../../repositories/auth_repository.dart';
import 'register_mobile_view.dart';

/// Trang /register: tạo cubit của trang, chọn layout
class RegisterView extends StatelessWidget {
  const RegisterView({this.repository, super.key});

  /// Test truyền bản giả; app dùng API thật
  final AuthRepository? repository;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => RegisterCubit(repository),
    child: const TResponsiveLayout(mobile: RegisterMobileView()),
  );
}
