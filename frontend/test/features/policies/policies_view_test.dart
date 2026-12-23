import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/theme/theme.dart';
import 'package:restore/features/policies/models/policy_content.dart';
import 'package:restore/features/policies/utils/policy_search.dart';
import 'package:restore/features/policies/views/policies_view.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/desktop/desktop_footer.dart';
import 'package:restore/features/shell/views/desktop_frame.dart';

import '../../support/load_test_fonts.dart';

Future<GoRouter> _pump(
  WidgetTester tester, {
  required Size size,
  String location = PoliciesView.path,
  String language = 'vi',
  double scale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: PoliciesView.path,
        builder: (_, state) =>
            PoliciesView(section: state.uri.queryParameters['section']),
      ),
      for (final path in ['/home', '/support'])
        GoRoute(
          path: path,
          builder: (_, _) => Scaffold(body: Text(path)),
        ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: AppTheme.lightTheme,
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: Material(child: child!),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

void main() {
  setUpAll(loadTestFonts);

  Finder item(String id) => find.byKey(ValueKey('policy-$id'));
  String? section(GoRouter router) =>
      router.state.uri.queryParameters['section'];

  test('every policy is complete and its links resolve', () {
    expect({for (final policy in policies) policy.id}, hasLength(12));
    for (final policy in policies) {
      expect(policy.related, isNot(contains(policy.id)));
      for (final id in policy.related) {
        expect(findPolicy(id)?.id, id, reason: '${policy.id} -> $id');
      }
      for (final section in policy.sections) {
        for (final table in section.blocks.whereType<PolicyTable>()) {
          expect(table.flex, hasLength(table.header.length));
          for (final row in table.rows) {
            expect(row, hasLength(table.header.length));
          }
        }
      }
    }
    for (final faq in policyFaqs) {
      expect(findPolicy(faq.policyId), isNotNull);
    }
    // Link cũ vẫn mở đúng bài
    expect(findPolicy('violations')?.id, 'reports');
    expect(findPolicy('overview')?.id, 'terms');
    expect(findPolicy('changes')?.id, 'terms');
    expect(findPolicy('unknown'), isNull);
  });

  test('search ignores accents and falls back to the article text', () {
    List<String> ids(String query) => [
      for (final policy in searchPolicies(query, true)) policy.id,
    ];
    expect(ids(' '), hasLength(12));
    expect(ids('hàng cấm').first, 'prohibited');
    expect(ids('dang tin'), contains('listings'));
    expect(ids('hoan xu'), contains('services'));
    expect(ids('thuốc lá'), ['prohibited']);
    expect(ids('zzz'), isEmpty);
  });

  // Tràn chữ làm test hỏng, nên mở đủ mọi bài ở các cỡ màn hình
  for (final (name, size, scale) in [
    ('small phone, large text', const Size(320, 640), 1.3),
    ('phone', const Size(390, 844), 1.0),
    ('narrow desktop', const Size(768, 700), 1.0),
    ('desktop', const Size(1440, 900), 1.0),
  ]) {
    testWidgets('all pages lay out on $name', (tester) async {
      for (final language in ['vi', 'en']) {
        final router = await _pump(
          tester,
          size: size,
          language: language,
          scale: scale,
        );
        expect(tester.takeException(), isNull, reason: 'hub $language');
        for (final policy in policies) {
          router.go(PoliciesView.sectionPath(policy.id));
          await tester.pumpAndSettle();
          expect(
            find.text(policy.title.of(language == 'vi')),
            findsWidgets,
            reason: policy.id,
          );
          expect(tester.takeException(), isNull, reason: policy.id);
        }
      }
    });
  }

  testWidgets('desktop hub filters, opens an article and goes back', (
    tester,
  ) async {
    expect(desktopPageKindOf(PoliciesView.path), DesktopPageKind.wide);
    final router = await _pump(tester, size: const Size(1440, 900));
    for (final policy in policies) {
      expect(item(policy.id), findsOneWidget);
    }
    final search = find.byKey(const ValueKey('policy-search'));
    await tester.enterText(search, 'zzz');
    await tester.pump();
    expect(find.textContaining('Chưa có chính sách nào khớp'), findsOneWidget);
    await tester.enterText(search, 'tra gia');
    await tester.pump();
    expect(item('safety'), findsNothing);
    await tester.tap(item('offers'));
    await tester.pumpAndSettle();
    expect(section(router), 'offers');
    expect(find.text('Hiệu lực từ 28/11/2026').hitTestable(), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('policy-breadcrumb')));
    await tester.pumpAndSettle();
    expect(section(router), isNull);
    expect(item('safety').hitTestable(), findsOneWidget);
  });

  testWidgets(
    'listing review says ordinary listings are approved by the system',
    (tester) async {
      for (final id in ['listings', 'prohibited']) {
        await _pump(
          tester,
          size: const Size(1200, 3000),
          location: '/policies?section=$id',
        );
        expect(find.text('Cập nhật ngày 23/12/2026'), findsWidgets, reason: id);
        expect(find.textContaining('được hệ thống tự duyệt'), findsOneWidget);
      }
    },
  );

  testWidgets('prohibited policy names the groups without details', (
    tester,
  ) async {
    await _pump(
      tester,
      size: const Size(1200, 3000),
      location: '/policies?section=prohibited',
    );
    for (final group in ['Chất cấm', 'Rượu bia', 'Hàng giả, hàng nhái']) {
      expect(find.text(group), findsOneWidget, reason: group);
    }
    expect(find.text('Bao gồm'), findsNothing);
    expect(find.textContaining('Ma túy'), findsNothing);
  });

  testWidgets('listing policy says what a listing needs', (tester) async {
    await _pump(
      tester,
      size: const Size(1200, 3000),
      location: '/policies?section=listings',
    );
    expect(find.text('Cần có gì để gửi tin duyệt'), findsWidgets);
    for (final text in ['đã được xác minh', 'Ít nhất 1 ảnh', 'địa chỉ']) {
      expect(find.textContaining(text), findsWidgets, reason: text);
    }
    expect(find.textContaining('Mô tả không bắt buộc'), findsOneWidget);
  });

  testWidgets('desktop article scrolls as one page and jumps to a section', (
    tester,
  ) async {
    final router = await _pump(
      tester,
      size: const Size(1200, 620),
      location: '/policies?section=offers',
    );
    expect(find.byType(Scrollable), findsOneWidget);
    // Mục lục và đề mục trong bài cùng có chữ này
    final links = find.widgetWithText(TextButton, 'Trạng thái đề nghị');
    expect(links, findsOneWidget);
    await tester.tap(links);
    await tester.pumpAndSettle();
    expect(find.text('Trạng thái đề nghị').hitTestable(), findsOneWidget);
    final next = find.byKey(const ValueKey('policy-next'));
    await tester.ensureVisible(next);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byType(DesktopFooter)).dy,
      greaterThan(tester.getBottomLeft(find.text('Hết hiệu lực')).dy),
    );
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(section(router), 'safety');
    expect(find.textContaining('Hiệu lực từ').hitTestable(), findsOneWidget);
  });

  testWidgets('footer opens a policy at the top', (tester) async {
    final router = await _pump(tester, size: const Size(768, 580));
    final link = find.text('Quy định trả giá');
    await tester.ensureVisible(link);
    await tester.pumpAndSettle();
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(section(router), 'offers');
    expect(find.textContaining('Hiệu lực từ').hitTestable(), findsOneWidget);
  });

  testWidgets('mobile: contents expand, next replaces, back returns to hub', (
    tester,
  ) async {
    final router = await _pump(tester, size: const Size(390, 844));
    await tester.tap(item('listings'));
    await tester.pumpAndSettle();
    expect(section(router), 'listings');
    await tester.tap(find.text('Trong bài này'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Lượt đăng miễn phí'));
    await tester.pumpAndSettle();
    expect(find.text('Lượt đăng miễn phí').hitTestable(), findsOneWidget);
    final next = find.byKey(const ValueKey('policy-next'));
    await tester.ensureVisible(next);
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(section(router), 'prohibited');
    await tester.tap(find.byTooltip('Quay lại'));
    await tester.pumpAndSettle();
    expect(section(router), isNull);
    expect(item('listings'), findsOneWidget);
  });

  testWidgets('unknown id shows the hub, help button opens support', (
    tester,
  ) async {
    final router = await _pump(
      tester,
      size: const Size(390, 844),
      location: '/policies?section=unknown',
    );
    expect(item('terms'), findsOneWidget);
    router.go('/policies?section=privacy');
    await tester.pumpAndSettle();
    final help = find.byKey(const ValueKey('policy-support'));
    await tester.ensureVisible(help);
    await tester.pumpAndSettle();
    expect(find.text('Gửi yêu cầu về dữ liệu'), findsOneWidget);
    await tester.tap(help);
    await tester.pumpAndSettle();
    expect(find.text('/support'), findsOneWidget);
  });
}
