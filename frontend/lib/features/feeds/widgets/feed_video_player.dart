import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/network/media_url.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/app_local_image.dart';

/// Video bài Bảng tin kiểu mạng xã hội: tải sẵn khung hình đầu (không tự phát
/// trong danh sách), nút phát tròn ở giữa; đang phát thì chạm để dừng, có thanh
/// tiến trình mảnh, thời gian còn lại và nút tắt / bật tiếng.
///
/// [compact]: ô trong lưới nhiều ảnh / video, chỉ hiện khung hình đầu (cắt vừa
/// ô) với nút phát, chạm thì gọi [onTap] (mở trình xem toàn màn hình).
/// [autoplay]: phát ngay khi tải xong (trình xem toàn màn hình).
/// [poster]: ảnh bìa từ máy chủ; có thì hiện ảnh này và chỉ tải video khi bấm
/// phát (cuộn bảng tin không tốn dữ liệu video), không thì tải sẵn video để
/// lấy khung hình đầu.
/// [fill]: phủ kín khung cha (ô lớn trong lưới), cắt bớt mép video thay vì để
/// dải đen; mặc định giữ đúng tỉ lệ video.
class FeedVideoPlayer extends StatefulWidget {
  const FeedVideoPlayer({
    super.key,
    required this.url,
    this.poster,
    this.controllerBuilder,
    this.compact = false,
    this.autoplay = false,
    this.fill = false,
    this.onTap,
  });
  final String url;
  final String? poster;
  final VideoPlayerController Function(Uri)? controllerBuilder;
  final bool compact, autoplay, fill;
  final VoidCallback? onTap;
  @override
  State<FeedVideoPlayer> createState() => _FeedVideoPlayerState();
}

/// Vị trí lấy khung hình đầu làm ảnh bìa trên web
const _posterAt = Duration(milliseconds: 50);

class _FeedVideoPlayerState extends State<FeedVideoPlayer>
    with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  int _generation = 0;
  bool _loading = false, _failed = false;

  /// Người xem đã bấm phát (hoặc [FeedVideoPlayer.autoplay]): phát khi tải xong
  bool _wantPlay = false;

  /// Tải sẵn video khi hiện: không có ảnh bìa (cần khung hình đầu) hoặc tự phát
  bool get _preload => widget.poster == null || widget.autoplay;

  /// Màn đang hiện và app đang mở: chỉ khi đó mới được phát
  bool get _visible {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    return (lifecycle == null || lifecycle == AppLifecycleState.resumed) &&
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.of(context)?.isCurrent != false;
  }

  Future<void> _load() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _failed = false;
    });
    final generation = ++_generation;
    await _controller?.dispose();
    if (!mounted || generation != _generation) return;
    final uri = Uri.parse(resolveMediaUrl(widget.url)!);
    final controller =
        widget.controllerBuilder?.call(uri) ??
        VideoPlayerController.networkUrl(uri);
    _controller = controller;
    try {
      await controller.initialize();
      if (!mounted || controller != _controller) return;
      if (_wantPlay && _visible) {
        await controller.play();
      } else if (kIsWeb && widget.poster == null) {
        // Trình duyệt chỉ vẽ khung hình đầu sau khi tua: tua nhẹ để hiện ảnh
        // bìa thay vì khung đen
        await controller.seekTo(_posterAt);
      }
      _wantPlay = false;
    } catch (_) {
      if (mounted && controller == _controller) _failed = true;
    } finally {
      if (mounted && controller == _controller) {
        setState(() => _loading = false);
      }
    }
  }

  void _play() {
    final controller = _controller;
    if (controller != null && controller.value.isInitialized) {
      if (controller.value.position >= controller.value.duration) {
        controller.seekTo(Duration.zero);
      }
      controller.play();
      return;
    }
    setState(() => _wantPlay = true);
    if (_failed || controller == null) _load();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _wantPlay = widget.autoplay;
    // Tải khung hình đầu sau khung vẽ đầu tiên (đã có context để xét hiện / ẩn)
    if (_preload) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _load();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!TickerMode.valuesOf(context).enabled) _controller?.pause();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _controller?.pause();
  }

  @override
  void didUpdateWidget(FeedVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _generation++;
      _controller?.dispose();
      _controller = null;
      _failed = false;
      _loading = false;
      _wantPlay = widget.autoplay;
      if (_preload) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _load();
        });
      }
    }
  }

  @override
  void dispose() {
    _generation++;
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final controller = _controller;
    final ready = controller != null && controller.value.isInitialized;
    final poster = widget.poster;
    if (widget.compact && poster != null) {
      return GestureDetector(
        onTap: widget.onTap,
        child: ColoredBox(
          color: Colors.black,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppLocalImage(
                key: const ValueKey('feed-video-poster'),
                path: poster,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                cacheWidth: 700,
              ),
              Center(
                child: _PlayCircle(
                  tooltip: l.feedVideoPlay,
                  onTap: widget.onTap,
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (widget.compact) {
      return GestureDetector(
        onTap: widget.onTap,
        child: ColoredBox(
          color: Colors.black,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (ready)
                FittedBox(
                  fit: BoxFit.cover,
                  clipBehavior: Clip.hardEdge,
                  child: SizedBox(
                    width: controller.value.size.width,
                    height: controller.value.size.height,
                    child: VideoPlayer(controller),
                  ),
                ),
              Center(
                child: _PlayCircle(
                  tooltip: l.feedVideoPlay,
                  onTap: widget.onTap,
                ),
              ),
              if (ready)
                Positioned(
                  left: 8,
                  bottom: 8,
                  child: _TimeBadge(controller.value.duration),
                ),
            ],
          ),
        ),
      );
    }
    final aspect = ready && controller.value.aspectRatio > 0
        ? controller.value.aspectRatio
        : 16 / 9;
    final body = _failed
        ? Center(
            child: TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              onPressed: _play,
              icon: const Icon(Icons.refresh),
              label: Text(l.feedVideoUnavailable),
            ),
          )
        : !ready
        ? Stack(
            fit: StackFit.expand,
            children: [
              if (poster != null)
                AppLocalImage(
                  key: const ValueKey('feed-video-poster'),
                  path: poster,
                  width: double.infinity,
                  height: double.infinity,
                  fit: widget.fill ? BoxFit.cover : BoxFit.contain,
                  cacheWidth: 900,
                ),
              Center(
                child: _wantPlay
                    ? const CircularProgressIndicator(color: Colors.white)
                    : _PlayCircle(
                        key: const ValueKey('feed-video-play'),
                        tooltip: l.feedVideoPlay,
                        onTap: _play,
                      ),
              ),
            ],
          )
        : ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: controller,
            builder: (_, value, _) => _Playing(
              controller: controller,
              value: value,
              play: _play,
              fill: widget.fill,
            ),
          );
    if (widget.fill) {
      return ColoredBox(
        color: Colors.black,
        child: SizedBox.expand(child: body),
      );
    }
    return ColoredBox(
      color: Colors.black,
      child: ConstrainedBox(
        // Video dọc không chiếm cả màn: giới hạn chiều cao, hai bên nền đen
        constraints: const BoxConstraints(maxHeight: 520),
        child: AspectRatio(aspectRatio: aspect, child: body),
      ),
    );
  }
}

