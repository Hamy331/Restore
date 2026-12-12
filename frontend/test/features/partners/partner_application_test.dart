import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/theme/theme.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/data/models/partner_policy.dart';
import 'package:restore/features/partners/models/my_partner.dart';
import 'package:restore/features/partners/repositories/partner_program_repository.dart';
import 'package:restore/features/partners/views/partner_program/partner_program_mobile_view.dart';
import 'package:restore/features/partners/views/partner_program/partner_program_view.dart';
import 'package:restore/features/professional/models/professional.dart';

import '../feeds/feeds_test.dart' show host;
import '../../fakes/partners/mock_partner_program_repository.dart';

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
      find.text('Bạn chưa có gói Business trả phí còn hạn'),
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

  test('kết quả dự kiến sau 2 ngày làm việc, bỏ qua cuối tuần', () {
    // Gửi thứ Bảy 05/12/2026: duyệt thứ Hai, thứ Ba, có kết quả trước thứ Tư
    expect(
      partnerReviewDeadline(DateTime(2026, 12, 5, 10)),
      DateTime(2026, 12, 9),
    );
    // Gửi thứ Hai 07/12: duyệt thứ Ba, thứ Tư, có kết quả trước thứ Năm
    expect(
      partnerReviewDeadline(DateTime(2026, 12, 7, 9)),
      DateTime(2026, 12, 10),
    );
  });

  final professional = ProfessionalAccess(
    status: ProfessionalStatus.active,
    active: true,
    endsAt: DateTime(2027, 3, 5),
  );
  const application = PartnerApplication(
    businessName: 'Hộ kinh doanh Minh Anh',
    taxCode: '0312345678',
    documentUrls: ['mock.jpg'],
    policy: PartnerPolicy(warrantyMonths: 3, returnDays: 7),
    rejectNote: 'Ảnh giấy phép bị mờ',
  );

  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = find.byKey(ValueKey(key));
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> pumpPartner(WidgetTester tester, MyPartner partner) async {
    tester.view.physicalSize = const Size(420, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      host(
        const Locale('vi'),
        PartnerProgramView(
          repository: MockPartnerProgramRepository(initial: partner),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Đ1 → Đ2 → Đ3: thiếu giấy tờ thì không sang bước 2', (
    tester,
  ) async {
    await pumpPartner(
      tester,
      MyPartner(
        professional: professional,
        termsVersion: partnerTermsVersion,
        canApply: true,
      ),
    );
    expect(find.text('Còn hạn đến 05/03/2027'), findsOneWidget);
    expect(
      find.text('Cam kết bảo hành, đổi trả theo chính sách RoundStore'),
      findsOneWidget,
    );
    await tapKey(tester, 'partner-see-benefits');
    expect(find.text('Quyền lợi của Đối tác'), findsOneWidget);
    await tapKey(tester, 'partner-start');
    expect(find.text('Bước 1/2'), findsOneWidget);
    await tapKey(tester, 'partner-continue');
    expect(find.text('Hãy nhập tên doanh nghiệp.'), findsOneWidget);
    expect(find.text('Hãy thêm ít nhất 1 ảnh giấy phép.'), findsOneWidget);
    expect(find.text('Bước 1/2'), findsOneWidget);
  });

  testWidgets('desktop: trang gốc /partner có nút quay lại từ bước 2', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final router = GoRouter(
      initialLocation: '/partner',
      routes: [
        GoRoute(
          path: '/partner',
          builder: (_, _) => Scaffold(
            body: PartnerProgramView(
              repository: MockPartnerProgramRepository(
                initial: MyPartner(
                  professional: professional,
                  termsVersion: partnerTermsVersion,
                  canApply: true,
                ),
              ),
            ),
          ),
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
    // Bước đầu là trang gốc của menu: không có nút quay lại
    expect(find.byIcon(AppIcons.back), findsNothing);
    await tapKey(tester, 'partner-see-benefits');
    expect(find.byIcon(AppIcons.back), findsOneWidget);
    await tester.tap(find.byIcon(AppIcons.back));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('partner-see-benefits')), findsOneWidget);
  });

  testWidgets('bị từ chối: xem lý do, sửa và gửi lại thì sang Đã gửi', (
    tester,
  ) async {
    await pumpPartner(
      tester,
      MyPartner(
        state: PartnerState.rejected,
        professional: professional,
        termsVersion: partnerTermsVersion,
        application: application,
        canApply: true,
      ),
    );
    expect(find.textContaining('Ảnh giấy phép bị mờ'), findsOneWidget);
    await tapKey(tester, 'partner-resubmit');
    // Điền sẵn từ hồ sơ cũ
    expect(find.text('Hộ kinh doanh Minh Anh'), findsOneWidget);
    expect(find.byKey(const ValueKey('partner-document-0')), findsOneWidget);
    await tapKey(tester, 'partner-continue');
    expect(find.text('Bước 2/2'), findsOneWidget);
    expect(
      find.text('RoundStore hỗ trợ giải quyết khi có khiếu nại'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Phối hợp với RoundStore khi người mua khiếu nại.'),
      findsOneWidget,
    );
    await tapKey(tester, 'partner-submit');
    expect(find.text('Hãy đồng ý cam kết trước khi gửi.'), findsOneWidget);
    await tapKey(tester, 'partner-accept-terms');
    await tapKey(tester, 'partner-submit');
    expect(find.byKey(const ValueKey('partner-step-sent')), findsOneWidget);
    expect(find.text('RoundStore đang duyệt'), findsOneWidget);
  });

  testWidgets(
    'được duyệt: Đ6 có lối tắt, Xong là nút chính, sửa được chính sách',
    (tester) async {
      await pumpPartner(
        tester,
        MyPartner(
          state: PartnerState.approved,
          professional: professional,
          businessActive: true,
          termsVersion: partnerTermsVersion,
          application: application,
        ),
      );
      expect(find.text('Bạn là Đối tác RoundStore'), findsOneWidget);
      expect(find.text('Xem trang cá nhân'), findsNothing);
      expect(
        find.ancestor(
          of: find.text('Xong'),
          matching: find.byType(AppPrimaryActionButton),
        ),
        findsOneWidget,
      );
      await tapKey(tester, 'partner-edit-policy');
      expect(find.byKey(const ValueKey('partner-policy-card')), findsOneWidget);
    },
  );

  testWidgets('tạm ẩn vì hết gói Business: mời mua gói, không sửa chính sách', (
    tester,
  ) async {
    await pumpPartner(
      tester,
      MyPartner(
        state: PartnerState.suspended,
        graceEndsAt: DateTime.now().add(const Duration(days: 10)),
        professional: professional,
        termsVersion: partnerTermsVersion,
        application: application,
      ),
    );
    expect(find.byKey(const ValueKey('partner-open-plans')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('partner-renew-professional')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('partner-edit-policy')), findsNothing);
  });
}
