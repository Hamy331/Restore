import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_dimesions.dart';
import 'package:restore/features/account/views/account/account_desktop_shell.dart';
import 'package:restore/features/ai/bloc/ai_assistant_cubit.dart';
import 'package:restore/features/ai/services/ai_features.dart';
import 'package:restore/features/auth/bloc/auth/auth_context.dart';
import 'package:restore/features/chat/repositories/chat_repository.dart';
import 'package:restore/features/chat/views/messages/live_messages_view.dart';
import 'package:restore/features/partners/utils/seller_session.dart';
import 'package:restore/features/plans/utils/plan_session.dart';
import 'package:restore/shared/widgets/desktop/desktop_footer.dart';
import 'package:restore/shared/widgets/desktop/desktop_header.dart';
import 'package:restore/shared/widgets/desktop/desktop_page_scroll.dart';

import '../bloc/shell_badges_cubit.dart';
import '../widgets/desktop_chat_controller.dart';
import '../widgets/desktop_chat_dock.dart';

/// Bố cục trang của một đường dẫn trên web desktop
enum DesktopPageKind {
  /// Trang đã có bố cục desktop riêng (tự căn giữa 1200px, có footer)
  wide,

  /// Nhóm Tài khoản: menu trái + nội dung phải
  account,

  /// Trang chưa có bố cục desktop: khối trắng ở giữa, cùng bề rộng 1200px
  /// với đầu trang và chân trang
  narrow,
}

DesktopPageKind desktopPageKindOf(String path, {String? userId}) {
  if (path == '/home' ||
      path == '/feeds' ||
      path == '/policies' ||
      path == '/partners' ||
      path.startsWith('/categories/') ||
      path.startsWith('/listings/')) {
    return DesktopPageKind.wide;
  }
  if (isAccountSectionPath(path, userId: userId)) {
    return DesktopPageKind.account;
  }
  return DesktopPageKind.narrow;
}

/// Khung chung cho mọi trang sau khi vào app (bọc navigator của router).
///
/// Điện thoại / máy tính bảng: trả nguyên [child], giao diện như cũ.
/// Desktop (≥ 1024px): header trên cùng, nội dung trang theo
/// [desktopPageKindOf], cửa sổ chat nổi + RoundStore AI ở góc phải dưới.
class DesktopFrame extends StatefulWidget {
  const DesktopFrame({
    super.key,
    required this.location,
    required this.child,
    this.listingSearchQuery,
    this.selectedConversationId,
    this.assistant,
  });

  final String location;
  final String? listingSearchQuery;
  final String? selectedConversationId;
  final Widget child;
  final AiAssistantCubit Function()? assistant;

  @override
  State<DesktopFrame> createState() => _DesktopFrameState();
}

class _DesktopFrameState extends State<DesktopFrame> {
  late final _repository = ApiChatRepository();
  late final _chat = DesktopChatController(
    assistantFactory: widget.assistant,
    chatRepository: _repository,
  );
  late final ShellBadgesCubit _badges;
  late final AppLifecycleListener _lifecycle;
  bool _desktop = false;
  bool _inboxUpdateScheduled = false;
  AppLifecycleState? _appState;
  String? _sellerUserId;
  final _sidebarGroups = ValueNotifier<Map<int, bool>>(const {});
  final _avatarMenuGroups = ValueNotifier<Map<int, bool>>(const {});

