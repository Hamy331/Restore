import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/ui/layouts/t_responsive_layout.dart';

import '../../bloc/partner_posters_cubit.dart';
import '../../repositories/partner_poster_repository.dart';
import 'partner_posters_mobile_view.dart';

/// Route `/partner-posters`: Đối tác thuê poster quảng cáo (gói 3 / 7 / 14 ngày,
/// trả bằng xu). Poster đã duyệt hiện ở banner trang chủ (nhãn "Tài trợ"), đầu
/// mục Đối Tác RoundStore và trang cá nhân Đối tác.
class PartnerPostersView extends StatelessWidget {
  const PartnerPostersView({super.key, this.repository});

  /// Thay nguồn dữ liệu khi test
  final PartnerPosterRepository? repository;

  static const String path = '/partner-posters';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        PartnerPostersCubit(repository: repository ?? PartnerPosterRepository())
          ..load(),
    child: const TResponsiveLayout(mobile: PartnerPostersMobileView()),
  );
}
