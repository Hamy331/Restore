import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/data/models/partner_policy.dart';
import 'package:restore/modules/partners/models/my_partner.dart';
import 'package:restore/modules/partners/repositories/partner_program_repository.dart';
import 'package:restore/modules/partners/views/partner_program/partner_program_view.dart';

import 'feeds_test.dart' show host;

void main() {
  testWidgets('personal seller sees the Professional requirement', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const Locale('vi'),
        PartnerProgramView(
          repository: MockPartnerProgramRepository(initial: const MyPartner()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('partner-open-professional')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('partner-application-form')),
      findsNothing,
    );
  });

  test(
    'application requires current commitments and waits for review',
    () async {
      final repo = MockPartnerProgramRepository();
      final initial = await repo.load();
      const policy = PartnerPolicy(warrantyMonths: 3, returnDays: 7);
      PartnerApplicationDraft application(String version) =>
          PartnerApplicationDraft(
            businessName: 'Demo',
            taxCode: '0123456789',
            documentUrls: const ['mock.jpg'],
            termsVersion: version,
            policy: policy,
          );
      await expectLater(
        repo.apply(application('old')),
        throwsA(
          isA<PartnerActionException>().having(
            (e) => e.code,
            'code',
            'TERMS_NOT_ACCEPTED',
          ),
        ),
      );
      final pending = await repo.apply(application(initial.termsVersion));
      expect(pending.state, PartnerState.pending);
      expect(pending.application?.policy, policy);
      await expectLater(
        repo.updatePolicy(policy),
        throwsA(
          isA<PartnerActionException>().having(
            (e) => e.code,
            'code',
            'PARTNER_REQUIRED',
          ),
        ),
      );
      await expectLater(
        repo.apply(application(initial.termsVersion)),
        throwsA(
          isA<PartnerActionException>().having(
            (e) => e.code,
            'code',
            'PARTNER_PENDING',
          ),
        ),
      );
    },
  );
}
