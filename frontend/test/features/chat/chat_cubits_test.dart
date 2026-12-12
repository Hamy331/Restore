import 'package:fake_async/fake_async.dart';
import 'dart:async';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/features/chat/views/conversation/chat_info_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/chat/bloc/conversation/conversation_cubit.dart';
import 'package:restore/features/chat/bloc/conversations/conversations_cubit.dart';
import 'package:restore/features/chat/models/chat_models.dart';
import 'package:restore/features/chat/repositories/chat_repository.dart';
import 'package:restore/features/chat/views/conversation/live_chat_conversation_view.dart';
import 'package:restore/features/chat/widgets/chat_message_bubble.dart'
    show offerNote;
import 'package:restore/features/chat/widgets/chat_attachment.dart';
import 'package:restore/features/chat/widgets/trade_panel.dart';
import 'package:restore/features/chat/utils/chat_error_text.dart';
import 'package:restore/features/chat/widgets/chat_product_preview.dart';
import 'package:restore/core/constants/app_colors.dart';

void main() {
  testWidgets('accepted offer gives the buyer a pinned review action only', (
    tester,
  ) async {
    final repo = _FakeChatRepository();
    for (final status in ['AVAILABLE', 'SOLD']) {
      repo.trade = ChatTrade.fromJson({
        'title': 'Điện thoại',
        'stage': 'agreed',
        'seller': false,
        'contextId': 'product-context',
        'listingStatus': status,
        'product': {'id': 'p1', 'title': 'Điện thoại', 'price': 2000000},
        'agreement': {'price': 1800000, 'closed': false},
      });
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: LiveChatConversationView(
            key: ValueKey(status),
            conversationId: 'c1',
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(tester.element(find.byType(TradePanel)))!;
      expect(
        find.widgetWithText(FilledButton, l.tradeSellerReview),
        findsOneWidget,
      );
      expect(find.text('Giữ hàng'), findsNothing);
      expect(find.text('Bỏ giữ hàng'), findsNothing);
      expect(find.text(l.markAsSold), findsNothing);
      expect(find.byType(TradeReviewForm), findsNothing);
      expect(
        find.ancestor(
          of: find.byType(TradePanel),
          matching: find.byType(ListView),
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets(
    'buyer can withdraw inline even before the offer message is paged in',
    (tester) async {
      final repo = _FakeChatRepository();
      repo.trade = ChatTrade.fromJson({
        'title': 'Điện thoại',
        'stage': 'offer',
        'seller': false,
        'contextId': 'product-context',
        'product': {'id': 'p1', 'title': 'Điện thoại', 'price': 2000000},
        'offer': {'id': 'older-offer', 'amount': 1800000, 'status': 'PENDING'},
      });
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: LiveChatConversationView(
            conversationId: 'c1',
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(tester.element(find.byType(TradePanel)))!;
      expect(find.widgetWithText(TextButton, l.offerWithdraw), findsOneWidget);
      expect(find.text(l.offerAccept), findsNothing);
      expect(
        find.ancestor(
          of: find.byType(TradePanel),
          matching: find.byType(ListView),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('accepting a fixed-price buy request explains what happens', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repo = _FakeChatRepository();
    const product = {'id': 'p1', 'title': 'Điện thoại', 'price': 2000000};
    repo.trade = ChatTrade.fromJson({
      'title': 'Điện thoại',
      'stage': 'offer',
      'seller': true,
      'fixedPrice': true,
      'contextId': 'product-context',
      'listingStatus': 'AVAILABLE',
      'product': product,
      'offer': {'id': 'offer-buy', 'amount': 2000000, 'status': 'PENDING'},
    });
    repo.messages.add(
      ChatMessage.fromJson({
        'id': 'offer-buy',
        'senderId': 'buyer',
        'text': 'Tôi muốn mua',
        'createdAt': '2026-11-20T08:00:00Z',
        'listingPreview': {
          ...product,
          'offerId': 'offer-buy',
          'offerPrice': 2000000,
        },
      }),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: LiveChatConversationView(conversationId: 'c1', repository: repo),
      ),
    );
    await tester.pumpAndSettle();
    final l = AppLocalizations.of(tester.element(find.byType(TradePanel)))!;
    await tester.tap(find.widgetWithText(FilledButton, l.offerAccept).first);
    await tester.pumpAndSettle();
    final dialog = find.byType(AlertDialog);
    expect(
      find.descendant(of: dialog, matching: find.textContaining('2.000.000')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text(l.offerAcceptBody)),
      findsOneWidget,
    );
  });

  testWidgets('seller accepts from the offer card inside the message list', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repo = _FakeChatRepository();
    const product = {'id': 'p1', 'title': 'Điện thoại', 'price': 2000000};
    final pending = {
      'title': 'Điện thoại',
      'stage': 'offer',
      'seller': true,
      'contextId': 'product-context',
      'listingStatus': 'AVAILABLE',
      'product': product,
      'offer': {'id': 'offer-new', 'amount': 1800000, 'status': 'PENDING'},
    };
    repo.trade = ChatTrade.fromJson(pending);
    for (final id in ['offer-old', 'offer-new']) {
      repo.messages.add(
        ChatMessage.fromJson({
          'id': id,
          'senderId': 'buyer',
          'text': 'Your offer: 1,800,000 đ\nĐể cho mình giá này nhé sốp!',
          'createdAt': '2026-11-20T08:00:00Z',
          'listingPreview': {...product, 'offerId': id, 'offerPrice': 1800000},
        }),
      );
    }
    final calls = <String>[];
    final fixture = InterceptorsWrapper(
      onRequest: (request, handler) {
        calls.add(request.path);
        if (!request.path.endsWith('/listing-status')) {
          expect(request.data, {'action': 'accept'});
        }
        repo.trade = ChatTrade.fromJson({
          ...pending,
          'stage': 'agreed',
          'listingStatus': request.path.endsWith('/listing-status')
              ? (request.data as Map)['status']
              : 'AVAILABLE',
          'offer': {'id': 'offer-new', 'amount': 1800000, 'status': 'ACCEPTED'},
          'agreement': {'price': 1800000, 'closed': false},
        });
        handler.resolve(
          Response(requestOptions: request, data: {'success': true}),
        );
      },
    );
    ApiClient().dio.interceptors.insert(0, fixture);
    addTearDown(() => ApiClient().dio.interceptors.remove(fixture));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: LiveChatConversationView(conversationId: 'c1', repository: repo),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Your offer:'), findsNothing);
    final price = find.byKey(const ValueKey('offer-price-offer-new'));
    final note = find.descendant(
      of: find.byKey(const ValueKey('buyer:offer-new')),
      matching: find.text('Để cho mình giá này nhé sốp!'),
    );
    final preview = find.descendant(
      of: find.byKey(const ValueKey('buyer:offer-new')),
      matching: find.byType(ChatProductPreview),
    );
    expect(tester.widget<Text>(price).style!.color, AppColors.success);
    expect(tester.widget<Text>(price).style!.fontWeight, FontWeight.w700);
    expect(
      tester.widget<ChatProductPreview>(preview).priceColor,
      AppColors.textSecondary,
    );
    expect(
      tester.getBottomLeft(preview).dy,
      lessThan(tester.getTopLeft(note).dy),
    );
    expect(
      tester.getBottomLeft(note).dy,
      lessThan(tester.getTopLeft(price).dy),
    );
    expect(find.byType(TradePanel), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byType(TradePanel),
        matching: find.byType(ListView),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('buyer:offer-new')),
        matching: find.byType(TradePanel),
      ),
      findsOneWidget,
    );
    final l = AppLocalizations.of(tester.element(find.byType(TradePanel)))!;
    await tester.tap(find.widgetWithText(FilledButton, l.offerAccept));
    await tester.pumpAndSettle();
    // Chấp nhận là chốt giá: hỏi lại kèm giá và giải thích, chưa gửi gì
    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);
    expect(
      find.descendant(of: dialog, matching: find.textContaining('1.800.000')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text(l.offerAcceptBody)),
      findsOneWidget,
    );
    expect(calls, isEmpty);
    await tester.tap(
      find.descendant(
        of: dialog,
        matching: find.widgetWithText(FilledButton, l.offerAccept),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(calls, ['/conversations/product-context/offers/offer-new']);
    expect(find.widgetWithText(FilledButton, l.offerAccept), findsNothing);
    expect(find.textContaining(l.offerAcceptedStatus), findsWidgets);
    expect(find.byType(TradeReviewForm), findsNothing);
    expect(
      find.widgetWithText(FilledButton, l.tradeBuyerReview),
      findsOneWidget,
    );
    expect(find.text('Giữ hàng'), findsNothing);
    expect(find.text(l.markAsSold), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('chat-product-header')),
        matching: find.byType(TradePanel),
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: find.byType(TradePanel),
        matching: find.byType(ListView),
      ),
      findsNothing,
    );
    expect(
      tester.getBottomLeft(find.byType(TradePanel)).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byType(ListView)).dy),
    );
    expect(
      tester.widget<ChatProductPreview>(preview).priceStrikethrough,
      isTrue,
    );
    await tester.tap(find.text(l.markAsSold));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, l.markAsSold),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(l.soldStatus), findsOneWidget);
    expect(find.text(l.markAsSold), findsNothing);
    expect(find.text('Giữ hàng'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.tap(find.widgetWithText(FilledButton, l.tradeBuyerReview));
    await tester.pumpAndSettle();
    expect(find.text(l.reviewAfterDealHint), findsOneWidget);
    expect(find.byType(TradeReviewForm), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'sending keeps attachment state and uses a compact pending icon',
    (tester) async {
      final repository = _FakeChatRepository()..sendGate = Completer<void>();
      repository.messages.add(
        ChatMessage(
          id: 'photo',
          senderId: 'u1',
          text: '',
          mediaName: 'photo.png',
          sequence: 1,
          createdAt: DateTime(2026, 11, 20),
        ),
      );
      var linkRequests = 0;
      final fixture = InterceptorsWrapper(
        onRequest: (request, handler) {
          linkRequests++;
          handler.reject(DioException(requestOptions: request));
        },
      );
      ApiClient().dio.interceptors.insert(0, fixture);
      addTearDown(() => ApiClient().dio.interceptors.remove(fixture));
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: LiveChatConversationView(
            conversationId: 'c1',
            repository: repository,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final attachmentState = tester.state(find.byType(ChatAttachment));
      expect(linkRequests, 1);
      // Chưa có ảnh (test không tải mạng): ô giữ chỗ 4:3 đúng bề rộng tối đa
      expect(
        tester.getSize(find.byType(ChatAttachment)),
        const Size(chatImageMaxWidth, chatImageMaxWidth * 3 / 4),
      );
      await tester.enterText(find.byType(TextField), 'Xin chào');
      await tester.tap(find.byTooltip('Gửi tin nhắn'));
      await tester.pumpAndSettle();
      expect(find.text('Đang gửi'), findsNothing);
      expect(find.byIcon(Icons.schedule), findsOneWidget);
      expect(find.byTooltip('Đang gửi'), findsOneWidget);
      final pendingRow = tester.element(
        find.byKey(ValueKey('me:${repository.sendingClientId}')),
      );
      expect(
        identical(tester.state(find.byType(ChatAttachment)), attachmentState),
        isTrue,
      );
      expect(linkRequests, 1);
      repository.sendGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.schedule), findsNothing);
      expect(
        identical(
          tester.element(
            find.byKey(ValueKey('me:${repository.sendingClientId}')),
          ),
          pendingRow,
        ),
        isTrue,
      );
      expect(
        identical(tester.state(find.byType(ChatAttachment)), attachmentState),
        isTrue,
      );
      expect(linkRequests, 1);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'chat information lists all discussed products and persists block and hide choices',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(500, 1100));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final client = ApiClient(), writes = <Object?>[], reports = <dynamic>[];
      final fixture = InterceptorsWrapper(
        onRequest: (req, handler) {
          if (req.method == 'PATCH') writes.add(req.data);
          if (req.path == '/content/reports') reports.add(req.data);
          final data = req.path.endsWith('/products')
              ? [
                  for (final name in ['Phone', 'TV', 'Watch'])
                    {
                      'contextId': 'context-$name',
                      'id': name,
                      'title': name,
                      'price': 100,
                    },
                ]
              : req.path.endsWith('/messages')
              ? {'items': []}
              : req.data;
          handler.resolve(
            Response(
              requestOptions: req,
              statusCode: 200,
              data: {'data': data},
            ),
          );
        },
      );
      client.dio.interceptors.insert(0, fixture);
      addTearDown(() => client.dio.interceptors.remove(fixture));
      final router = GoRouter(
        initialLocation: '/conversation',
        routes: [
          GoRoute(
            path: '/conversation',
            builder: (_, s) => LiveChatConversationView(
              conversationId: 'c1',
              repository: _FakeChatRepository(),
            ),
          ),
          GoRoute(
            path: '/messages',
            builder: (_, s) => const Scaffold(body: Text('Inbox')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Thông tin hội thoại'));
      await tester.pumpAndSettle();
      expect(find.byType(ChatInfoView), findsOneWidget);
      expect(
        find.text('Chưa có hình hoặc video trong hội thoại.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Tin đang trao đổi'));
      await tester.pumpAndSettle();
      expect(find.text('Watch'), findsOneWidget);
      // pageBack() tìm tooltip tiếng Anh "Back"; app test chạy tiếng Việt
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Báo xấu'), 160);
      await tester.tap(find.text('Báo xấu'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Spam trong hội thoại');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Gửi báo cáo'));
      await tester.pumpAndSettle();
      expect(reports.single['targetId'], 'u1');
      expect(reports.single['targetType'], 'USER');
      // Đợi toast báo cáo đóng rồi mới cuộn tiếp
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Chặn người dùng'), 160);
      await tester.tap(find.text('Chặn người dùng'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Chặn người dùng'));
      await tester.pumpAndSettle();
      expect(writes, [
        {'blocked': true},
      ]);
      expect(find.text('Bỏ chặn người dùng'), findsOneWidget);
      await tester.tap(find.text('Bỏ chặn người dùng'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Bỏ chặn người dùng'));
      await tester.pumpAndSettle();
      expect(writes.last, {'blocked': false});
      await tester.scrollUntilVisible(find.text('Ẩn hội thoại'), 160);
      await tester.tap(find.text('Ẩn hội thoại'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      expect(writes.length, 2);
      await tester.tap(find.text('Ẩn hội thoại'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Ẩn hội thoại'));
      await tester.pumpAndSettle();
      expect(writes.last, {'hidden': true});
      expect(find.text('Inbox'), findsOneWidget);
      // Chờ toast tự đóng để không còn Timer treo khi test kết thúc
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'listing chat shows current product and the original inquiry price to both participants',
    (tester) async {
      for (final seller in [false, true]) {
        final repository = _FakeChatRepository();
        final product = {
          'id': 'p1',
          'title': 'iPhone 8 Plus',
          'price': '2000000',
        };
        repository.trade = ChatTrade.fromJson({
          'title': product['title'],
          'stage': 'closed',
          'seller': seller,
          'product': product,
          'canOffer': !seller,
        });
        repository.messages.add(
          ChatMessage.fromJson({
            'id': 'm1',
            'senderId': seller ? 'buyer' : 'me',
            'text': 'Còn hàng không?',
            'createdAt': '2026-11-20T08:00:00Z',
            'listingPreview': {...product, 'price': '2500000'},
          }),
        );
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            home: LiveChatConversationView(
              conversationId: 'c1',
              repository: repository,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('20/11/2026'), findsOneWidget);
        expect(find.text('iPhone 8 Plus'), findsNWidgets(2));
        expect(find.textContaining('2.000.000'), findsOneWidget);
        expect(find.textContaining('2.500.000'), findsOneWidget);
        expect(find.text('Còn hàng không?'), findsOneWidget);
        expect(
          find.byType(FilledButton),
          seller ? findsNothing : findsOneWidget,
        );
        await tester.pumpWidget(const SizedBox());
      }
    },
  );

  testWidgets(
    'buy or offer sits on the pinned listing card, not in the message list',
    (tester) async {
      for (final fixed in [true, false]) {
        final repository = _FakeChatRepository();
        final product = {'id': 'p1', 'title': 'Sách TOEIC', 'price': '360000'};
        repository.trade = ChatTrade.fromJson({
          'title': product['title'],
          'stage': 'open',
          'seller': false,
          'product': product,
          'canOffer': true,
          'fixedPrice': fixed,
        });
        repository.messages.add(
          ChatMessage.fromJson({
            'id': 'm1',
            'senderId': 'me',
            'text': 'Còn hàng không?',
            'createdAt': '2026-12-08T08:00:00Z',
          }),
        );
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            home: LiveChatConversationView(
              conversationId: 'c1',
              repository: repository,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final action = find.byKey(const ValueKey('chat-product-action'));
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('chat-product-header')),
            matching: action,
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: action,
            matching: find.text(fixed ? 'Mua' : 'Trả giá'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(ListView),
            matching: find.byType(FilledButton),
          ),
          findsNothing,
        );
        expect(find.byKey(const ValueKey('inline-trade')), findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    },
  );
  test('conversations reload when a realtime event arrives', () async {
    final repository = _FakeChatRepository();
    final cubit = ConversationsCubit(repository)..start();
    await pumpEventQueue();
    expect(cubit.state.loading, isFalse);
    expect(cubit.state.conversations.single.id, 'c1');
    final loads = repository.listCalls;
    repository.events$.add(const ChatEvent('sync'));
    await pumpEventQueue();
    expect(repository.listCalls, loads + 1);
    await cubit.close();
    expect(repository.events$.hasListener, isFalse);
  });

  test(
    'conversation load failure is reported, silent refresh is not',
    () async {
      final repository = _FakeChatRepository()..failMessages = true;
      final cubit = ConversationCubit(repository, 'c1');
      await cubit.load(silent: true);
      expect(cubit.state.failed, isFalse);
      await cubit.load();
      expect(cubit.state.failed, isTrue);
      repository.failMessages = false;
      await cubit.load();
      expect(cubit.state.failed, isFalse);
      expect(cubit.state.selfId, 'me');
      expect(repository.reads, 0);
      await cubit.close();
    },
  );

  test('idle chat and inbox perform no polling for ten minutes', () {
    fakeAsync((clock) {
      final repo = _FakeChatRepository();
      final chat = ConversationCubit(repo, 'c1')..start();
      final inbox = ConversationsCubit(repo)..start();
      clock.flushMicrotasks();
      expect(repo.cursors, [null]);
      expect(repo.listCalls, 1);
      clock.elapse(const Duration(minutes: 10));
      expect(repo.cursors, [null]);
      expect(repo.listCalls, 1);
      unawaited(inbox.close());
      unawaited(chat.close());
      clock.flushMicrotasks();
    });
  });

  test(
    'reconnect pages forward without losing a live message received during catch-up',
    () async {
      final repo = _FakeChatRepository();
      ChatMessage saved(int seq) => ChatMessage(
        id: 'm$seq',
        sequence: seq,
        senderId: 'shop',
        text: 'item',
        createdAt: DateTime(2026),
      );
      repo.messages.add(saved(10));
      final cubit = ConversationCubit(repo, 'c1')..start();
      await pumpEventQueue();
      repo.messages.addAll(List.generate(65, (i) => saved(12 + i * 2)));
      final gate = Completer<void>();
      repo.gate = gate;
      repo.events$.add(const ChatEvent('sync'));
      await pumpEventQueue();
      final extra = ChatEvent('message.created', {
        'threadId': 'c1',
        'message': {
          'id': 'm150',
          'senderId': 'shop',
          'sequence': 150,
          'text': 'new',
          'createdAt': '2026-01-01T00:00:00Z',
        },
      });
      repo.events$.add(extra);
      await pumpEventQueue();
      gate.complete();
      await pumpEventQueue();
      final expected = [10, ...List.generate(65, (i) => 12 + i * 2), 150];
      expect(cubit.state.messages.map((m) => m.sequence), expected);
      expect(repo.cursors, [null, 10, 70, 130]);
      repo.events$.add(extra);
      await pumpEventQueue();
      expect(cubit.state.messages.map((m) => m.sequence), expected);
      expect(repo.cursors.length, 4);
      await cubit.close();
    },
  );

  test('sending trims text and flags failures', () async {
    final repository = _FakeChatRepository();
    final cubit = ConversationCubit(repository, 'c1');
    await cubit.load();
    expect(await cubit.send('   '), isFalse);
    expect(await cubit.send(' Xin chào '), isTrue);
    expect(cubit.state.messages.last.text, 'Xin chào');
    expect(cubit.state.isMine(cubit.state.messages.last), isTrue);
    repository.failSend = true;
    expect(await cubit.send('Lỗi'), isFalse);
    expect(cubit.state.sendFailed, isTrue);
    expect(cubit.state.messages.last.isFailed, isTrue);
    await cubit.close();
  });

  testWidgets('conversation view sends and clears the composer', (
    tester,
  ) async {
    final repository = _FakeChatRepository();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: LiveChatConversationView(
          conversationId: 'c1',
          repository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Minh Anh'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Còn hàng không?');
    await tester.tap(find.byTooltip('Gửi tin nhắn'));
    await tester.pumpAndSettle();
    expect(find.text('Còn hàng không?'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
    // Dừng hẹn giờ làm mới của cubit trước khi test kết thúc.
    await tester.pumpWidget(const SizedBox());
  });

  test('offer note drops the price line in every app language', () {
    expect(
      offerNote('Giá bạn đề nghị: 1.800.000 ₫\nĐể mình giá này nhé'),
      'Để mình giá này nhé',
    );
    expect(
      offerNote('Your offer: 1,800,000 ₫\r\nCan you do this?'),
      'Can you do this?',
    );
    expect(offerNote('Your offer: 1,800,000 ₫'), isEmpty);
    // Tin thường giữ nguyên
    expect(
      offerNote('Giá bao nhiêu: còn bớt không?'),
      'Giá bao nhiêu: còn bớt không?',
    );
  });

  test(
    'trade errors: Vietnamese keeps the server text, English maps the code',
    () {
      final vi = lookupAppLocalizations(const Locale('vi'));
      final en = lookupAppLocalizations(const Locale('en'));
      const server = 'Hai bên chưa thống nhất giá.';
      expect(chatApiErrorMessage('TRADE_CHANGED', server, vi), server);
      expect(
        chatApiErrorMessage('TRADE_CHANGED', server, en),
        en.errTradeChanged,
      );
      expect(chatApiErrorMessage('CHAT_BLOCKED', null, vi), vi.errChatBlocked);
      // Mã lạ ở tiếng Anh: không hiện câu tiếng Việt, để nơi gọi dùng câu chung
      expect(chatApiErrorMessage('SOMETHING_NEW', server, en), isNull);
      final error = DioException(
        requestOptions: RequestOptions(),
        response: Response(
          requestOptions: RequestOptions(),
          statusCode: 409,
          data: {'code': 'SOMETHING_NEW', 'error': server},
        ),
      );
      expect(tradeErrorText(error, en), en.tradeError);
      expect(tradeErrorText(error, vi), server);
    },
  );
}

class _FakeChatRepository implements ChatRepository {
  final events$ = StreamController<ChatEvent>.broadcast();
  final _other = const ChatPerson(id: 'u1', fullName: 'Minh Anh');
  final List<ChatMessage> messages = [];
  ChatTrade? trade;
  final cursors = <int?>[];
  Completer<void>? gate;
  Completer<void>? sendGate;
  String? sendingClientId;
  bool failMessages = false, failSend = false;
  int listCalls = 0, reads = 0;

  ChatConversation get _conversation => ChatConversation(
    id: 'c1',
    otherUser: _other,
    unreadCount: 0,
    trade: trade,
  );

  @override
  Future<int> getUnreadCount() async => 0;
  @override
  Future<String> currentUserId() async => 'me';
  @override
  Future<String> startConversation(String recipientId) async => 'c1';
  @override
  Future<List<ChatConversation>> listConversations() async {
    listCalls++;
    return [_conversation];
  }

  @override
  Future<ChatConversation> getConversation(String id) async => _conversation;
  @override
  Future<List<ChatMessage>> getMessages(
    String id, {
    int? before,
    int? after,
  }) async {
    cursors.add(after);
    if (failMessages) throw Exception('offline');
    if (after == null) return List.of(messages);
    if (gate != null) await gate!.future;
    return messages.where((m) => (m.sequence ?? 0) > after).take(30).toList();
  }

  @override
  Future<ChatMessage> sendMessage(
    String id,
    String clientId,
    String text, {
    String? listingId,
    int? offerPrice,
  }) async {
    if (failSend) throw Exception('offline');
    sendingClientId = clientId;
    if (sendGate != null) await sendGate!.future;
    final message = ChatMessage(
      id: 'saved-$clientId',
      clientId: clientId,
      sequence: messages.length + 1,
      senderId: 'me',
      text: text,
      createdAt: DateTime.now(),
    );
    messages.add(message);
    return message;
  }

  @override
  Future<void> markRead(String id, {int? through}) async => reads++;
  @override
  Stream<ChatEvent> events() => events$.stream;
}
