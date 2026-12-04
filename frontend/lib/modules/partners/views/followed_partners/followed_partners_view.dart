import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/ui/layouts/t_responsive_layout.dart';

import '../../bloc/following_feed/following_feed_cubit.dart';
import '../../repositories/partner_following_repository.dart';
import 'followed_partners_mobile_view.dart';

/// Route `/following-partners`: các Đối tác mình đang theo dõi và tin mới
/// nhất của họ.
class FollowedPartnersView extends StatelessWidget {
  const FollowedPartnersView({super.key, this.repository});

  final PartnerFollowingRepository? repository;

  static const String path = '/following-partners';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        FollowingFeedCubit(repository ?? PartnerFollowingRepository())..load(),
    child: const TResponsiveLayout(mobile: FollowedPartnersMobileView()),
  );
}
