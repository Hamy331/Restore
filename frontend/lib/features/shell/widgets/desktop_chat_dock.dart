import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/constants/app_images.dart' show AppImages;
import 'package:restore/core/theme/app_header_palette.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/ai/bloc/ai_assistant_cubit.dart';
import 'package:restore/features/ai/services/ai_features.dart';
import 'package:restore/features/ai/views/ai_assistant_view.dart';
import 'package:restore/features/auth/bloc/auth/auth_context.dart';
import 'package:restore/features/auth/utils/auth_route_guard.dart';
import 'package:restore/features/chat/views/conversation/live_chat_conversation_view.dart';
import 'package:restore/features/chat/views/messages/live_messages_view.dart';
import 'package:restore/features/chat/widgets/desktop_conversation_list.dart';

import 'desktop_chat_controller.dart';

/// Cửa sổ nổi góc phải dưới (web desktop):
/// - Tab "Tin nhắn" dính mép dưới; mở ra cửa sổ chia đôi, trái là danh sách,
///   phải là cuộc trò chuyện đang chọn.
/// - Bong bóng RoundStore AI ở trên; bấm mở cửa sổ AI riêng (cạnh cửa sổ Tin
///   nhắn nếu đang mở), không gộp vào Tin nhắn.
class DesktopChatDock extends StatelessWidget {
  const DesktopChatDock({
    super.key,
    required this.controller,
    required this.location,
    required this.unread,
  });

  final DesktopChatController controller;
  final String location;
  final int unread;

  static const double windowWidth = 720;
  static const double windowHeight = 580;
  static const double assistantWidth = 400;

  DesktopChatController get _chat => controller;

  AiAssistantCubit _assistant() => _chat.assistantCubit();

