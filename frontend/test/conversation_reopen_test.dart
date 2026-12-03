import 'package:flutter_test/flutter_test.dart';
import 'package:restore/modules/chat/bloc/conversation/conversation_cubit.dart';
import 'package:restore/modules/chat/models/chat_models.dart';
import 'package:restore/modules/chat/repositories/chat_repository.dart';

class _Repository extends MockChatRepository {
  final afters = <int?>[];
  var rows = [
    for (var i = 1; i <= 3; i++)
      ChatMessage(
        id: 'm$i',
        senderId: 'seller',
        text: 'Message $i',
        sequence: i,
        createdAt: DateTime(2026, 12, 3, 1, i),
      ),
  ];

  @override
  Future<ChatConversation> getConversation(String id) async =>
      const ChatConversation(
        id: 'chat',
        otherUser: ChatPerson(id: 'seller', fullName: 'Camera Shop'),
        unreadCount: 0,
      );

  @override
  Future<List<ChatMessage>> getMessages(
    String id, {
    int? before,
    int? after,
  }) async {
    afters.add(after);
    return [
      for (final m in rows)
        if (after == null || m.sequence! > after) m,
    ];
  }
}

void main() {
  tearDown(ConversationCubit.forgetAll);

  test('reopening a conversation shows it at once and fetches only new '
      'messages', () async {
    final repository = _Repository();
    final first = ConversationCubit(repository, 'chat', remember: true);
    await first.load();
    await first.close();

    repository.rows = [
      ...repository.rows,
      ChatMessage(
        id: 'm4',
        senderId: 'seller',
        text: 'Message 4',
        sequence: 4,
        createdAt: DateTime(2026, 12, 3, 1, 4),
      ),
    ];
    final again = ConversationCubit(repository, 'chat', remember: true);
    addTearDown(again.close);
    expect(again.state.loading, isFalse);
    expect(again.state.messages.map((m) => m.id), ['m1', 'm2', 'm3']);

    await again.load();
    expect(repository.afters, [null, 3]);
    expect(again.state.messages.map((m) => m.id), ['m1', 'm2', 'm3', 'm4']);
  });

  test('a new account starts without the previous account messages', () async {
    final repository = _Repository();
    final first = ConversationCubit(repository, 'chat', remember: true);
    await first.load();
    await first.close();

    ConversationCubit.forgetAll();
    final again = ConversationCubit(repository, 'chat', remember: true);
    addTearDown(again.close);
    expect(again.state.loading, isTrue);
    expect(again.state.messages, isEmpty);
  });
}
