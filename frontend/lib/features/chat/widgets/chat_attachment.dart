import 'package:restore/features/chat/bloc/conversation/conversation_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import '../models/chat_models.dart';

class ChatAttachment extends StatefulWidget {
  const ChatAttachment({
    super.key,
    required this.thread,
    required this.message,
  });
  final String thread;
  final ChatMessage message;
  @override
  State<ChatAttachment> createState() => _ChatAttachmentState();
}

class _ChatAttachmentState extends State<ChatAttachment>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  late Future<Uri> link = _link();
  Future<Uri> _link() => context.read<ConversationCubit>().mediaLink(
    widget.thread,
    widget.message.id,
  );
  void retry() => setState(() => link = _link());

  @override
  void didUpdateWidget(covariant ChatAttachment oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.thread != widget.thread ||
        oldWidget.message.id != widget.message.id ||
        oldWidget.message.mediaName != widget.message.mediaName) {
      link = _link();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (widget.message.isVideo) {
      return TextButton.icon(
        icon: const Icon(Icons.play_circle_fill),
        label: Text(AppLocalizations.of(context)!.chatWatchVideo),
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => _VideoViewer(link: _link),
        ),
      );
    }
    // Ảnh giữ đúng tỉ lệ gốc, chỉ thu lại khi vượt khung (không cắt thành ô cố định)
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: chatImageMaxWidth,
          maxHeight: chatImageMaxHeight,
        ),
        child: FutureBuilder<Uri>(
          future: link,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _ImagePlaceholder(
                child: IconButton(
                  tooltip: AppLocalizations.of(context)!.chatReloadFile,
                  onPressed: retry,
                  icon: const Icon(Icons.refresh),
                ),
              );
            }
            final uri = snapshot.data;
            if (uri == null) {
              return const _ImagePlaceholder();
            }
            return InkWell(
              onTap: () => showDialog<void>(
                context: context,
                builder: (ctx) => Dialog.fullscreen(
                  child: Stack(
                    children: [
                      Center(
                        child: InteractiveViewer(
                          maxScale: 5,
                          child: Image.network(uri.toString()),
                        ),
                      ),
                      SafeArea(
                        child: CloseButton(onPressed: () => Navigator.pop(ctx)),
                      ),
                    ],
                  ),
                ),
              ),
              child: Image.network(
                uri.toString(),
                key: const ValueKey('chat-image'),
                gaplessPlayback: true,
                fit: BoxFit.contain,
                frameBuilder: (_, child, frame, synchronous) =>
                    synchronous || frame != null
                    ? child
                    : const _ImagePlaceholder(),
                errorBuilder: (_, e, s) => _ImagePlaceholder(
                  child: IconButton(
                    tooltip: AppLocalizations.of(context)!.chatReloadImage,
                    onPressed: retry,
                    icon: const Icon(Icons.refresh),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Khung tối đa của ảnh trong bong bóng chat (bong bóng rộng tối đa 285)
const double chatImageMaxWidth = 240, chatImageMaxHeight = 320;

/// Ô xám giữ chỗ (4:3) khi ảnh đang tải hoặc lỗi, để dòng chat không nhảy
class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({this.child});
  final Widget? child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: chatImageMaxWidth,
    height: chatImageMaxWidth * 3 / 4,
    child: ColoredBox(
      color: AppColors.fill,
      child: Center(
        child:
            child ??
            const Icon(Icons.image_outlined, color: AppColors.textSecondary),
      ),
    ),
  );
}

class _VideoViewer extends StatefulWidget {
  const _VideoViewer({required this.link});
  final Future<Uri> Function() link;
  @override
  State<_VideoViewer> createState() => _VideoViewerState();
}

class _VideoViewerState extends State<_VideoViewer> {
  VideoPlayerController? player;
  Uri? url;
  late final ready = initialize();
  Future<void> initialize() async {
    url = await widget.link();
    if (!mounted) return;
    final controller = VideoPlayerController.networkUrl(url!);
    player = controller;
    await controller.initialize();
    if (mounted) await controller.play();
  }

  @override
  void dispose() {
    player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Dialog.fullscreen(
    child: Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.chatVideoTitle),
        leading: const CloseButton(),
      ),
      body: Center(
        child: FutureBuilder<void>(
          future: ready,
          builder: (context, snap) {
            if (snap.hasError) {
              return TextButton.icon(
                icon: const Icon(Icons.open_in_new),
                label: Text(AppLocalizations.of(context)!.chatOpenInPlayer),
                onPressed: url == null
                    ? null
                    : () async {
                        if (!await launchUrl(url!) && context.mounted) {
                          TSnackBarHelper.showError(
                            context,
                            message: AppLocalizations.of(
                              context,
                            )!.chatVideoOpenFailed,
                          );
                        }
                      },
              );
            }
            if (snap.connectionState != ConnectionState.done) {
              return const CircularProgressIndicator();
            }
            final controller = player!;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: AspectRatio(
                    aspectRatio: controller.value.aspectRatio,
                    child: VideoPlayer(controller),
                  ),
                ),
                VideoProgressIndicator(controller, allowScrubbing: true),
                ValueListenableBuilder<VideoPlayerValue>(
                  valueListenable: controller,
                  builder: (_, value, child) => IconButton(
                    tooltip: value.isPlaying
                        ? AppLocalizations.of(context)!.chatVideoPause
                        : AppLocalizations.of(context)!.chatVideoPlay,
                    icon: Icon(
                      value.isPlaying ? Icons.pause : Icons.play_arrow,
                    ),
                    onPressed: value.isPlaying
                        ? controller.pause
                        : controller.play,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}
