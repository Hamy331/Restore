import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/ai/bloc/ai_assistant_cubit.dart';
import 'package:restore/features/ai/models/assistant_reply.dart';
import 'package:restore/features/ai/repositories/assistant_repository.dart';
import 'package:restore/features/ai/views/ai_assistant_view.dart';

class FakeAssistantRepository extends AssistantRepository {
  FakeAssistantRepository() : super(dio: Dio());
  final calls = <List<String>>[];
  Completer<AssistantReply>? pending;
  bool fail = false;
  bool longHistory = false;
  @override
  Future<List<AssistantTurn>> history(String id) async {
    if (longHistory) {
      return [
        for (var i = 1; i <= 30; i++)
          AssistantTurn(
            id: 'turn-$i',
            input: 'Câu hỏi $i',
            reply: AssistantReply(text: 'Trả lời $i. ' * (i % 7 + 1)),
          ),
      ];
    }
    return const [
      AssistantTurn(
        id: 'previous',
        input: 'Tìm bàn',
        reply: AssistantReply(text: 'Có một tin phù hợp.'),
      ),
    ];
  }

  void Function(Map<String, dynamic>)? events;
  @override
  Future<AssistantReply> sendMessage(
    String conversationId,
    String requestId,
    String message, {
    required void Function(Map<String, dynamic>) onEvent,
    CancelToken? cancelToken,
  }) async {
    events = onEvent;
    calls.add([conversationId, requestId, message]);
    if (fail) throw StateError('offline');
    return pending?.future ??
        Future.value(const AssistantReply(text: 'Kết quả từ API'));
  }

  @override
  Future<void> remove(String conversationId) async {}
}

