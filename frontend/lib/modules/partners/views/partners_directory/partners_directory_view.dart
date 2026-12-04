import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/config/app_environment.dart';

import '../../bloc/followed_partners/followed_partners_cubit.dart';
import '../../bloc/partners_directory/partners_directory_cubit.dart';
import '../../repositories/partner_following_repository.dart';
import '../../repositories/partner_directory_repository.dart';
import 'partners_directory_page.dart';

/// Route `/partners`: Đối Tác RoundStore, người bán Professional có giấy phép
/// kinh doanh đã duyệt, cùng poster và sản phẩm của họ, chia thành các khu.
class PartnersDirectoryView extends StatelessWidget {
  const PartnersDirectoryView({
    super.key,
    this.repository,
    this.followingRepository,
  });
  final PartnerDirectoryRepository? repository;

  /// Dải "Đối tác bạn theo dõi"; mặc định theo [repository] (mock hay API)
  final PartnerFollowingRepository? followingRepository;

  static const String path = '/partners';

  @override
  Widget build(BuildContext context) {
    final repository =
        this.repository ??
        (AppEnvironment.useMockData
            ? MockPartnerDirectoryRepository()
            : ApiPartnerDirectoryRepository());
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              PartnersDirectoryCubit(repository: repository)..start(),
        ),
        BlocProvider(
          create: (_) => FollowedPartnersCubit(
            followingRepository ??
                (repository is MockPartnerDirectoryRepository
                    ? MockPartnerFollowingRepository()
                    : PartnerFollowingRepository()),
          )..load(),
        ),
      ],
      // Một trang tự chia điện thoại / tablet / desktop theo bề ngang
      child: const PartnersDirectoryPage(),
    );
  }
}
