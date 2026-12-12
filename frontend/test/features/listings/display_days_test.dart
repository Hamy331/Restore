import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/account/bloc/account_listings/account_listings_cubit.dart';
import 'package:restore/features/listings/models/display_pricing.dart';
import 'package:restore/features/listings/models/listing_draft.dart';
import 'package:restore/features/listings/models/posting_quota.dart';
import 'package:restore/features/listings/widgets/display_days_sheet.dart';
import '../../support/fake_account_listings_repository.dart';

const _phones = CategoryPostingQuota(
  categoryId: 'phones',
  used: 0,
  limit: 1,
  displayDays: 60,
  dayPacks: [
    DisplayDayPack(days: 15, vnd: 7000, credits: 7000),
    DisplayDayPack(days: 30, vnd: 12000, credits: 12000),
  ],
);

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  group('DisplayPricing (khớp backend display-pricing.ts)', () {
    test('chỉ nhận mốc 15 / 30 ngày, bỏ mốc cũ', () {
      final pricing = DisplayPricing.fromJson({
        'displayDays': 66,
        'packs': [
          {'days': 60, 'vnd': 20000},
          {'days': 30, 'vnd': 12000, 'credits': 11160},
          {'days': 15, 'vnd': 7000, 'credits': 6510},
        ],
        'extendDiscountPercent': 7,
      });
      expect(pricing.displayDays, 66);
      expect(pricing.packs.map((pack) => pack.days), [15, 30]);
      expect(pricing.creditsFor(15), 6510);
      expect(pricing.creditsFor(30), 11160);
      expect(pricing.creditsFor(60), isNull);
      expect(pricing.creditsFor(7), isNull);
    });

    test('giá chuyên mục được ưu tiên, giảm theo gói và làm tròn lên', () {
      const pricing = DisplayPricing(
        extendDiscountPercent: 7,
        packs: [DisplayDayPack(days: 30, vnd: 6000)],
      );
      // 7.000 × 93% = 6.510; 12.345 × 93% = 11.480,85 → 11.481
      const packs = [
        DisplayDayPack(days: 15, vnd: 7000),
        DisplayDayPack(days: 30, vnd: 12345),
      ];
      expect(pricing.creditsFor(15, categoryPacks: packs), 6510);
      expect(pricing.creditsFor(30, categoryPacks: packs), 11481);
      // Chuyên mục chưa có bảng mốc thì dùng mốc mặc định
      expect(pricing.creditsFor(30, categoryPacks: const []), 5580);
      expect(pricing.creditsFor(15, categoryPacks: const []), isNull);
    });

    test('quota chuyên mục đọc mốc 15 / 30 ngày từ API', () {
      final rule = CategoryPostingQuota.fromJson({
        'categoryId': 'electronics',
        'used': 0,
        'limit': 2,
        'displayDays': 72,
        'dayPacks': [
          {'days': 30, 'vnd': 12000, 'credits': 10800, 'discountPercent': 10},
          {'days': 15, 'vnd': 7000, 'credits': 6300, 'discountPercent': 10},
        ],
      });
      expect(rule.displayDays, 72);
      expect(rule.dayPacks.map((pack) => pack.credits), [6300, 10800]);
    });
  });

  test('tin nháp chỉ gửi ngày bắt đầu (UTC), không gửi số ngày', () {
    final start = DateTime.utc(2026, 11, 20, 1);
    final payload = ListingDraft(
      categoryId: 'phones',
      displayDays: 45,
      startsAt: start,
    ).toPayload(category: null);
    expect(payload.containsKey('displayDays'), isFalse);
    expect(payload['startsAt'], '2026-11-20T01:00:00.000Z');
    final empty = const ListingDraft().toPayload(category: null);
    expect(empty['startsAt'], isNull);
  });

  testWidgets('gia hạn: chọn +30 ngày thì hiện giá mốc và trả lựa chọn', (
    tester,
  ) async {
    final now = DateTime(2026, 11, 11, 9);
    DisplayDaysChoice? result;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await Navigator.of(context).push<DisplayDaysChoice>(
                MaterialPageRoute(
                  builder: (_) => Scaffold(
                    body: SingleChildScrollView(
                      child: DisplayDaysPicker(
                        mode: DisplayDaysMode.extend,
                        rule: _phones,
                        pricing: const DisplayPricing(),
                        walletAvailable: 50000,
                        currentEnd: now.add(const Duration(days: 10)),
                        now: now,
                      ),
                    ),
                  ),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.text('+15 ngày'), findsOneWidget);
    expect(find.text('+60 ngày'), findsNothing);
    await tester.tap(find.text('+30 ngày'));
    await tester.pump();
    expect(find.text('Gia hạn · 12.000 xu'), findsOneWidget);
    await tester.tap(find.text('Gia hạn · 12.000 xu'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(result?.days, 30);
    expect(tester.takeException(), isNull);
  });

  testWidgets('gia hạn: hạn hiện tại từ API (UTC) hiện theo giờ máy', (
    tester,
  ) async {
    final now = DateTime(2026, 11, 11, 9);
    // Giờ UTC sát nửa đêm: ngày theo giờ máy có thể khác ngày UTC
    final end = DateTime.utc(2026, 12, 4, 21, 5);
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push<DisplayDaysChoice>(
              MaterialPageRoute(
                builder: (_) => Scaffold(
                  body: SingleChildScrollView(
                    child: DisplayDaysPicker(
                      mode: DisplayDaysMode.extend,
                      rule: _phones,
                      pricing: const DisplayPricing(),
                      walletAvailable: 50000,
                      currentEnd: end,
                      now: now,
                    ),
                  ),
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final day = DateFormat('dd/MM/yyyy').format(end.toLocal());
    expect(find.text('Đang hiển thị đến $day'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('đăng tin: thời hạn theo gói, không bán thêm ngày', (
    tester,
  ) async {
    final now = DateTime(2026, 11, 11, 9);
    await tester.pumpWidget(
      _app(
        DisplayDaysPicker(
          mode: DisplayDaysMode.posting,
          rule: _phones,
          pricing: const DisplayPricing(),
          walletAvailable: 0,
          now: now,
        ),
      ),
    );
    await tester.pump();
    expect(
      find.text('Gói của bạn hiển thị tin 60 ngày, mọi chuyên mục.'),
      findsOneWidget,
    );
    expect(find.text('Xong'), findsOneWidget);
    expect(find.text('+15 ngày'), findsNothing);
    expect(find.text('+30 ngày'), findsNothing);
    expect(find.textContaining('xu'), findsNothing);
  });

  test('cubit gửi số ngày gia hạn', () async {
    final repository = FakeAccountListingsRepository();
    final cubit = AccountListingsCubit(repository);
    await cubit.extend('101', 30);
    expect(repository.extended, [('101', 30)]);
    await cubit.close();
  });
}
