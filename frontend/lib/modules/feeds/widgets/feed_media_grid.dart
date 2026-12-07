import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/shared/widgets/app_local_image.dart';
import '../models/feed_models.dart';
import 'feed_video_player.dart';

/// Khoảng cách giữa các ô trong lưới
const _gap = 2.0;

/// Số ô hiện tối đa trong lưới; còn nữa thì ô cuối ghi "+N"
const _maxTiles = 4;

/// Ảnh / video của bài theo kiểu mạng xã hội:
/// - 1: ảnh theo khung (cắt tối đa chiều cao), video phát ngay trong bài
/// - 2: hai ô vuông cạnh nhau
/// - 3: một ô lớn trên, hai ô dưới
/// - 4 trở lên: một ô lớn trên, ba ô dưới; còn nữa thì ô cuối ghi "+N"
/// Bài có video thì video đầu tiên lên ô đầu (ô lớn, phát ngay trong bài), các
/// ô khác giữ thứ tự người đăng. Chạm ô nào thì mở trình xem toàn màn hình ở
/// đúng ảnh / video đó (trình xem theo thứ tự người đăng).
class FeedMediaGrid extends StatelessWidget {
  const FeedMediaGrid({super.key, required this.media});
  final List<FeedMedia> media;

  /// Vị trí trong [media] của từng ô, theo thứ tự hiển thị
  List<int> get _order {
    final video = media.indexWhere((item) => item.isVideo);
    final order = [for (var i = 0; i < media.length; i++) i];
    if (video > 0) order.insert(0, order.removeAt(video));
    return order;
  }

  void _open(BuildContext context, int index) =>
      showFeedMediaViewer(context, media, initialIndex: index);

