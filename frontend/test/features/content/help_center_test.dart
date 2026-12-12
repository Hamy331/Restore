import 'package:restore/features/content/bloc/support/support_cubit.dart';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/theme/theme.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/content/models/support_ticket.dart';
import 'package:restore/features/content/repositories/support_repository.dart';
import 'package:restore/features/content/views/community_content_view.dart';
import 'package:restore/features/content/views/support_ticket_form.dart';
import 'package:restore/features/content/views/support_ticket_view.dart';
import 'package:restore/features/policies/views/legal_view.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';

class _FakeSupport implements SupportRepository {
  _FakeSupport(this.items);

  final List<SupportTicket> items;
  final created = <(String, String)>[];
  final createdImages = <List<String>>[];
  final replies = <(String, String)>[];
  final searches = <String>[];

  @override
  Future<List<SupportTicket>> tickets() async => items;

  @override
  Future<SupportTicket?> ticket(String id) async {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<String> create(
    String subject,
    String content, {
    List<String> images = const [],
  }) async {
    created.add((subject, content));
    createdImages.add(images);
    return 'new';
  }

  @override
  Future<void> reply(String id, String content) async =>
      replies.add((id, content));

  @override
  Future<List<HelpArticle>> search(String query) async {
    searches.add(query);
    return const [
      HelpArticle(
        title: 'Cách nạp xu',
        content: 'Mở Ví, chọn Nạp xu rồi thanh toán qua VNPAY.',
      ),
    ];
  }
}

final _sent = DateTime(2026, 12, 5, 10, 5);

SupportTicket _ticket({
  String id = 't1',
  bool resolved = false,
  bool answered = true,
}) => SupportTicket(
  id: id,
  subject: resolved ? 'Không sửa được ảnh bìa' : 'Chuyển khoản chưa nhận xu',
  resolved: resolved,
  updatedAt: _sent,
  messages: [
    SupportMessage(
      id: 'm1',
      isAdmin: false,
      content: 'Mình nạp 100 xu nhưng ví chưa cộng.',
      createdAt: _sent,
    ),
    if (answered)
      SupportMessage(
        id: 'm2',
        isAdmin: true,
        content: 'RoundStore đã nhận yêu cầu.',
        createdAt: _sent.add(const Duration(hours: 1)),
      ),
  ],
);

Future<GoRouter> _pump(
  WidgetTester tester,
  String location,
  _FakeSupport support, {
  Size size = const Size(390, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: CommunityContentView.path,
        builder: (_, _) => CommunityContentView(repository: support),
      ),
      GoRoute(
        path: SupportTicketView.path,
        builder: (_, state) => SupportTicketView(
          ticketId: state.pathParameters['id']!,
          repository: support,
        ),
      ),
      GoRoute(
        path: LegalView.path,
        builder: (_, state) => LegalView(
          document: LegalDocumentId.fromSlug(state.uri.queryParameters['doc']),
        ),
      ),
      GoRoute(
        path: '/policies',
        builder: (_, state) =>
            Scaffold(body: Text('policies ${state.uri.query}')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      theme: AppTheme.lightTheme,
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

void main() {
  testWidgets('yêu cầu của bạn có nhãn trạng thái và mở được hội thoại', (
    tester,
  ) async {
    final support = _FakeSupport([
      _ticket(),
      _ticket(id: 't2', resolved: true),
    ]);
    await _pump(tester, '/support', support);
    expect(find.text('2 yêu cầu'), findsOneWidget);
    expect(find.text('Đang xử lý'), findsOneWidget);
    expect(find.text('Đã giải quyết'), findsOneWidget);
    expect(find.text('RoundStore đã trả lời · 05/12'), findsWidgets);
    final tile = find.byKey(const ValueKey('help-ticket-t1'));
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.text('RoundStore đã nhận yêu cầu.'), findsOneWidget);
    expect(find.byKey(const ValueKey('support-reply')), findsOneWidget);
  });

  testWidgets('tìm hướng dẫn hiện kết quả, chủ đề mở mục chính sách', (
    tester,
  ) async {
    final support = _FakeSupport([]);
    await _pump(tester, '/support', support);
    expect(find.text('Bạn chưa gửi yêu cầu nào.'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('help-search')), 'nạp xu');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(support.searches, ['nạp xu']);
    expect(find.text('Kết quả cho "nạp xu"'), findsOneWidget);
    expect(find.text('Cách nạp xu'), findsOneWidget);
    // Mobile chỉ hiện 6 chủ đề đầu, bấm "Xem tất cả" thì đủ 9
    expect(find.byKey(const ValueKey('help-topic-terms')), findsNothing);
    final all = find.text('Xem tất cả chủ đề');
    await tester.ensureVisible(all);
    await tester.tap(all);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('help-topic-terms')), findsOneWidget);
    final reviews = find.byKey(const ValueKey('help-topic-reviews'));
    await tester.ensureVisible(reviews);
    await tester.tap(reviews);
    await tester.pumpAndSettle();
    expect(find.text('policies section=reviews'), findsOneWidget);
  });

  testWidgets('desktop: bấm tìm kiếm phổ biến thì tìm ngay', (tester) async {
    final support = _FakeSupport([]);
    await _pump(tester, '/support', support, size: const Size(1280, 900));
    final chip = find.byKey(const ValueKey('help-popular-Nạp xu'));
    expect(find.descendant(of: chip, matching: find.text('Nạp xu')), findsOne);
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(support.searches, ['Nạp xu']);
    expect(find.text('Cách nạp xu'), findsOneWidget);
  });

  testWidgets('gửi yêu cầu mới cần tiêu đề và nội dung đủ 5 ký tự', (
    tester,
  ) async {
    final support = _FakeSupport([]);
    await _pump(tester, '/support', support);
    final open = find.byKey(const ValueKey('help-new-ticket'));
    await tester.ensureVisible(open);
    await tester.tap(open);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'RoundStore không bao giờ hỏi mật khẩu hay mã OTP. Đừng gửi chúng ở đây.',
      ),
      findsOneWidget,
    );
    AppPrimaryActionButton send() => tester.widget<AppPrimaryActionButton>(
      find.byKey(const ValueKey('support-send')),
    );
    await tester.enterText(find.byKey(const ValueKey('support-subject')), 'Xu');
    await tester.enterText(
      find.byKey(const ValueKey('support-content')),
      'Ví chưa cộng xu',
    );
    await tester.pump();
    expect(find.text('2/160'), findsOneWidget);
    expect(send().onPressed, isNull);
    await tester.enterText(
      find.byKey(const ValueKey('support-subject')),
      'Chưa nhận xu',
    );
    await tester.pump();
    expect(send().onPressed, isNotNull);
    await tester.tap(find.byKey(const ValueKey('support-send')));
    await tester.pumpAndSettle();
    expect(support.created, [('Chưa nhận xu', 'Ví chưa cộng xu')]);
    expect(find.byKey(const ValueKey('support-ticket-form')), findsNothing);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('gửi yêu cầu kèm tối đa 5 ảnh, bỏ được ảnh đã chọn', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final support = _FakeSupport([]);
    final cubit = SupportCubit(repository: support);
    addTearDown(cubit.close);
    final asked = <int>[];
    final uploaded = <int>[];
    // PNG 1×1 để Image.memory giải mã được
    final png = Uint8List.fromList(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGP4z8DwHwAFAAH/q842iQAAAABJRU5ErkJggg==',
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showSupportTicketForm(
              context,
              cubit,
              pickPhotos: (limit) async {
                asked.add(limit);
                return List.filled(limit + 2, png);
              },
              uploadPhoto: (bytes) async {
                uploaded.add(bytes.length);
                return '/api/v1/media/support/u1_${uploaded.length}.jpg';
              },
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('0/5 ảnh, không bắt buộc'), findsOneWidget);

    // Thư viện trả thừa ảnh thì chỉ giữ 5, ô thêm ảnh ẩn đi
    await tester.tap(find.byKey(const ValueKey('support-add-photo')));
    await tester.pumpAndSettle();
    expect(asked, [5]);
    expect(find.text('5/5 ảnh, không bắt buộc'), findsOneWidget);
    expect(find.byKey(const ValueKey('support-add-photo')), findsNothing);

    await tester.tap(find.bySemanticsLabel('Bỏ ảnh').first);
    await tester.pumpAndSettle();
    expect(find.text('4/5 ảnh, không bắt buộc'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('support-subject')),
      'Chưa nhận xu',
    );
    await tester.enterText(
      find.byKey(const ValueKey('support-content')),
      'Ví chưa cộng xu',
    );
    await tester.pump();
    final send = find.byKey(const ValueKey('support-send'));
    await tester.ensureVisible(send);
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(uploaded, hasLength(4));
    expect(support.createdImages.single, [
      for (var i = 1; i <= 4; i++) '/api/v1/media/support/u1_$i.jpg',
    ]);
  });

  testWidgets(
    'yêu cầu đang mở trả lời được, đã giải quyết thì khoá ô trả lời',
    (tester) async {
      final support = _FakeSupport([
        _ticket(answered: false),
        _ticket(id: 't2', resolved: true),
      ]);
      final router = await _pump(tester, '/support/tickets/t1', support);
      expect(find.text('Gửi lúc 10:05 · 05/12/2026'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('support-reply')),
        ' Mã nạp là RS123 ',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('support-reply-send')));
      await tester.pumpAndSettle();
      expect(support.replies, [('t1', 'Mã nạp là RS123')]);

      router.go('/support/tickets/t2');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('support-reply')), findsNothing);
      expect(find.byKey(const ValueKey('support-new-ticket')), findsOneWidget);
    },
  );

  testWidgets('trang điều khoản trên mobile có 2 tab tài liệu', (tester) async {
    final router = await _pump(tester, '/legal', _FakeSupport([]));
    expect(find.text('Điều khoản người dùng'), findsOneWidget);
    expect(find.text('1. Tài khoản của bạn'), findsOneWidget);
    await tester.tap(find.text('Dữ liệu cá nhân'));
    await tester.pumpAndSettle();
    expect(router.state.uri.toString(), '/legal?doc=privacy');
    expect(find.text('Chính sách dữ liệu cá nhân'), findsOneWidget);
    expect(find.text('1. Dữ liệu RoundStore lưu'), findsOneWidget);
  });

  testWidgets('trang điều khoản trên desktop có cột tài liệu và mục lục', (
    tester,
  ) async {
    await _pump(
      tester,
      '/legal?doc=privacy',
      _FakeSupport([]),
      size: const Size(1280, 900),
    );
    expect(find.text('TRONG TRANG NÀY'), findsOneWidget);
    // Mục lục và đề mục trong bài cùng có "2. Ai xem được"
    expect(find.text('2. Ai xem được'), findsNWidgets(2));
    expect(find.byKey(const ValueKey('legal-data-request')), findsOneWidget);
  });
}
