import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:restore/data/models/shop_model.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/l10n/app_localizations_vi.dart';
import 'package:restore/modules/my_shop/models/my_shop_overview.dart';
import 'package:restore/modules/my_shop/repositories/my_shop_repository.dart';
import 'package:restore/modules/my_shop/views/my_shop/my_shop_view.dart';

class _Names extends MockMyShopRepository {
  _Names({required String name, required String raw, bool locked = false})
    : super(
        latency: Duration.zero,
        ownerDisplayName: 'Nguyễn Huy',
        initial: MyShopOverview(
          reviewStatus: locked ? 'APPROVED' : 'PENDING',
          nameLocked: locked,
          shop: ShopModel(
            id: 'shop',
            ownerId: 'me',
            name: name,
            nameOverride: raw,
          ),
        ),
      );
  final updates = <Map<String, dynamic>>[];
  @override
  Future<MyShopOverview> update(Map<String, dynamic> changes) {
    updates.add({...changes});
    return super.update(changes);
  }
}

void main() {
  Future<void> open(WidgetTester tester, _Names repository) async {
    tester.view.physicalSize = const Size(420, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: MyShopView(repository: repository),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder field(String key) => find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.byType(TextField),
  );
  Future<void> save(WidgetTester tester) async {
    await tester.pump();
    await tester.tap(find.text(AppLocalizationsVi().msSave));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
  }

  testWidgets(
    'editing a locked unnamed shop never sends the resolved display name',
    (tester) async {
      final repository = _Names(name: 'Nguyễn Huy', raw: '', locked: true);
      await open(tester, repository);
      expect(
        tester.widget<TextField>(field('my-shop-name')).controller!.text,
        '',
      );
      await tester.enterText(field('my-shop-tagline'), 'Đồ dùng trong nhà');
      await save(tester);
      expect(repository.updates.single.containsKey('name'), isFalse);
      final saved = (await tester.runAsync(repository.load))!;
      expect(saved.shop!.nameOverride, '');
      expect(saved.shop!.name, 'Nguyễn Huy');
    },
  );

  testWidgets(
    'clearing a pending custom name saves blank and uses the owner name',
    (tester) async {
      final repository = _Names(name: 'Góc nhà', raw: 'Góc nhà');
      await open(tester, repository);
      await tester.enterText(field('my-shop-name'), '');
      await save(tester);
      expect(repository.updates.single['name'], '');
      final saved = (await tester.runAsync(repository.load))!;
      expect(saved.shop!.name, 'Nguyễn Huy');
      expect(saved.shop!.nameOverride, '');
    },
  );
}
