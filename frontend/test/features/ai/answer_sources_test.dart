import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/theme/theme.dart';
import 'package:restore/features/ai/models/assistant_reply.dart';
import 'package:restore/features/ai/views/widgets/assistant_answer.dart';
import 'package:restore/features/policies/models/policy_content.dart';
import 'package:restore/features/policies/utils/policy_quotes.dart';
import 'package:restore/features/policies/views/policies_view.dart';
import 'package:restore/l10n/app_localizations.dart';

import '../../support/load_test_fonts.dart';

const _refund = [
  '- Tin đăng bằng xu bị từ chối: Hoàn toàn bộ xu đang giữ về ví.',
  '- Tin bị gỡ vì vi phạm: Không hoàn xu đã dùng cho Đẩy tin và Spotlight.',
  '- Thời gian Đẩy tin và Spotlight vẫn tính tiếp trong lúc tin bị gỡ.',
  '- Dừng Professional hoặc Business giữa kỳ: Không hoàn.',
];

/// Đúng dạng JSON `reply` backend trả về (citations.ts)
final _reply = AssistantReply.fromJson({
  'text':
      'Không. Tin bị gỡ vì vi phạm thì không được hoàn xu. [1]\n'
      'Bạn có thể khiếu nại. [2] Giá [9] giữ nguyên.',
  'listings': <Object>[],
  'sources': [
    {
      'id': 'doc-1',
      'title': 'Chính sách RoundStore: Xu, bảng giá và hoàn xu',
      'text': 'bản cho app cũ',
      'sections': [
        {
          'title': 'Khi nào được hoàn xu',
          'text': _refund.join('\n'),
          'quotes': [_refund[1], _refund[2]],
        },
      ],
    },
    {
      'id': 'doc-2',
      'title': 'Hướng dẫn nội bộ',
      'text': 'bản cho app cũ',
      'sections': [
        {'title': '', 'text': 'Gửi khiếu nại trong app.', 'quotes': <String>[]},
      ],
    },
  ],
});

Future<GoRouter> _pump(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/chat',
    routes: [
      GoRoute(
        path: '/chat',
        builder: (_, _) => Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [AssistantAnswer(reply: _reply, latest: true)],
          ),
        ),
      ),
      GoRoute(
        path: PoliciesView.path,
        builder: (_, state) => PoliciesView(
          section: state.uri.queryParameters['section'],
          at: state.uri.queryParameters['at'],
          quotes: (state.extra as List?)?.cast<String>() ?? const [],
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: AppTheme.lightTheme,
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

void _expectAtRefundSection(WidgetTester tester, GoRouter router) {
  expect(router.state.uri.queryParameters, {
    'section': 'services',
    'at': 'khi-nao-duoc-hoan-xu',
  });
  final heading = find.text('Khi nào được hoàn xu').hitTestable();
  expect(heading, findsOneWidget);
  expect(tester.getTopLeft(heading).dy, lessThan(200));
  // Chỉ dòng được dẫn trong bảng có nền
  final marked = [
    for (final table in tester.widgetList<Table>(find.byType(Table)))
      for (final (index, row) in table.children.indexed)
        if (row.decoration case BoxDecoration(color: AppColors.actionSoft))
          index,
  ];
  expect(marked, [2]);
}

void main() {
  setUpAll(loadTestFonts);

  test('old chat history loses the raw source codes and still opens', () {
    final reply = AssistantReply.fromJson({
      'text':
          'Không hoàn xu [nguồn:5f0c2b7e-93d1-4c0a-8a46-1d7be2f4c913]. Hết.',
      'listings': <Object>[],
      'sources': [
        {'id': 'a', 'title': 'Xu', 'text': 'Nội dung'},
      ],
    });
    expect(reply.text, 'Không hoàn xu. Hết.');
    expect(reply.sources.single.sections.single.text, 'Nội dung');
  });

  test('assistant documents resolve to app policies and sections', () {
    expect(findPolicyByTitle('Chính sách RoundStore: Trả giá')?.id, 'offers');
    expect(findPolicyByTitle('Hướng dẫn nội bộ'), isNull);
    for (final policy in policies) {
      expect(findPolicyByTitle(policy.title.vi)?.id, policy.id);
      final slugs = {for (final section in policy.sections) section.slug};
      expect(slugs, hasLength(policy.sections.length), reason: policy.id);
      expect(slugs, isNot(contains('')));
    }
    expect(isQuoted('Đẩy tin 3 ngày 55.000 35.000 24.000', const []), isFalse);
    const price = [
      '- Giá Đẩy tin 3 ngày: Xe cộ 55.000 xu; Ngành khác 24.000 xu.',
    ];
    expect(isQuoted('Đẩy tin 3 ngày 55.000 24.000', price), isTrue);
    expect(isQuoted('Đẩy tin 7 ngày 119.000 54.000', price), isFalse);
  });

  testWidgets('phone: a source opens the cited section, then the policy', (
    tester,
  ) async {
    final router = await _pump(tester, const Size(390, 844));
    expect(find.text('Xu, bảng giá và hoàn xu'), findsOneWidget);
    expect(find.text('Mục “Khi nào được hoàn xu”'), findsOneWidget);
    expect(find.text('Theo tài liệu RoundStore'), findsOneWidget);
    expect(find.bySemanticsLabel('Xem nguồn 1'), findsOneWidget);
    expect(find.textContaining('[9]', findRichText: true), findsOneWidget);
    expect(find.textContaining('[1]', findRichText: true), findsNothing);

    await tester.tap(find.bySemanticsLabel('Xem nguồn 1'));
    await tester.pumpAndSettle();
    final quoted = find.text(_refund[1].substring(2));
    expect(quoted, findsOneWidget);
    expect(tester.widget<Text>(quoted).style!.fontWeight, FontWeight.w500);
    expect(find.text('Cập nhật ngày 22/12/2026'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ai-source-read')));
    await tester.pumpAndSettle();
    _expectAtRefundSection(tester, router);

    router.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ai-source-2')));
    await tester.pumpAndSettle();
    expect(find.text('Gửi khiếu nại trong app.'), findsOneWidget);
    expect(find.byKey(const ValueKey('ai-source-read')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('web: a policy source opens the page at the cited section', (
    tester,
  ) async {
    final router = await _pump(tester, const Size(1440, 900));
    await tester.tap(find.byKey(const ValueKey('ai-source-1')));
    await tester.pumpAndSettle();
    _expectAtRefundSection(tester, router);
    expect(tester.takeException(), isNull);
  });
}
