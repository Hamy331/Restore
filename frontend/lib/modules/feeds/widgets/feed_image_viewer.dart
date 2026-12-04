import 'package:flutter/material.dart';
import '../../../shared/widgets/gallery/app_photo_viewer.dart';

/// Xem ảnh bài viết / bình luận toàn màn hình bằng trình xem ảnh chung của app
/// (chụm hoặc chạm hai lần để phóng to, kéo dọc để đóng).
///
/// [heroTag] là tiền tố: ảnh trong thẻ bài viết bọc [Hero] với tag
/// `appGalleryHeroTag(heroTag, 0)` để ảnh bay mượt khi mở và đóng.
Future<void> showFeedImage(
  BuildContext context,
  String url, {
  required String heroTag,
}) => showAppPhotoViewer(context, images: [url], heroTag: heroTag);