  /// Ô thứ [slot] trong lưới; [large]: ô lớn trên cùng, video phát ngay ở đó
  Widget _tile(
    BuildContext context,
    int slot, {
    int more = 0,
    bool large = false,
  }) {
    final index = _order[slot];
    final item = media[index];
    final key = ValueKey('feed-media-$slot');
    if (large && item.isVideo) {
      // Phủ kín ô lớn (tỉ lệ ô khác tỉ lệ video), không để dải đen
      return SizedBox.expand(
        key: key,
        child: FeedVideoPlayer(url: item.url, poster: item.poster, fill: true),
      );
    }
    final tile = item.isVideo
        ? FeedVideoPlayer(
            key: key,
            url: item.url,
            poster: item.poster,
            compact: true,
            onTap: () => _open(context, index),
          )
        : GestureDetector(
            key: key,
            onTap: () => _open(context, index),
            child: AppLocalImage(
              path: item.url,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              cacheWidth: 700,
            ),
          );
    if (more == 0) return tile;
    return GestureDetector(
      onTap: () => _open(context, index),
      child: Stack(
        fit: StackFit.expand,
        children: [
          tile,
          ColoredBox(
            color: Colors.black54,
            child: Center(
              child: Text(
                '+$more',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (media.isEmpty) return const SizedBox.shrink();
    if (media.length == 1) {
      final item = media.single;
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: item.isVideo
            ? FeedVideoPlayer(url: item.url, poster: item.poster)
            : GestureDetector(
                key: const ValueKey('feed-media-0'),
                onTap: () => _open(context, 0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 480),
                  child: AppLocalImage(
                    path: item.url,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    cacheWidth: 900,
                  ),
                ),
              ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          if (media.length == 2) {
            return SizedBox(
              height: (width - _gap) / 2,
              child: Row(
                children: [
                  Expanded(child: _tile(context, 0)),
                  const SizedBox(width: _gap),
                  Expanded(child: _tile(context, 1)),
                ],
              ),
            );
          }
          final below = media.length == 3 ? 2 : 3;
          final belowHeight = media.length == 3
              ? (width - _gap) / 2 * 0.8
              : (width - 2 * _gap) / 3;
          final more = media.length - _maxTiles;
          return Column(
            children: [
              SizedBox(
                height: width * 0.62,
                width: double.infinity,
                child: _tile(context, 0, large: true),
              ),
              const SizedBox(height: _gap),
              SizedBox(
                height: belowHeight,
                child: Row(
                  children: [
                    for (var i = 1; i <= below; i++) ...[
                      if (i > 1) const SizedBox(width: _gap),
                      Expanded(
                        child: _tile(
                          context,
                          i,
                          more: i == below && more > 0 ? more : 0,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Trình xem toàn màn hình: vuốt ngang qua các ảnh / video của bài, ảnh chụm
/// để phóng to, video đang xem tự phát (trang khác tạm dừng).
Future<void> showFeedMediaViewer(
  BuildContext context,
  List<FeedMedia> media, {
  int initialIndex = 0,
}) => Navigator.of(context, rootNavigator: true).push<void>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => FeedMediaViewer(media: media, initialIndex: initialIndex),
  ),
);

class FeedMediaViewer extends StatefulWidget {
  const FeedMediaViewer({
    super.key,
    required this.media,
    this.initialIndex = 0,
  });
  final List<FeedMedia> media;
  final int initialIndex;

  @override
  State<FeedMediaViewer> createState() => _FeedMediaViewerState();
}

class _FeedMediaViewerState extends State<FeedMediaViewer> {
  late final PageController _pages = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int index) => _pages.animateToPage(
    index,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final total = widget.media.length;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              // Trên web kéo chuột cũng chuyển trang được, không chỉ vuốt
              scrollBehavior: ScrollConfiguration.of(
                context,
              ).copyWith(dragDevices: PointerDeviceKind.values.toSet()),
              controller: _pages,
              itemCount: total,
              onPageChanged: (index) => setState(() => _index = index),
              itemBuilder: (_, index) {
                final item = widget.media[index];
                // Trang không xem thì tắt ticker để video ở đó tự dừng
                return TickerMode(
                  enabled: index == _index,
                  child: item.isVideo
                      ? Center(
                          child: FeedVideoPlayer(
                            url: item.url,
                            poster: item.poster,
                            autoplay: index == widget.initialIndex,
                          ),
                        )
                      : InteractiveViewer(
                          maxScale: 4,
                          child: Center(
                            child: AppLocalImage(
                              path: item.url,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                );
              },
            ),
            // Mũi tên hai bên cho chuột / bàn phím (kéo chuột trên ảnh là để
            // xem ảnh đã phóng to)
            if (_index > 0)
              _PageArrow(
                key: const ValueKey('feed-viewer-previous'),
                alignment: Alignment.centerLeft,
                icon: Icons.chevron_left,
                tooltip: MaterialLocalizations.of(context).previousPageTooltip,
                onPressed: () => _go(_index - 1),
              ),
            if (_index < total - 1)
              _PageArrow(
                key: const ValueKey('feed-viewer-next'),
                alignment: Alignment.centerRight,
                icon: Icons.chevron_right,
                tooltip: MaterialLocalizations.of(context).nextPageTooltip,
                onPressed: () => _go(_index + 1),
              ),
            Positioned(
              top: 4,
              left: 4,
              right: 16,
              child: Row(
                children: [
                  IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    color: Colors.white,
                    icon: const Icon(AppIcons.close),
                    onPressed: () => Navigator.maybePop(context),
                  ),
                  const Spacer(),
                  if (total > 1)
                    Text(
                      '${_index + 1}/$total',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Nút tròn mờ chuyển ảnh / video trước, sau trong trình xem
class _PageArrow extends StatelessWidget {
  const _PageArrow({
    super.key,
    required this.alignment,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });
  final Alignment alignment;
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Align(
    alignment: alignment,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: IconButton(
        tooltip: tooltip,
        style: IconButton.styleFrom(
          backgroundColor: Colors.black45,
          foregroundColor: Colors.white,
        ),
        icon: Icon(icon, size: 28),
        onPressed: onPressed,
      ),
    ),
  );
}
