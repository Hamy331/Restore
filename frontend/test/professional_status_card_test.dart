import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/data/models/shop_model.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/l10n/app_localizations_vi.dart';
import 'package:restore/modules/account/models/profile_models.dart';
import 'package:restore/modules/my_shop/models/my_shop_overview.dart';
import 'package:restore/modules/my_shop/models/professional_subscription.dart';
import 'package:restore/modules/my_shop/views/my_shop/widgets/professional_status_card.dart';

void main() {
  final now = DateTime.utc(2026, 11, 30);
  final l = AppLocalizationsVi();
  Future<void> show(
    WidgetTester tester,
    ProfessionalAccess access, {
    VoidCallback? onOpen,
  }) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: ProfessionalStatusCard(
            access: access,
            hasShop: true,
            now: now,
            onOpen: onOpen ?? () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  test(
    'profile summary and copies retain Professional access independently of Business',
    () {
      final profile = ProfileData.fromJson({
        'id': 'me',
        'fullName': 'Nguyễn Huy',
        'isPartner': true,
        'canPost': true,
        'professional': {
          'status': 'TRIAL',
          'active': true,
          'trialEndsAt': '2026-12-02T00:00:00Z',
          'paidUntil': '2027-03-02T00:00:00Z',
          'endsAt': '2027-03-02T00:00:00Z',
        },
      });
      final copied = profile.copyWith(bio: 'Đã cập nhật');
      expect(copied.professional, profile.professional);
      expect(copied.professional!.trialDaysLeftAt(now), 2);
      expect(copied.canPost, isTrue);
      expect(copied.isPartner, isTrue);
      expect(copied.storefront.tier, 'PERSONAL');
    },
  );

  test(
    'blank shop override and free registration survive parsing and copies',
    () {
      final shop = ShopModel.fromJson({
        'id': 'shop',
        'name': 'Nguyễn Huy',
        'nameOverride': '',
      });
      expect(shop.copyWith(followerCount: 3).nameOverride, '');
      expect(shop.name, 'Nguyễn Huy');
      final overview = MyShopOverview.fromJson({'shop': null});
      expect(overview.registrationFee, 0);
      expect(ProfileData.fromJson({'id': 'legacy'}).professional, isNull);
      expect(ProfileData.fromJson({'id': 'legacy'}).canPost, isFalse);
    },
  );

  testWidgets('trial card counts trial days separately from a prepaid term', (
    tester,
  ) async {
    await show(
      tester,
      ProfessionalAccess(
        status: ProfessionalStatus.trial,
        active: true,
        endsAt: DateTime.utc(2027, 3, 2),
        trialEndsAt: DateTime.utc(2026, 12, 2),
        paidUntil: DateTime.utc(2027, 3, 2),
      ),
    );
    expect(find.text(l.professionalTrialRemaining(2)), findsOneWidget);
  });

  testWidgets('paid card shows Vietnam expiry date and opens management', (
    tester,
  ) async {
    var opens = 0;
    await show(
      tester,
      ProfessionalAccess(
        status: ProfessionalStatus.paid,
        active: true,
        endsAt: DateTime.utc(2026, 11, 30, 17),
      ),
      onOpen: () => opens++,
    );
    expect(find.text(l.professionalPaidUntil('01/12/2026')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('professional-status-action')));
    expect(opens, 1);
  });

  testWidgets('a cached paid status past expiry shows Personal and renewal', (
    tester,
  ) async {
    await show(
      tester,
      ProfessionalAccess(
        status: ProfessionalStatus.paid,
        active: true,
        endsAt: now.subtract(const Duration(seconds: 1)),
      ),
    );
    expect(find.text(l.professionalExpiredPersonal), findsOneWidget);
    expect(find.text(l.professionalRenew), findsOneWidget);
  });

  testWidgets('trial card moves to the prepaid term at the trial boundary', (
    tester,
  ) async {
    await show(
      tester,
      ProfessionalAccess(
        status: ProfessionalStatus.trial,
        active: true,
        trialEndsAt: now,
        endsAt: DateTime.utc(2027, 3, 2),
        paidUntil: DateTime.utc(2027, 3, 2),
      ),
    );
    expect(find.text(l.professionalPaidUntil('02/03/2027')), findsOneWidget);
    expect(find.text(l.professionalTrialRemaining(0)), findsNothing);
  });
}
