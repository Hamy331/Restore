import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:restore/features/ai/bloc/ai_assistant_cubit.dart';
import 'package:restore/features/chat/bloc/conversation/conversation_cubit.dart';
import 'package:restore/features/chat/bloc/conversations/conversations_cubit.dart';
import 'package:restore/features/chat/repositories/chat_repository.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';

/// Cửa sổ chat nổi ở góc phải dưới trên web desktop.
enum DesktopChatPane { none, conversation }

/// Trạng thái cửa sổ nổi góc phải dưới: cửa sổ Tin nhắn (đóng / mở, đang
/// xem cuộc trò chuyện nào) và cửa sổ RoundStore AI riêng.
class DesktopChatController extends ChangeNotifier {
  DesktopChatController({this.assistantFactory, this.chatRepository});

  /// Cubit RoundStore AI dùng chung với trang /ai-assistant (giữ hội thoại)
  final AiAssistantCubit Function()? assistantFactory;
  AiAssistantCubit? _ownAssistant;
  final ChatRepository? chatRepository;
  ConversationsCubit? _inbox;
  String? _inboxOwner;

  ConversationsCubit inboxFor(String userId) {
    clearInboxUnless(userId);
    _inboxOwner = userId;
    return _inbox ??= ConversationsCubit(chatRepository ?? ApiChatRepository());
  }

  void clearInboxUnless(String? userId) {
    if (_inboxOwner == userId) return;
    ConversationCubit.forgetAll();
    final inbox = _inbox;
    _inbox = null;
    _inboxOwner = null;
    if (inbox != null) unawaited(inbox.close());
  }

  void invalidateInbox() => _inbox?.invalidate();

  void updateInboxVisibility(String? userId, {required bool visible}) {
    clearInboxUnless(userId);
    if (userId != null && visible) {
      inboxFor(userId).start();
    } else if (_inbox case final inbox?) {
      unawaited(inbox.pause());
    }
  }

  AiAssistantCubit assistantCubit() =>
      assistantFactory?.call() ?? (_ownAssistant ??= AiAssistantCubit());

  @override
  void dispose() {
    clearInboxUnless(null);
    _ownAssistant?.close();
    super.dispose();
  }

  bool _open = false;
  DesktopChatPane _pane = DesktopChatPane.none;
  String? _conversationId;

  bool get isOpen => _open;
  DesktopChatPane get pane => _pane;
  String? get conversationId => _conversationId;

  void openList() {
    _open = true;
    notifyListeners();
  }

  void openConversation(String id) {
    _open = true;
    _pane = DesktopChatPane.conversation;
    _conversationId = id;
    notifyListeners();
  }

  bool _assistantOpen = false;
  String? _assistantQuestion;
  int _assistantAsks = 0;

  /// Cửa sổ RoundStore AI riêng, tách khỏi cửa sổ Tin nhắn
  bool get isAssistantOpen => _assistantOpen;

  /// Câu hỏi điền sẵn vào ô nhập (VD "Hỏi AI về cửa hàng" ở Thống kê)
  String? get assistantQuestion => _assistantQuestion;

  /// Tăng mỗi lần có câu hỏi mới để ô nhập điền lại
  int get assistantAsks => _assistantAsks;

  void openAssistant({String? question}) {
    _assistantOpen = true;
    if (question != null && question.isNotEmpty) {
      _assistantQuestion = question;
      _assistantAsks++;
    }
    notifyListeners();
  }

  void closeAssistant() {
    if (!_assistantOpen) return;
    _assistantOpen = false;
    notifyListeners();
  }

  /// Quay về danh sách (bỏ chọn cuộc trò chuyện)
  void clearSelection() {
    _pane = DesktopChatPane.none;
    _conversationId = null;
    notifyListeners();
  }

  void toggle() {
    _open = !_open;
    notifyListeners();
  }

  void close() {
    if (!_open) return;
    _open = false;
    notifyListeners();
  }
}

/// Đưa [DesktopChatController] xuống cây widget của khung desktop
class DesktopChatScope extends InheritedNotifier<DesktopChatController> {
  const DesktopChatScope({
    super.key,
    required DesktopChatController controller,
    required super.child,
  }) : super(notifier: controller);

  static DesktopChatController? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<DesktopChatScope>()?.notifier;
}

/// Trên desktop mở cuộc trò chuyện [conversationId] (hoặc RoundStore AI khi
/// [assistant]) trong cửa sổ chat nổi thay vì chuyển trang. Trả về false
/// khi đang ở bố cục điện thoại / máy tính bảng để nơi gọi tự chuyển trang.
bool openDesktopChat(
  BuildContext context, {
  String? conversationId,
  bool assistant = false,
  String? question,
}) {
  if (!isDesktopLayout(context)) return false;
  final chat = DesktopChatScope.maybeOf(context);
  if (chat == null) return false;
  if (assistant) {
    chat.openAssistant(question: question);
  } else if (conversationId != null) {
    chat.openConversation(conversationId);
  } else {
    chat.openList();
  }
  return true;
}
