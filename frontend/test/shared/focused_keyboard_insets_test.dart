import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/shared/widgets/app_focused_keyboard_insets.dart';

void main() {
  const body = ValueKey('home-body');
  const homeField = ValueKey('home-field');
  final navigatorKey = GlobalKey<NavigatorState>();

  Widget app({bool gated = true}) {
    final home = Scaffold(
      body: Column(
        children: [
          const TextField(key: homeField),
          Expanded(child: Container(key: body)),
        ],
      ),
    );
    return MaterialApp(
      navigatorKey: navigatorKey,
      home: gated ? AppFocusedKeyboardInsets(child: home) : home,
    );
  }

  /// Trang tìm kiếm: tự đặt con trỏ nên bàn phím bật lên ngay khi mở
  void openSearch() => navigatorKey.currentState!.push(
    MaterialPageRoute<void>(
      builder: (_) => const Scaffold(body: TextField(autofocus: true)),
    ),
  );

  void setKeyboard(WidgetTester tester, double height) =>
      tester.view.viewInsets = FakeViewPadding(bottom: height);

  testWidgets(
    'bàn phím của trang đè lên: trang dưới không co lại khi mở và khi quay về',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(app());
      final full = tester.getSize(find.byKey(body)).height;

      openSearch();
      await tester.pump();
      // Bàn phím mở dần trong lúc trang tìm kiếm còn đang trượt vào
      for (final keyboard in [100.0, 200.0, 300.0]) {
        setKeyboard(tester, keyboard);
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.getSize(find.byKey(body)).height, full);
      }
      await tester.pumpAndSettle();

      // Quay về: bàn phím đóng dần trong lúc trang tìm kiếm mờ đi
      navigatorKey.currentState!.pop();
      await tester.pump();
      for (final keyboard in [200.0, 100.0, 0.0]) {
        setKeyboard(tester, keyboard);
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.getSize(find.byKey(body)).height, full);
      }
      await tester.pumpAndSettle();
    },
  );

  testWidgets('không bọc thì trang dưới co theo bàn phím (lỗi cũ)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(app(gated: false));
    final full = tester.getSize(find.byKey(body)).height;
    openSearch();
    await tester.pump();
    setKeyboard(tester, 300);
    await tester.pump();
    expect(tester.getSize(find.byKey(body)).height, full - 300);
    await tester.pumpAndSettle();
  });

  testWidgets('ô nhập của chính trang: vẫn chừa chỗ cho bàn phím', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(app());
    final full = tester.getSize(find.byKey(body)).height;

    await tester.tap(find.byKey(homeField));
    setKeyboard(tester, 300);
    await tester.pump();
    expect(tester.getSize(find.byKey(body)).height, full - 300);

    // Bỏ chọn ô: trang giãn lại ngay, không chờ bàn phím đóng hẳn
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(tester.getSize(find.byKey(body)).height, full);
    setKeyboard(tester, 0);
    await tester.pump();
  });
}
