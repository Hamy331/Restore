import 'package:restore/features/chat/models/chat_models.dart';
import 'package:restore/features/chat/repositories/chat_repository.dart';

/// Một cuộc trò chuyện trong bộ nhớ cho test chat.
class FakeChatRepository implements ChatRepository {
  FakeChatRepository({this.latency = const Duration(milliseconds: 300)});

  final Duration latency;
  static const _selfId = 'mock-user';
  final _other = const ChatPerson(id: 'u1', fullName: 'Minh Anh');
  late final List<ChatMessage> _messages = [
    ChatMessage(
      id: 'm1',
      senderId: 'u1',
      text: 'Máy còn bảo hành không bạn?',
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
  ];

  ChatConversation get _conversation => ChatConversation(
    id: 'c1',
    otherUser: _other,
    unreadCount: 0,
    lastMessage: _messages.last,
  );

  @override
  Future<int> getUnreadCount() async {
    await Future<void>.delayed(latency);
    return 3;
  }

  @override
  Future<String> currentUserId() async => _selfId;

  @override
  Future<String> startConversation(String recipientId) async => 'c1';

  @override
  Future<List<ChatConversation>> listConversations() async => [_conversation];

  @override
  Future<ChatConversation> getConversation(String id) async => _conversation;

  @override
  Future<List<ChatMessage>> getMessages(
    String id, {
    int? before,
    int? after,
  }) async => before == null && after == null ? List.of(_messages) : [];

  @override
  Future<ChatMessage> sendMessage(
    String id,
    String clientId,
    String text, {
    String? listingId,
    int? offerPrice,
  }) async {
    final message = ChatMessage(
      id: clientId,
      senderId: _selfId,
      text: text,
      createdAt: DateTime.now(),
    );
    _messages.add(message);
    return message;
  }

  @override
  Future<void> markRead(String id, {int? through}) async {}

  @override
  Stream<ChatEvent> events() => const Stream.empty();
}