void main() {
  testWidgets(
    'Shop question is prefilled without sending a request automatically',
    (tester) async {
      final repository = FakeAssistantRepository();
      final cubit = AiAssistantCubit(repository: repository);
      addTearDown(cubit.close);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider.value(
            value: cubit,
            child: const AiAssistantView(
              initialQuestion: 'Hỏi về Shop của tôi',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'Hỏi về Shop của tôi',
      );
      expect(repository.calls, isEmpty);
    },
  );
  testWidgets('Enter sends the question and keeps the input focused', (
    tester,
  ) async {
    final repository = FakeAssistantRepository();
    final cubit = AiAssistantCubit(repository: repository);
    addTearDown(cubit.close);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider.value(value: cubit, child: const AiAssistantView()),
      ),
    );
    await tester.pumpAndSettle();
    final input = tester.widget<TextField>(find.byType(TextField));

    // Shift + Enter để xuống dòng, không gửi
    await tester.enterText(find.byType(TextField), 'Tìm iPhone');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(repository.calls, isEmpty);

    repository.pending = Completer<AssistantReply>();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(repository.calls.single.last, 'Tìm iPhone');
    expect(input.controller!.text, isEmpty);
    expect(input.focusNode!.hasFocus, isTrue);

    // Đang chờ trả lời: gõ tiếp được, Enter chưa gửi và không mất chữ
    await tester.enterText(find.byType(TextField), 'Còn máy khác không?');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(repository.calls, hasLength(1));
    expect(input.controller!.text, 'Còn máy khác không?');

    repository.pending!.complete(const AssistantReply(text: 'Có 1 tin'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.numpadEnter);
    await tester.pumpAndSettle();
    expect(repository.calls.last.last, 'Còn máy khác không?');
  });

  testWidgets('an old chat opens at the newest message', (tester) async {
    final repository = FakeAssistantRepository()..longHistory = true;
    final cubit = AiAssistantCubit(repository: repository);
    addTearDown(cubit.close);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider.value(value: cubit, child: const AiAssistantView()),
      ),
    );
    await cubit.openConversation('old');
    await tester.pumpAndSettle();
    ScrollPosition position() => tester
        .widgetList<ListView>(find.byType(ListView))
        .firstWhere((list) => list.scrollDirection == Axis.vertical)
        .controller!
        .position;
    expect(position().extentAfter, 0);
    expect(find.text('Câu hỏi 30').hitTestable(), findsOneWidget);
    expect(find.byIcon(Icons.arrow_downward), findsNothing);

    // Đang đọc ở trên mà gửi câu mới thì về cuối để thấy câu vừa gửi
    position().jumpTo(0);
    await tester.pumpAndSettle();
    expect(find.text('Câu hỏi 1').hitTestable(), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Câu mới nhất');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Câu mới nhất').hitTestable(), findsOneWidget);
    expect(position().extentAfter, 0);
  });

  test('suggestions are optional in old API replies', () {
    expect(
      AssistantReply.fromJson({
        'text': 'OK',
        'listings': [],
        'sources': [],
      }).suggestions,
      isEmpty,
    );
    expect(
      AssistantReply.fromJson({
        'text': 'Chọn',
        'listings': [],
        'sources': [],
        'suggestions': ['Tìm sản phẩm'],
      }).suggestions,
      ['Tìm sản phẩm'],
    );
  });

  testWidgets(
    'search results show product cards with price, condition, specs and a related section',
    (tester) async {
      final repository = FakeAssistantRepository();
      final cubit = AiAssistantCubit(repository: repository);
      addTearDown(cubit.close);
      repository.pending = Completer<AssistantReply>()
        ..complete(
          const AssistantReply(
            text: 'Mình tìm được 1 tin iPhone dưới 10 triệu đang bán:',
            listings: [
              ListingCard(
                id: 'a',
                title: 'iPhone 13 Pro',
                price: '8500000',
                areaLabel: 'Quận 1, TP.HCM',
                condition: 'LIKE_NEW',
                highlights: ['Dung lượng: 128 GB'],
                match: 'exact',
              ),
              // Thẻ từ lịch sử cũ: không có ảnh, tình trạng, thông số
              ListingCard(
                id: 'b',
                title: 'Samsung A54',
                price: '5000000',
                match: 'related',
              ),
            ],
          ),
        );
      await cubit.submitted('iphone dưới 10 triệu');
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider.value(
            value: cubit,
            child: const AiAssistantView(),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('iPhone 13 Pro'), findsOneWidget);
      expect(find.textContaining('8.500.000'), findsOneWidget);
      expect(find.textContaining('Như mới'), findsOneWidget);
      expect(find.text('Dung lượng: 128 GB'), findsOneWidget);
      expect(find.text('Quận 1, TP.HCM'), findsOneWidget);
      expect(find.text('Cùng loại, bạn có thể tham khảo'), findsOneWidget);
      expect(find.text('Samsung A54'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    },
  );

  testWidgets(
    'latest quick choices submit through the normal conversation and disable while busy',
    (tester) async {
      final repository = FakeAssistantRepository();
      final cubit = AiAssistantCubit(repository: repository);
      repository.pending = Completer<AssistantReply>();
      final send = cubit.submitted('asdfgh');
      repository.pending!.complete(
        const AssistantReply(
          text: 'Bạn chọn nhé',
          suggestions: ['Tìm sản phẩm', 'Bắt đầu lại'],
        ),
      );
      await send;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider.value(
            value: cubit,
            child: const AiAssistantView(),
          ),
        ),
      );
      expect(find.byType(ActionChip), findsNWidgets(2));
      repository.pending = Completer<AssistantReply>();
      await tester.tap(find.widgetWithText(ActionChip, 'Tìm sản phẩm'));
      await tester.pump();
      expect(repository.calls.last.last, 'Tìm sản phẩm');
      expect(repository.calls.last.first, repository.calls.first.first);
      expect(find.byType(ActionChip), findsNothing);
      repository.pending!.complete(
        const AssistantReply(text: 'Bạn muốn tìm gì?'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ActionChip), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await cubit.close();
    },
  );

  test('opening history restores turns and follow-up destination', () async {
    final repository = FakeAssistantRepository();
    final cubit = AiAssistantCubit(repository: repository);
    await cubit.openConversation('older-chat');
    expect(cubit.state.turns.single.input, 'Tìm bàn');
    await cubit.submitted('Giá bao nhiêu?');
    expect(repository.calls.single.first, 'older-chat');
    await cubit.close();
  });
  test(
    'stream progress shows the current stage and clears on failure before retry',
    () async {
      final repository = FakeAssistantRepository()
        ..pending = Completer<AssistantReply>();
      final cubit = AiAssistantCubit(repository: repository);
      final send = cubit.submitted('Tìm sản phẩm');
      repository.events!({'type': 'status', 'stage': 'searching_listings'});
      expect(cubit.state.stage, 'searching_listings');
      expect(cubit.state.turns.last.reply, isNull);
      repository.pending!.completeError(
        const AssistantStreamException('Bị ngắt'),
      );
      await send;
      expect(cubit.state.stage, isNull);
      expect(cubit.state.error, 'Bị ngắt');
      expect(cubit.state.canRetry, isTrue);
      await cubit.close();
    },
  );
  test(
    'failed send retries same request id and follow-up keeps conversation',
    () async {
      final repository = FakeAssistantRepository()..fail = true;
      final cubit = AiAssistantCubit(repository: repository);
      await cubit.submitted('Samsung dưới 5 triệu');
      expect(cubit.state.canRetry, isTrue);
      repository.fail = false;
      await cubit.retry();
      expect(repository.calls[0], repository.calls[1]);
      expect(cubit.state.turns.single.reply!.text, 'Kết quả từ API');
      await cubit.submitted('rẻ hơn chút');
      expect(repository.calls[2][0], repository.calls[0][0]);
      expect(repository.calls[2][1], isNot(repository.calls[0][1]));
      await cubit.close();
    },
  );

  test(
    'in-flight sends are not duplicated and completion after close is safe',
    () async {
      final repository = FakeAssistantRepository()
        ..pending = Completer<AssistantReply>();
      final cubit = AiAssistantCubit(repository: repository);
      final first = cubit.submitted('Tìm laptop');
      await cubit.submitted('Tìm laptop');
      expect(repository.calls.length, 1);
      await cubit.close();
      repository.pending!.complete(const AssistantReply(text: 'Xong'));
      await first;
    },
  );

  test('new chat clears local history', () async {
    final repository = FakeAssistantRepository();
    final cubit = AiAssistantCubit(repository: repository);
    await cubit.submitted('Soạn nháp');
    final old = repository.calls.first.first;
    await cubit.startOver();
    expect(cubit.state.turns, isEmpty);
    await cubit.submitted('Xin chào');
    expect(repository.calls.last.first, isNot(old));
    await cubit.close();
  });

  testWidgets('assistant renders sources without draft actions', (
    tester,
  ) async {
    final repository = FakeAssistantRepository()
      ..pending = Completer<AssistantReply>();
    final cubit = AiAssistantCubit(repository: repository);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider.value(value: cubit, child: const AiAssistantView()),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Soạn tin điện thoại');
    await tester.tap(find.byTooltip('Gửi'));
    await tester.pump();
    expect(find.byKey(const ValueKey('ai-typing')), findsOneWidget);
    expect(find.text('Đang xử lý…'), findsNothing);
    repository.pending!.complete(
      const AssistantReply(
        text: 'Đây là bản nháp, chưa lưu.',
        sources: [
          KnowledgeSource(
            id: 'policy',
            title: 'Hạn mức',
            sections: [SourceSection(text: 'Nội dung thật')],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Đây là bản nháp, chưa lưu.'), findsOneWidget);
    expect(find.text('Theo tài liệu RoundStore'), findsOneWidget);
    expect(find.text('Hạn mức'), findsOneWidget);
    expect(find.text('Xác nhận lưu nháp'), findsNothing);
    expect(find.text('Xem lại bản nháp'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await cubit.close();
  });
}
