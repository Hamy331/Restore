import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/config/app_environment.dart';
import 'package:restore/core/ui/layouts/t_responsive_layout.dart';

import '../../bloc/post_composer/post_composer_cubit.dart';
import '../../bloc/post_composer/post_composer_state.dart';
import '../../repositories/feed_post_repository.dart';
import '../../repositories/recent_photos_repository.dart';
import 'post_composer_mobile_view.dart';
import '../../../feeds/widgets/feed_professional_invitation.dart';

/// Route `/feeds/compose`: viết bài lên Bảng tin (chữ, nền màu, ảnh, gắn
/// tin đăng, chủ đề, gắn thẻ, vị trí, liên kết). Đăng xong trả về id bài.
class PostComposerView extends StatelessWidget {
  /// Mở sẵn lưới ảnh (bấm nút ảnh ở Bảng tin)
  final bool openPhotos;

  const PostComposerView({
    super.key,
    this.openPhotos = false,
    this.repository,
    this.recentPhotosRepository,
  });
  final FeedPostRepository? repository;
  final RecentPhotosRepository? recentPhotosRepository;

  static const String path = '/feeds/compose';

  static String location({bool openPhotos = false}) => Uri(
    path: path,
    queryParameters: openPhotos ? {'panel': 'photos'} : null,
  ).toString();

  @override
  Widget build(BuildContext context) {
    final source =
        repository ??
        (AppEnvironment.useMockData
            ? MockFeedPostRepository()
            : ApiFeedPostRepository());
    return _AccessGate(
      repository: source,
      child: BlocProvider(
        create: (_) => PostComposerCubit(
          repository: source,
          recentPhotosRepository:
              recentPhotosRepository ??
              (AppEnvironment.useMockData
                  ? MockRecentPhotosRepository()
                  : DeviceRecentPhotosRepository()),
          initialPanel: openPhotos
              ? PostComposerPanel.photos
              : PostComposerPanel.none,
        )..start(),
        child: const TResponsiveLayout(mobile: PostComposerMobileView()),
      ),
    );
  }
}

class _AccessGate extends StatefulWidget {
  const _AccessGate({required this.repository, required this.child});
  final FeedPostRepository repository;
  final Widget child;
  @override
  State<_AccessGate> createState() => _AccessGateState();
}

class _AccessGateState extends State<_AccessGate> {
  late Future<bool> access = widget.repository.canPost();
  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
    future: access,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (snapshot.data == true) return widget.child;
      return Scaffold(
        appBar: AppBar(),
        body: FeedProfessionalInvitation(
          onReturn: () async {
            setState(() => access = widget.repository.canPost());
          },
        ),
      );
    },
  );
}
