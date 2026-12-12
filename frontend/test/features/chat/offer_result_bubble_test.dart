import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../support/fake_chat_repository.dart';
import 'package:restore/core/theme/theme.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/chat/bloc/conversation/conversation_cubit.dart';
import 'package:restore/features/chat/models/chat_models.dart';
import 'package:restore/features/chat/views/conversation/live_chat_conversation_mobile_view.dart';

const _listing = {
  'id': 'camera',
  'title': 'Test camera',
  'image': null,
  'price': '1000000',
};

Map<String, dynamic> _message(String id, String text, [Map? result]) => {
  'id': id,
  'senderId': 'seller',
  'text': text,
  'createdAt': '2026-11-19T05:00:00.000Z',
  'listingPreview': {..._listing, 'offerResult': ?result},
};

class _ResultRepository extends FakeChatRepository {
  _ResultRepository(this.messages);
  final List<ChatMessage> messages;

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
  }) async => messages;
}

void main() {
  test('reads offer results from server data and older plain text', () {
    final accepted = ChatMessage.fromJson(
      _message('a', 'Đã chấp nhận đề nghị 900.000 đ', {
        'offerId': 'offer1',
        'status': 'ACCEPTED',
        'amount': '900000',
        'reviewDeadline': '2026-12-19T05:00:00.000Z',
      }),
    );
    expect(accepted.offerResult!.accepted, isTrue);
    expect(accepted.offerResult!.amount, 900000);
    expect(accepted.offerResult!.reviewDeadline, isNotNull);
    expect(accepted.offerAmount, isNull);

    ChatOfferResult? legacy(String text) =>
        ChatMessage.fromJson(_message('x', text)).offerResult;
    expect(legacy('Đã từ chối đề nghị 450.000 đ')!.rejected, isTrue);
    expect(legacy('Đã thu hồi đề nghị 450.000 đ')!.status, 'CANCELLED');
    expect(legacy('Đã hủy đề nghị 450.000 đ')!.status, 'CANCELLED');
    expect(
      legacy('Đã chấp nhận đề nghị 16.000.000 đ.')!.reviewDeadline,
      isNotNull,
    );
    expect(legacy('Xin chào'), isNull);
  });

  testWidgets('offer result shows as the sender bubble without the listing', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 850);
    addTearDown(tester.view.reset);
    final cubit = ConversationCubit(
      _ResultRepository([
        ChatMessage.fromJson(
          _message('a', 'Đã chấp nhận đề nghị 900.000 đ', {
            'offerId': 'offer1',
            'status': 'ACCEPTED',
            'amount': '900000',
            'reviewDeadline': '2026-12-19T05:00:00.000Z',
          }),
        ),
      ]),
      'chat',
    );
    addTearDown(cubit.close);
    await cubit.load();
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const LiveChatConversationMobileView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final bubble = find.byKey(const ValueKey('offer-result-ACCEPTED'));
    expect(bubble, findsOneWidget);
    expect(find.text('Đã chấp nhận đề nghị'), findsOneWidget);
    expect(
      find.text('Hai bên có thể đánh giá nhau đến 19/12/2026'),
      findsOneWidget,
    );
    expect(find.textContaining('900.000'), findsNothing);
    // Người bán gửi nên bong bóng nằm bên trái
    expect(tester.getTopLeft(bubble).dx, lessThan(100));
  });

  testWidgets('short text starts at the left edge of its bubble', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 850);
    addTearDown(tester.view.reset);
    final cubit = ConversationCubit(
      _ResultRepository([
        ChatMessage(
          id: 'hi',
          senderId: 'seller',
          text: 'hi',
          createdAt: DateTime(2026, 11, 19, 1, 44),
        ),
      ]),
      'chat',
    );
    addTearDown(cubit.close);
    await cubit.load();
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const LiveChatConversationMobileView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final text = tester.getRect(find.text('hi'));
    final time = tester.getRect(find.text('01:44'));
    // Chữ ngắn hơn dòng giờ nhưng vẫn bắt đầu từ mép trái bong bóng
    expect(text.width, lessThan(time.width));
    expect(text.left, time.left);
  });
}
