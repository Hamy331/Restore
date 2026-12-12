import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/data/models/enums/subscription_plan.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/shell/models/shell_quick_action.dart';
import 'package:restore/features/shell/widgets/shell_bottom_nav.dart';

void main() {
  Future<void> pumpNav(
    WidgetTester tester, {
    required SubscriptionPlan plan,
    bool isPartner = false,
    required ValueChanged<int> onSelected,
    required ValueChanged<ShellQuickAction> onAction,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: const SizedBox.expand(),
          bottomNavigationBar: ShellBottomNav(
            selectedIndex: 0,
            onSelected: onSelected,
            quickActions: ShellQuickAction.forAccount(
              plan,
              isPartner: isPartner,
            ),
            onQuickAction: onAction,
          ),
        ),
      ),
    );
  }

  testWidgets('gói Cá nhân: nút giữa mở thẳng Đăng tin', (tester) async {
    int? selected;
    await pumpNav(
      tester,
      plan: SubscriptionPlan.personal,
      onSelected: (i) => selected = i,
      onAction: (_) => fail('không có menu xoè'),
    );
    await tester.tap(find.bySemanticsLabel('Đăng tin'));
    await tester.pumpAndSettle();
    expect(selected, 2);
    expect(find.text('Thống kê'), findsNothing);
  });

  testWidgets(
    'Đối tác (gói nào cũng được): xoè menu, chọn Thống kê rồi thu lại',
    (tester) async {
      ShellQuickAction? picked;
      await pumpNav(
        tester,
        plan: SubscriptionPlan.personal,
        isPartner: true,
        onSelected: (_) {},
        onAction: (a) => picked = a,
      );
      await tester.tap(find.bySemanticsLabel('Mở menu nhanh'));
      await tester.pumpAndSettle();
      expect(find.text('Thống kê'), findsOneWidget);
      expect(
        find.text('Poster'),
        findsNothing,
        reason: 'không còn thuê poster',
      );
      expect(find.text('Đối tác'), findsNothing);

      await tester.tap(find.bySemanticsLabel('Thống kê'));
      await tester.pumpAndSettle();
      expect(picked, ShellQuickAction.stats);
      expect(find.text('Thống kê'), findsNothing);
    },
  );

  testWidgets('gói Bán chuyên: bấm nền tối thì đóng menu', (tester) async {
    await pumpNav(
      tester,
      plan: SubscriptionPlan.basic,
      onSelected: (_) {},
      onAction: (_) => fail('không chọn nút nào'),
    );
    await tester.tap(find.bySemanticsLabel('Mở menu nhanh'));
    await tester.pumpAndSettle();
    expect(find.text('Thống kê'), findsOneWidget);

    await tester.tapAt(const Offset(20, 40));
    await tester.pumpAndSettle();
    expect(find.text('Thống kê'), findsNothing);
  });
}