  void _openMessages(BuildContext context) {
    if (!context.isSignedIn) {
      context.push(loginPath(from: location));
      return;
    }
    _chat.openList();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watchUser();
    // Máy chủ chưa bật AI hoặc tài khoản ADMIN: không có bong bóng và cửa sổ RoundStore AI
    final assistant = AiFeatures.assistantVisibleFor(user);
    final screen = MediaQuery.sizeOf(context).height;
    final messagesOpen = _chat.isOpen;
    final height = (screen - 140).clamp(360.0, DesktopChatDock.windowHeight);
    // Cửa sổ AI nằm trái cửa sổ Tin nhắn khi cả hai cùng mở, còn không thì
    // nằm trên tab "Tin nhắn"
    final aiRight = messagesOpen ? 24 + DesktopChatDock.windowWidth + 16 : 24.0;
    final aiBottom = messagesOpen ? 0.0 : 62.0;
    final aiHeight = (screen - 140 - aiBottom).clamp(
      320.0,
      DesktopChatDock.windowHeight,
    );
    final conversations = user == null ? null : _chat.inboxFor(user.id);
    return Positioned.fill(
      child: Stack(
        children: [
          if (messagesOpen)
            Positioned(
              right: 24,
              bottom: 0,
              width: DesktopChatDock.windowWidth,
              height: height,
              child: _Window(
                child: Column(
                  children: [
                    _WindowHeader(
                      unread: unread,
                      onExpand: () {
                        final id = _chat.conversationId;
                        _chat.close();
                        context.go(
                          LiveMessagesView.location(conversationId: id),
                        );
                      },
                      onClose: _chat.close,
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: 260,
                            child: conversations == null
                                ? const SizedBox.shrink()
                                : BlocProvider.value(
                                    value: conversations,
                                    child: DesktopConversationList(
                                      compact: true,
                                      selectedId: _chat.conversationId,
                                      onSelect: (chat) =>
                                          _chat.openConversation(chat.id),
                                    ),
                                  ),
                          ),
                          const VerticalDivider(
                            width: 1,
                            color: AppColors.border,
                          ),
                          Expanded(child: _pane()),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Positioned(
              right: 24,
              bottom: 0,
              child: _MessagesTab(
                unread: unread,
                onTap: () => _openMessages(context),
              ),
            ),
          if (assistant && _chat.isAssistantOpen)
            Positioned(
              right: aiRight,
              bottom: aiBottom,
              width: DesktopChatDock.assistantWidth,
              height: aiHeight,
              child: _Window(
                rounded: !messagesOpen,
                child: BlocProvider.value(
                  value: _assistant(),
                  child: AiAssistantView(
                    key: ValueKey(_chat.assistantAsks),
                    initialQuestion: _chat.assistantQuestion,
                    onClose: _chat.closeAssistant,
                  ),
                ),
              ),
            )
          else if (assistant)
            Positioned(
              right: aiRight,
              bottom: messagesOpen ? 16 : 62,
              child: _AiLauncher(onTap: _chat.openAssistant),
            ),
        ],
      ),
    );
  }

  Widget _pane() => switch (_chat.pane) {
    DesktopChatPane.conversation => LiveChatConversationView(
      key: ValueKey(_chat.conversationId),
      conversationId: _chat.conversationId!,
      onBack: _chat.clearSelection,
    ),
    DesktopChatPane.none => const _Welcome(),
  };
}

/// Khung cửa sổ nổi: nền trắng, bóng đổ, bo góc trên (bo cả bốn góc khi
/// [rounded], tức cửa sổ không dính mép dưới)
class _Window extends StatelessWidget {
  const _Window({required this.child, this.rounded = false});
  final Widget child;
  final bool rounded;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    elevation: 18,
    shadowColor: const Color(0x55291D0B),
    shape: RoundedRectangleBorder(
      borderRadius: rounded
          ? BorderRadius.circular(14)
          : const BorderRadius.vertical(top: Radius.circular(14)),
      side: const BorderSide(color: AppColors.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: child,
  );
}

class _WindowHeader extends StatelessWidget {
  const _WindowHeader({
    required this.unread,
    required this.onExpand,
    required this.onClose,
  });

  final int unread;
  final VoidCallback onExpand;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          const SizedBox(width: 16),
          Text(
            l10n.messagesTitle,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppHeaderPalette.desktopBar,
            ),
          ),
          if (unread > 0) ...[
            const SizedBox(width: 8),
            Text(
              l10n.chatDockUnread(unread),
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const Spacer(),
          IconButton(
            tooltip: l10n.chatDockOpenMessagesPage,
            onPressed: onExpand,
            icon: const Icon(AppIcons.expand, size: 18),
          ),
          IconButton(
            tooltip: l10n.chatDockMinimize,
            onPressed: onClose,
            icon: const Icon(AppIcons.chevronDown, size: 20),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final vi = Localizations.localeOf(context).languageCode == 'vi';
    return ColoredBox(
      color: AppColors.fill,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                  color: Color(0xFFEEF2FC),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  AppIcons.chat,
                  size: 44,
                  color: AppHeaderPalette.desktopBar,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                l10n.chatDockWelcome,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                vi
                    ? 'Chọn một cuộc trò chuyện để nhắn với người bán.'
                    : 'Pick a conversation to message a seller.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bong bóng RoundStore AI khi cửa sổ chat đang đóng
class _AiLauncher extends StatefulWidget {
  const _AiLauncher({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_AiLauncher> createState() => _AiLauncherState();
}

class _AiLauncherState extends State<_AiLauncher> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedOpacity(
              duration: const Duration(milliseconds: 150),
              opacity: _hover ? 1 : 0,
              child: Container(
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.textPrimary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  l10n.aiBubbleTooltip,
                  style: const TextStyle(color: Colors.white, fontSize: 12.5),
                ),
              ),
            ),
            AnimatedScale(
              duration: const Duration(milliseconds: 150),
              scale: _hover ? 1.06 : 1,
              child: Container(
                width: 60,
                height: 60,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: Color(0xFFDDE4F7), width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x47213A9D),
                      blurRadius: 24,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Image.asset(AppImages.uiIcons.ai),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tab "Tin nhắn" dính mép dưới khi cửa sổ chat đang đóng
class _MessagesTab extends StatelessWidget {
  const _MessagesTab({required this.unread, required this.onTap});
  final int unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Material(
      color: AppHeaderPalette.desktopBar,
      elevation: 8,
      shadowColor: const Color(0x66213A9D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        child: SizedBox(
          height: 48,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(AppIcons.chat, size: 20, color: Colors.white),
                const SizedBox(width: 8),
                Text(
                  l10n.messagesTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (unread > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    height: 20,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      unread > 99 ? '99+' : '$unread',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
