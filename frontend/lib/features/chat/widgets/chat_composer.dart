import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';

import '../models/chat_models.dart';
import 'chat_product_preview.dart';

/// Nội dung đính kèm chọn từ nút (+) của ô soạn tin
enum ChatAttachKind { media, address }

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
    required this.onClearAttachment,
    this.quoted,
    this.attachment,
  });

  final TextEditingController controller;
  final FocusNode focusNode;

  /// Chưa tải xong người nhận thì chưa cho gửi
  final bool enabled;
  final bool uploading;
  final ValueChanged<ChatAttachKind> onAttach;
  final VoidCallback onSend;
  final VoidCallback onClearQuote;
  final VoidCallback onClearAttachment;
  final ChatProduct? quoted;
  final XFile? attachment;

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
        if (attachment case final file?)
          ListTile(
            leading: const Icon(Icons.attachment),
            title: Text(
              file.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: IconButton(
              icon: const Icon(Icons.close),
              onPressed: uploading ? null : onClearAttachment,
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