  @override
  void initState() {
    super.initState();
    // Gói thật và nhãn người bán của tài khoản cho menu nút giữa
    unawaited(PlanSession.refresh());
    _badges = ShellBadgesCubit(chatRepository: _repository)..refresh();
    _appState = WidgetsBinding.instance.lifecycleState;
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _appState = state;
        if (state == AppLifecycleState.resumed) {
          unawaited(SellerSession.refresh(_sellerUserId));
        }
        if (_appVisible) {
          _scheduleInboxUpdate();
        } else {
          _syncInbox();
        }
      },
    );
    _chat.addListener(_scheduleInboxUpdate);
  }

  bool get _appVisible => switch (_appState) {
    null || AppLifecycleState.resumed || AppLifecycleState.inactive => true,
    _ => false,
  };

  void _syncInbox() {
    final path = widget.location;
    final onMessagesPage = path == LiveMessagesView.path;
    final inMessages = onMessagesPage || path.startsWith('/messages/');
    final onLegacyConversation = inMessages && path.split('/').length == 3;
    final listVisible = onMessagesPage
        ? _desktop || widget.selectedConversationId == null
        : _desktop && (onLegacyConversation || (!inMessages && _chat.isOpen));
    _chat.updateInboxVisibility(
      context.currentUser?.id,
      visible: _appVisible && listVisible,
    );
  }

  // Navigation and the dock can both change in the same frame.
  void _scheduleInboxUpdate() {
    if (_inboxUpdateScheduled) return;
    _inboxUpdateScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _inboxUpdateScheduled = false;
      if (mounted) _syncInbox();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void didUpdateWidget(DesktopFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.location != widget.location &&
        (widget.location == '/partner' ||
            oldWidget.location == '/professional')) {
      unawaited(SellerSession.refresh(_sellerUserId));
    }
    if (oldWidget.location != widget.location &&
        widget.location.startsWith('/messages')) {
      // Đã sang trang Tin nhắn đầy đủ thì thu cửa sổ nổi lại
      _chat.close();
    }
  }

  bool _movingAssistant = false;

  /// Desktop không dùng trang RoundStore AI: mở cửa sổ AI nổi (kèm câu hỏi
  /// của link, VD "Hỏi AI về cửa hàng") rồi quay lại trang trước
  void _assistantInWindow(BuildContext context) {
    if (_movingAssistant) return;
    _movingAssistant = true;
    final router = GoRouter.of(context);
    final question =
        router.routeInformationProvider.value.uri.queryParameters['question'];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _movingAssistant = false;
      if (!mounted) return;
      _chat.openAssistant(question: question);
      if (router.canPop()) {
        router.pop();
      } else {
        router.go('/home');
      }
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _chat.removeListener(_scheduleInboxUpdate);
    _chat.dispose();
    _badges.close();
    _sidebarGroups.dispose();
    _avatarMenuGroups.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watchUser()?.id;
    if (_sellerUserId != userId) {
      _sellerUserId = userId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _sellerUserId == userId) {
          _sidebarGroups.value = const {};
          _avatarMenuGroups.value = const {};
          unawaited(SellerSession.refresh(userId));
        }
      });
    }
    return BlocProvider.value(
      value: _badges,
      child: DesktopChatScope(
        controller: _chat,
        child: LayoutBuilder(
          builder: (context, constraints) {
            _desktop = AppDimesions.isDesktopWidth(constraints.maxWidth);
            _scheduleInboxUpdate();
            if (!_desktop) return widget.child;
            final location = widget.location;
            if (location == '/ai-assistant') _assistantInWindow(context);
            final kind = desktopPageKindOf(location, userId: userId);
            final page = switch (kind) {
              DesktopPageKind.wide => widget.child,
              DesktopPageKind.account => AccountDesktopShell(
                location: location,
                expandedGroups: _sidebarGroups,
                child: widget.child,
              ),
              DesktopPageKind.narrow => _NarrowPage(child: widget.child),
            };
            // Chân trang cho mọi trang; trang đã tự có chân trang (DesktopPage)
            // và Tin nhắn (khung chat cao hết màn hình) thì không thêm
            // Còn lại: cả trang cuộn bằng một thanh cuộn như trang web
            final body = _hasOwnFooter(location)
                ? page
                : DesktopPageScroll(
                    grow: !_fitsScreen(location),
                    footer: const DesktopFooter(),
                    child: page,
                  );
            return Material(
              color: AppColors.background,
              child: Column(
                children: [
                  BlocBuilder<ShellBadgesCubit, int>(
                    builder: (context, unread) => DesktopHeader(
                      location: location,
                      accountGroups: _avatarMenuGroups,
                      listingSearchQuery: widget.listingSearchQuery,
                      unreadMessages: unread,
                      onMessagesTap: _chat.toggle,
                    ),
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned.fill(child: body),
                        if (!location.startsWith('/messages'))
                          ListenableBuilder(
                            // Dựng lại khi máy chủ bật / tắt AI
                            listenable: Listenable.merge([
                              _chat,
                              AiFeatures.flags,
                            ]),
                            builder: (context, _) =>
                                BlocBuilder<ShellBadgesCubit, int>(
                                  builder: (context, unread) => DesktopChatDock(
                                    controller: _chat,
                                    location: location,
                                    unread: unread,
                                  ),
                                ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Trang đã tự có chân trang ([DesktopPage]) hoặc cần cao hết màn hình
bool _hasOwnFooter(String path) =>
    path == '/home' ||
    path == '/feeds' ||
    path == '/policies' ||
    path.startsWith('/categories/') ||
    path.startsWith('/listings/') ||
    path == '/messages' ||
    path.startsWith('/messages/');

/// Trang cần cao đúng một màn hình: ô nhập của trợ lý AI, bản đồ Gần bạn,
/// Đối Tác RoundStore (thanh mục ghim trên danh sách cuộn riêng của trang)
bool _fitsScreen(String path) =>
    path == '/ai-assistant' ||
    path.startsWith('/nearby') ||
    path == '/partners';

/// Trang chưa có bố cục desktop riêng: khối trắng bo góc ở giữa, cùng bề
/// rộng 1200px và lề 24 như đầu trang / chân trang để các mép thẳng hàng;
/// khối cao theo nội dung trang, cả trang cuộn.
class _NarrowPage extends StatelessWidget {
  const _NarrowPage({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.background,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppDimesions.desktopContentWidth,
        ),
        child: Padding(
          // Lề 24 hai bên như đầu trang để mép nội dung thẳng hàng
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: DesktopGrowingPage(
            chrome: 40,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: child,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
