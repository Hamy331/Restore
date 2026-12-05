import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/modules/partner_posters/bloc/poster_editor_cubit.dart';
import 'package:restore/modules/partner_posters/models/partner_poster.dart';
import 'package:restore/modules/partner_posters/repositories/partner_poster_repository.dart';
import 'package:restore/modules/partner_posters/views/poster_editor/poster_editor_view.dart';
import 'package:restore/modules/partner_posters/views/partner_posters/partner_posters_view.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  double width = 420,
}) async {
  tester.view.physicalSize = Size(width, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: home,
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  testWidgets('lists posters with status, reject reason, filters and stop', (
    tester,
  ) async {
    await _pump(
      tester,
      PartnerPostersView(
        repository: MockPartnerPosterRepository(latency: Duration.zero),
      ),
    );
    expect(find.text('Poster Đối tác'), findsOneWidget);
    expect(find.byKey(const ValueKey('poster-quota-slots')), findsOneWidget);
    expect(find.text('Tuần lễ điện thoại giảm tới 20%'), findsOneWidget);
    expect(find.text('Thu cũ đổi mới'), findsOneWidget);
    expect(find.textContaining('Quá nhiều chữ trên ảnh'), findsOneWidget);
    expect(find.text('Sửa và gửi lại'), findsNothing);

    await tester.ensureVisible(
      find.byKey(const ValueKey('poster-filter-rejected')),
    );
    await tester.tap(find.byKey(const ValueKey('poster-filter-rejected')));
    await tester.pump();
    expect(find.text('Tuần lễ điện thoại giảm tới 20%'), findsNothing);
    expect(find.text('Thu cũ đổi mới'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('poster-filter-all')));
    await tester.tap(find.byKey(const ValueKey('poster-filter-all')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('poster-stop-poster-running')));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.byKey(const ValueKey('poster-stop-confirm')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Đã dừng'), findsWidgets);
    expect(
      find.byKey(const ValueKey('poster-stop-poster-running')),
      findsNothing,
    );
    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'expired Professional shows activation and preserves history and stop at 360px',
    (tester) async {
      await _pump(
        tester,
        PartnerPostersView(
          repository: MockPartnerPosterRepository(
            latency: Duration.zero,
            isPartner: false,
          ),
        ),
        width: 360,
      );
      expect(find.text('Poster dành cho Đối tác RoundStore'), findsOneWidget);
      expect(find.text('Đối tác RoundStore'), findsOneWidget);
      expect(find.text('Tuần lễ điện thoại giảm tới 20%'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('poster-stop-poster-running')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('poster-edit-poster-running')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('poster-create')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'admin-disabled posters show a clear message and retain history',
    (tester) async {
      await _pump(
        tester,
        PartnerPostersView(
          repository: MockPartnerPosterRepository(
            latency: Duration.zero,
            monthlyLimit: 0,
          ),
        ),
      );
      expect(
        find.textContaining('Tính năng thuê poster hiện đang tạm dừng'),
        findsOneWidget,
      );
      expect(find.text('Tuần lễ điện thoại giảm tới 20%'), findsOneWidget);
      expect(find.byKey(const ValueKey('poster-create')), findsNothing);
      expect(
        find.byKey(const ValueKey('poster-edit-poster-running')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('editor shows errors when sending an empty poster', (
    tester,
  ) async {
    await _pump(
      tester,
      PosterEditorView(
        args: PosterEditorArgs(
          overview: (await tester.runAsync(
            () =>
                MockPartnerPosterRepository(latency: Duration.zero).overview(),
          ))!,
          repository: MockPartnerPosterRepository(latency: Duration.zero),
        ),
      ),
    );
    expect(find.text('Thuê poster'), findsOneWidget);
    expect(find.textContaining('7 ngày'), findsWidgets);
    await tester.tap(find.textContaining('Gửi duyệt ·'));
    await tester.pump();
    expect(find.text('Hãy chọn ảnh poster.'), findsOneWidget);
    expect(find.text('Hãy nhập tên chương trình.'), findsOneWidget);

    await tester.tap(find.text('Mở một tin'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.textContaining('Gửi duyệt ·'));
    await tester.pump();
    expect(find.text('Hãy chọn tin.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('editor sends a cropped poster and respects poster slots', () async {
    final repository = MockPartnerPosterRepository(
      latency: Duration.zero,
      posters: [],
      credits: 2000,
    );
    final png = Uint8List.fromList([1, 2, 3]);
    final overview = await repository.overview();
    PosterEditorCubit editor() =>
        PosterEditorCubit(repository: repository, overview: overview);

    final cubit = editor()..setTitle('Sale 11.11');
    expect(cubit.state.valid(DateTime.now()), isFalse);
    cubit.setImage(png, source: png);
    expect(cubit.state.valid(DateTime.now()), isTrue);
    cubit.setDays(14);
    cubit.setDays(30);
    expect(cubit.state.days, 14);

    final first = await cubit.submit();
    expect(first, isA<PosterSubmitted>());
    expect(
      (first! as PosterSubmitted).poster.state,
      PartnerPosterState.pending,
    );

    final second = editor()
      ..setTitle('Sale 2')
      ..setImage(png);
    expect(await second.submit(), isA<PosterSubmitted>());

    final third = editor()
      ..setTitle('Sale 3')
      ..setImage(png);
    final full = await third.submit();
    expect((full! as PosterSubmitFailed).code, 'POSTER_ACTIVE_LIMIT');

    // hẹn sau khi hai poster kia kết thúc thì còn suất
    third.setStartsAt(DateTime.now().add(const Duration(days: 14)));
    expect(await third.submit(), isA<PosterSubmitted>());
  });
}