/// Video đã tải: chạm để dừng / phát, nút phát ở giữa khi dừng, thời gian còn
/// lại, tắt tiếng và thanh tiến trình mảnh ở đáy
class _Playing extends StatelessWidget {
  const _Playing({
    required this.controller,
    required this.value,
    required this.play,
    this.fill = false,
  });
  final VideoPlayerController controller;
  final VideoPlayerValue value;
  final VoidCallback play;

  /// Phủ kín khung (cắt mép video), các nút vẫn nằm trong khung
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final muted = value.volume == 0;
    final left = value.duration - value.position;
    return Stack(
      fit: StackFit.expand,
      children: [
        Semantics(
          button: true,
          label: value.isPlaying ? l.feedVideoPause : l.feedVideoPlay,
          child: GestureDetector(
            onTap: value.isPlaying ? controller.pause : play,
            child: fill && value.size.width > 0 && value.size.height > 0
                ? FittedBox(
                    fit: BoxFit.cover,
                    clipBehavior: Clip.hardEdge,
                    child: SizedBox(
                      width: value.size.width,
                      height: value.size.height,
                      child: VideoPlayer(controller),
                    ),
                  )
                : VideoPlayer(controller),
          ),
        ),
        if (!value.isPlaying)
          Center(
            child: _PlayCircle(
              key: const ValueKey('feed-video-play'),
              tooltip: l.feedVideoPlay,
              onTap: play,
            ),
          ),
        Positioned(
          left: 8,
          bottom: 12,
          child: _TimeBadge(left.isNegative ? Duration.zero : left),
        ),
        Positioned(
          right: 4,
          bottom: 6,
          child: IconButton(
            tooltip: muted ? l.feedVideoUnmute : l.feedVideoMute,
            style: IconButton.styleFrom(
              backgroundColor: Colors.black45,
              foregroundColor: Colors.white,
              minimumSize: const Size(32, 32),
              padding: EdgeInsets.zero,
            ),
            iconSize: 18,
            onPressed: () => controller.setVolume(muted ? 1 : 0),
            icon: Icon(muted ? Icons.volume_off : Icons.volume_up),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: VideoProgressIndicator(
            controller,
            allowScrubbing: true,
            padding: EdgeInsets.zero,
            colors: const VideoProgressColors(
              playedColor: AppColors.primary,
              bufferedColor: Colors.white38,
              backgroundColor: Colors.white24,
            ),
          ),
        ),
      ],
    );
  }
}

/// Nút phát tròn mờ ở giữa video
class _PlayCircle extends StatelessWidget {
  const _PlayCircle({super.key, required this.tooltip, this.onTap});
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: Colors.black54,
      shape: const CircleBorder(
        side: BorderSide(color: Colors.white70, width: 2),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: const SizedBox(
          width: 60,
          height: 60,
          child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 38),
        ),
      ),
    ),
  );
}

/// Thời lượng / thời gian còn lại dạng 0:42
class _TimeBadge extends StatelessWidget {
  const _TimeBadge(this.duration);
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final seconds = (duration.inMilliseconds + 500) ~/ 1000;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
