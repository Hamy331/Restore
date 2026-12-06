import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:restore/core/network/media_url.dart';
import 'package:restore/l10n/app_localizations.dart';

/// Tải và phát khi người xem bấm; không tự phát trong danh sách hoặc khi vừa mở tin.
class ListingVideoPlayer extends StatefulWidget {
  const ListingVideoPlayer({
    super.key,
    required this.url,
    this.controllerBuilder,
  });
  final String url;
  final VideoPlayerController Function(Uri)? controllerBuilder;
  @override
  State<ListingVideoPlayer> createState() => _ListingVideoPlayerState();
}

class _ListingVideoPlayerState extends State<ListingVideoPlayer>
    with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  int _generation = 0;
  bool _loading = false, _failed = false;
  Future<void> _start() async {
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
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if ((lifecycle == null || lifecycle == AppLifecycleState.resumed) &&
          TickerMode.valuesOf(context).enabled &&
          ModalRoute.of(context)?.isCurrent != false) {
        await controller.play();
      }
    } catch (_) {
      if (mounted && controller == _controller) _failed = true;
    } finally {
      if (mounted && controller == _controller) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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
  void didUpdateWidget(ListingVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _generation++;
      _controller?.dispose();
      _controller = null;
      _failed = false;
      _loading = false;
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
    if (_loading) {
      return const SizedBox(
        height: 180,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_failed) {
      return TextButton.icon(
        onPressed: _start,
        icon: const Icon(Icons.refresh),
        label: Text(l.listingVideoUnavailable),
      );
    }
    if (controller == null || !controller.value.isInitialized) {
      return SizedBox(
        height: 180,
        child: Center(
          child: FilledButton.icon(
            key: const ValueKey('listing-video-play'),
            onPressed: _start,
            icon: const Icon(Icons.play_arrow),
            label: Text(l.listingVideoPlay),
          ),
        ),
      );
    }
    return Column(
      children: [
        AspectRatio(
          aspectRatio: controller.value.aspectRatio,
          child: VideoPlayer(controller),
        ),
        VideoProgressIndicator(controller, allowScrubbing: true),
        ValueListenableBuilder<VideoPlayerValue>(
          valueListenable: controller,
          builder: (_, value, _) => IconButton(
            tooltip: value.isPlaying ? l.listingVideoPause : l.listingVideoPlay,
            onPressed: () =>
                value.isPlaying ? controller.pause() : controller.play(),
            icon: Icon(value.isPlaying ? Icons.pause : Icons.play_arrow),
          ),
        ),
      ],
    );
  }
}
