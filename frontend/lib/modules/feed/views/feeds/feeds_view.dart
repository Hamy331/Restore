import 'package:flutter/material.dart';
import 'package:restore/core/ui/layouts/t_responsive_layout.dart';

import 'feeds_mobile_view.dart';
import '../../repositories/feed_post_repository.dart';

/// Tab Bảng tin. Danh sách bài viết chưa làm; đầu trang có ô "Bạn đang
/// nghĩ gì?" mở màn hình viết bài.
class FeedsView extends StatelessWidget {
  const FeedsView({super.key, this.repository});
  final FeedPostRepository? repository;

  static const String path = '/feeds';

  @override
  Widget build(BuildContext context) =>
      TResponsiveLayout(mobile: FeedsMobileView(repository: repository));
}
