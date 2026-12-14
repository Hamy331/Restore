import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';

import '../models/chat_models.dart';
import 'chat_product_preview.dart';

/// Nội dung đính kèm chọn từ nút (+) của ô soạn tin
enum ChatAttachKind { media, address }

/// Số ảnh/video tối đa chờ gửi cùng lúc trong ô soạn tin
const int chatMaxAttachments = 10;

/// Ảnh/video đã chọn, chờ gửi. [clientId] giữ nguyên khi gửi lại để máy chủ
/// không tạo tin trùng.
class ChatDraftAttachment {
  ChatDraftAttachment({required this.file, required this.clientId})
    : isVideo =
          file.mimeType?.startsWith('video/') == true ||
          RegExp(
            r'\.(mp4|mov|webm|3gp|mkv)$',
            caseSensitive: false,
          ).hasMatch(file.name);

  final XFile file;
  final String clientId;
  final bool isVideo;
}

/// Ô soạn tin cuối hội thoại: sản phẩm đang trích dẫn, tệp đính kèm, nút (+),
/// ô nhập và nút gửi. Trạng thái do màn hội thoại giữ.
class ChatComposer extends StatelessWidget {
  const ChatComposer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.uploading,
    required this.onAttach,
    required this.onSend,
    required this.onClearQuote,
    required this.onRemoveAttachment,
    this.quoted,
    this.attachments = const [],
  });

  final TextEditingController controller;
  final FocusNode focusNode;

  /// Chưa tải xong người nhận thì chưa cho gửi
  final bool enabled;
  final bool uploading;
  final ValueChanged<ChatAttachKind> onAttach;
  final VoidCallback onSend;
  final VoidCallback onClearQuote;
  final ValueChanged<ChatDraftAttachment> onRemoveAttachment;
  final ChatProduct? quoted;
  final List<ChatDraftAttachment> attachments;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    const radius = BorderRadius.all(Radius.circular(8));
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (quoted case final product?)
          ListTile(
            title: ChatProductPreview(product: product, compact: true),
            trailing: IconButton(
              icon: const Icon(Icons.close),
              onPressed: onClearQuote,
            ),
          ),
        if (attachments.isNotEmpty)
          // Row (tối đa chatMaxAttachments ô) để bỏ một ô không làm các ô sau
          // mất ảnh đã đọc
          SingleChildScrollView(
            key: const ValueKey('chat-attachment-strip'),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: Row(
              children: [
                for (final item in attachments)
                  Padding(
                    key: ObjectKey(item),
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: _AttachmentThumb(
                      item: item,
                      onRemove: uploading
                          ? null
                          : () => onRemoveAttachment(item),
                    ),
                  ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
          child: Row(
            children: [
              PopupMenuButton<ChatAttachKind>(
                icon: const Icon(Icons.add_circle_outline),
                tooltip: l.chatAttach,
                enabled: !uploading && enabled,
                onSelected: onAttach,
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: ChatAttachKind.media,
                    enabled: attachments.length < chatMaxAttachments,
                    child: Text(l.chatAttachMedia),
                  ),
                  PopupMenuItem(
                    value: ChatAttachKind.address,
                    child: Text(l.chatSendAddress),
                  ),
                ],
              ),
              Expanded(
                child: TextField(
                  focusNode: focusNode,
                  controller: controller,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  decoration: InputDecoration(
                    hintText: l.chatInputHint,
                    fillColor: AppColors.surface,
                    enabledBorder: const OutlineInputBorder(
                      borderRadius: radius,
                      borderSide: BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderRadius: radius,
                      borderSide: BorderSide(color: AppColors.actionPrimary),
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: l.chatSendMessage,
                onPressed: uploading || !enabled ? null : onSend,
                icon: uploading
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(AppIcons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

const double _thumbSize = 80;

/// Ô xem trước bo góc của một ảnh/video chờ gửi, có nút × để bỏ
class _AttachmentThumb extends StatefulWidget {
  const _AttachmentThumb({required this.item, this.onRemove});
  final ChatDraftAttachment item;
  final VoidCallback? onRemove;

  @override
  State<_AttachmentThumb> createState() => _AttachmentThumbState();
}

class _AttachmentThumbState extends State<_AttachmentThumb> {
  /// Ảnh đọc bằng bytes để chạy như nhau trên Android, iOS và web; video chỉ
  /// cần dung lượng nên không đọc cả tệp
  late final Future<Uint8List>? _bytes = widget.item.isVideo
      ? null
      : widget.item.file.readAsBytes();
  late final Future<int>? _videoSize = widget.item.isVideo
      ? widget.item.file.length()
      : null;

  @override
  Widget build(BuildContext context) {
    final cacheWidth = (_thumbSize * MediaQuery.devicePixelRatioOf(context))
        .round();
    return SizedBox.square(
      dimension: _thumbSize,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: _videoSize != null
                ? FutureBuilder<int>(
                    future: _videoSize,
                    builder: (_, snapshot) => _VideoTile(size: snapshot.data),
                  )
                : FutureBuilder<Uint8List>(
                    future: _bytes,
                    builder: (context, snapshot) {
                      final bytes = snapshot.data;
                      if (bytes == null) {
                        return _ThumbPlaceholder(broken: snapshot.hasError);
                      }
                      return Image.memory(
                        bytes,
                        key: const ValueKey('chat-attachment-image'),
                        fit: BoxFit.cover,
                        cacheWidth: cacheWidth,
                        gaplessPlayback: true,
                        errorBuilder: (_, _, _) =>
                            const _ThumbPlaceholder(broken: true),
                      );
                    },
                  ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: Material(
              color: Colors.black54,
              shape: const CircleBorder(),
              child: InkWell(
                key: const ValueKey('chat-attachment-remove'),
                customBorder: const CircleBorder(),
                onTap: widget.onRemove,
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Icon(
                    Icons.close,
                    size: 16,
                    color: widget.onRemove == null
                        ? Colors.white54
                        : Colors.white,
                    semanticLabel: MaterialLocalizations.of(
                      context,
                    ).deleteButtonTooltip,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThumbPlaceholder extends StatelessWidget {
  const _ThumbPlaceholder({this.broken = false});
  final bool broken;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.fill,
    child: broken
        ? const Icon(
            Icons.broken_image_outlined,
            color: AppColors.textSecondary,
          )
        : null,
  );
}

/// Ô tối có biểu tượng phát và dung lượng cho video chờ gửi
class _VideoTile extends StatelessWidget {
  const _VideoTile({this.size});
  final int? size;

  @override
  Widget build(BuildContext context) {
    final bytes = size;
    return ColoredBox(
      color: const Color(0xFF1F2937),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Center(
            child: Icon(Icons.play_circle_fill, color: Colors.white, size: 30),
          ),
          if (bytes != null)
            Positioned(
              left: 6,
              bottom: 4,
              child: Text(
                bytes >= 1024 * 1024
                    ? '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB'
                    : '${(bytes / 1024).ceil()} KB',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
