import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../services/media_picker_service.dart';
import '../../../../../shared/widgets/app_local_image.dart';
import '../../../bloc/feeds/feeds_cubit.dart';
import '../../../models/feed_models.dart';
import '../../../services/feed_video_service.dart';
import '../../../widgets/feed_shared.dart';
import '../../../widgets/feed_professional_invitation.dart';

Future<void> showFeedComposer(BuildContext context, FeedsCubit cubit) async {
  await cubit.loadMe(refresh: true);
  if (!context.mounted) return;
  if (!(cubit.state.me?.canPost ?? false)) {
    await showModalBottomSheet<void>(
      context: context,
      builder: (_) => FeedProfessionalInvitation(
        onReturn: () => cubit.loadMe(refresh: true),
      ),
    );
    return;
  }
  await Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => _Composer(cubit: cubit),
    ),
  );
}

class _Composer extends StatefulWidget {
  const _Composer({required this.cubit});
  final FeedsCubit cubit;
  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  final text = TextEditingController();

  /// Ảnh / video đã chọn theo thứ tự hiển thị (tải lên khi bấm Đăng), tối đa
  /// [FeedPost.maxMedia]
  final media = <FeedAttachment>[];
  bool picking = false, submitted = false;

  int get _room => FeedPost.maxMedia - media.length;

  /// Báo đã đủ số ảnh / video; true khi còn chỗ
  bool _hasRoom() {
    if (_room > 0) return true;
    feedNotice(
      context,
      AppLocalizations.of(context)!.feedMediaLimit(FeedPost.maxMedia),
    );
    return false;
  }

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  Future<void> pick(MediaSource source) async {
    if (!_hasRoom()) return;
    setState(() => picking = true);
    try {
      final images = await MediaPickerService().pickImages(
        source: source,
        limit: _room,
      );
      if (mounted && images.isNotEmpty) {
        setState(() {
          media.addAll(images.take(_room).map(FeedAttachment.image));
        });
      }
    } catch (_) {
      if (mounted) {
        feedNotice(context, AppLocalizations.of(context)!.feedPhotoError);
      }
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  Future<void> pickVideo() async {
    if (!_hasRoom()) return;
    setState(() => picking = true);
    try {
      final file = await FeedVideoService().pick();
      if (mounted && file != null) {
        setState(() => media.add(FeedAttachment.video(file)));
      }
    } catch (_) {
      if (mounted) {
        feedNotice(context, AppLocalizations.of(context)!.feedVideoPickError);
      }
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  Future<void> submit() async {
    final l = AppLocalizations.of(context)!;
    setState(() => submitted = true);
    final success = await widget.cubit.publish(
      text.text,
      attachments: List.of(media),
    );
    if (!mounted) return;
    if (success) {
      Navigator.pop(context);
    } else {
      setState(() => submitted = false);
      final limit = widget.cubit.state.me?.feedDailyLimit;
      feedNotice(context, switch (widget.cubit.publishError) {
        'FEED_DAILY_LIMIT' => l.feedDailyLimit(limit ?? 1),
        'VIDEO_TOO_LARGE' => l.feedVideoTooLarge,
        'VIDEO_TOO_LONG' => l.feedVideoTooLong,
        'INVALID_VIDEO' => l.feedVideoUploadError,
        'NETWORK' => l.feedVideoNetworkError,
        _ when text.text.trim().isEmpty && media.isEmpty => l.feedRequired,
        _ => l.feedPublishError,
      });
    }
  }

  bool get dirty => text.text.trim().isNotEmpty || media.isNotEmpty;

  Future<void> confirmDiscard() async {
    final l = AppLocalizations.of(context)!;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l.feedDiscardTitle),
        content: Text(l.feedDiscardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l.feedKeepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l.feedDiscard),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final small = Theme.of(context).textTheme.bodySmall;
    final canPost =
        !submitted &&
        !picking &&
        (text.text.trim().isNotEmpty || media.isNotEmpty);
    // Navigator.pop khi đăng thành công không đi qua PopScope; nút đóng và
    // nút back của hệ thống thì có, nên hỏi trước khi bỏ nội dung đã nhập.
    return PopScope(
      canPop: !dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !submitted) confirmDiscard();
      },
      child: _buildPage(context, l, small, canPost),
    );
  }

  Widget _buildPage(
    BuildContext context,
    AppLocalizations l,
    TextStyle? small,
    bool canPost,
  ) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
              child: Row(
                children: [
                  IconButton(
                    tooltip: l.cancel,
                    icon: const Icon(AppIcons.close, size: 22),
                    onPressed: () => Navigator.maybePop(context),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      l.feedNewPost,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 34),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onPressed: canPost ? submit : null,
                    child: Text(
                      l.feedPost,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  TextField(
                    controller: text,
                    autofocus: true,
                    maxLines: null,
                    minLines: 6,
                    maxLength: 2000,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      hintText: l.feedTextHint,
                      counterText: '',
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                  if (media.isNotEmpty)
                    _SelectedMedia(
                      media: media,
                      onRemove: (index) =>
                          setState(() => media.removeAt(index)),
                    ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 2, 4, 2),
              child: Row(
                children: [
                  IconButton(
                    tooltip: l.feedAddPhoto,
                    color: AppColors.textPrimary,
                    icon: const Icon(AppIcons.image),
                    onPressed: picking ? null : () => pick(MediaSource.gallery),
                  ),
                  IconButton(
                    tooltip: l.feedTakePhoto,
                    icon: const Icon(AppIcons.camera),
                    onPressed: picking ? null : () => pick(MediaSource.camera),
                  ),
                  IconButton(
                    tooltip: l.feedVideoAdd,
                    icon: const Icon(AppIcons.video),
                    onPressed: picking ? null : pickVideo,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Text(
                        l.feedCharCount(text.text.length),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: small,
                      ),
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

/// Ảnh / video đã chọn (chưa tải lên): hàng ô vuông cuộn ngang theo thứ tự
/// đăng, mỗi ô có nút bỏ; ô video ghi giới hạn thời lượng / dung lượng
class _SelectedMedia extends StatelessWidget {
  const _SelectedMedia({required this.media, required this.onRemove});
  final List<FeedAttachment> media;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final small = Theme.of(context).textTheme.bodySmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 112,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: media.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, index) {
              final item = media[index];
              return SizedBox(
                key: ValueKey('composer-media-$index'),
                width: 112,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: item.isVideo
                          ? const ColoredBox(
                              color: Colors.black87,
                              child: Icon(
                                Icons.play_circle_outline,
                                color: Colors.white,
                                size: 40,
                              ),
                            )
                          : AppLocalImage(
                              path: item.path,
                              width: 112,
                              height: 112,
                              cacheWidth: 240,
                            ),
                    ),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: IconButton.filledTonal(
                        tooltip: item.isVideo
                            ? l.feedVideoRemove
                            : l.feedRemovePhoto,
                        iconSize: 16,
                        constraints: const BoxConstraints(
                          minWidth: 30,
                          minHeight: 30,
                        ),
                        padding: EdgeInsets.zero,
                        icon: const Icon(AppIcons.close),
                        onPressed: () => onRemove(index),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        if (media.any((item) => item.isVideo))
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(l.feedVideoLimits, style: small),
          ),
      ],
    );
  }
}
