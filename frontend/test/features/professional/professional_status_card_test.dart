import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/l10n/app_localizations_vi.dart';
import 'package:restore/features/account/models/profile_models.dart';
import 'package:restore/features/professional/models/professional.dart';
import 'package:restore/features/professional/widgets/professional_status_card.dart';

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
          'status': 'ACTIVE',
          'active': true,

          'paidUntil': '2027-03-02T00:00:00Z',
          'endsAt': '2027-03-02T00:00:00Z',
        },
      });
      final copied = profile.copyWith(bio: 'Đã cập nhật');
      expect(copied.professional, profile.professional);
      expect(copied.professional!.activeAt(now), isTrue);
      expect(copied.canPost, isTrue);
      expect(copied.isPartner, isTrue);
      expect(copied.storefront.tier, 'PERSONAL');
    },
  );

  testWidgets('paid card shows Vietnam expiry date and opens management', (
    tester,
  ) async {
    var opens = 0;
    await show(
      tester,
      ProfessionalAccess(
        status: ProfessionalStatus.active,
        active: true,
        endsAt: DateTime(2026, 12, 1),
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
        status: ProfessionalStatus.active,
        active: true,
        endsAt: now.subtract(const Duration(seconds: 1)),
      ),
    );
    expect(find.text(l.professionalExpiredPersonal), findsOneWidget);
    expect(find.text(l.professionalRenew), findsOneWidget);
  });
}
