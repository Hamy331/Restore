import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/professional_cubit.dart';
import '../../repositories/professional_repository.dart';
import 'professional_mobile_view.dart';

class ProfessionalView extends StatelessWidget {
  const ProfessionalView({super.key, this.repository});

  static const String path = '/my-shop/professional';
  final ProfessionalRepository? repository;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        ProfessionalCubit(repository ?? ProfessionalRepository())..load(),
    child: const ProfessionalMobileView(),
  );
}
