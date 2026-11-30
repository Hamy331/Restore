import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/modules/account/bloc/account_listings/account_listings_cubit.dart';
import 'package:restore/modules/listings/models/display_pricing.dart';
import 'package:restore/modules/listings/models/listing_draft.dart';
import 'package:restore/modules/listings/models/posting_quota.dart';
import 'package:restore/modules/listings/widgets/display_days_sheet.dart';
import 'support/fake_account_listings_repository.dart';

const _phones = CategoryPostingQuota(
  categoryId: 'phones',
  used: 0,
  limit: 1,
  displayDays: 30,
  maxDisplayDays: 120,
  dayPackCredits: 15,
  dayPacks: [
    DisplayDayPack(days: 30, vnd: 15000),
    DisplayDayPack(days: 60, vnd: 27000),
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
    const personal = DisplayPricing();

    test('giá theo ngày không áp ưu đãi mốc viết cứng', () {
      expect(personal.extraDaysCredits(7, 15), 4);
      expect(personal.extraDaysCredits(30, 15), 15);
      expect(personal.extraDaysCredits(90, 15), 45);
      expect(personal.extraDaysCredits(30, 8), 8);
      expect(personal.extraDaysCredits(1, 3), 1);
      expect(personal.extraDaysCredits(0, 15), 0);
      expect(personal.packSaving(30, 15), 0);
      expect(personal.extraDaysCredits(30, 0), 0);
      expect(personal.packFor(90), isNull);
    });

    test('gợi ý mốc khi số ngày lẻ đắt hơn hoặc bằng', () {
      expect(
        personal.suggestedPack(55, 120, 15, categoryPacks: _phones.dayPacks),
        const SuggestedDayPack(days: 60, credits: 27),
      );
      expect(personal.suggestedPack(30, 120, 15), isNull);
      // Mốc vượt quá tối đa của chuyên mục thì không gợi ý
      expect(personal.suggestedPack(85, 60, 8), isNull);
    });

    test('đọc JSON API cũ và bỏ mốc 90 ngày', () {
      final store = DisplayPricing.fromJson({
        'packs': [
          {'days': 60, 'discountPercent': 20},
          {'days': 30, 'discountPercent': 10},
          {'days': 90, 'discountPercent': 30},
        ],
        'freeDaysPercent': 200,
        'extendDiscountPercent': 30,
        'autoExtend': true,
      });
      expect(store.packs.first.days, 30);
      expect(store.packs.map((pack) => pack.days), [30, 60]);
      expect(store.autoExtend, isTrue);
      expect(store.extraDaysCredits(30, 15), 10);
    });

    test('giá VND riêng từng chuyên mục được giảm trước khi đổi sang xu', () {
      final pricing = DisplayPricing.fromJson({
        'packs': [
          {'days': 30, 'vnd': 99000},
          {'days': 60, 'vnd': 199000},
        ],
        'extendDiscountPercent': 7,
      });
      final rule = CategoryPostingQuota.fromJson({
        'categoryId': 'electronics',
        'used': 0,
        'limit': 2,
        'displayDays': 49,
        'maxDisplayDays': 180,
        'dayPackCredits': 13,
        'dayPacks': [
          {'days': 60, 'discountPercent': 17, 'vnd': 20555},
          {'days': 30, 'discountPercent': 0, 'vnd': 12345},
        ],
      });
      expect(rule.displayDays, 49);
      int quote(int days) => pricing.extraDaysCredits(
        days,
        rule.dayPackCredits,
        categoryPacks: rule.dayPacks,
      );
      expect(quote(30), 12);
      expect(quote(60), 20);
      expect(quote(7), 3);
      expect(quote(90), 35);
      expect(
        personal.extraDaysCredits(60, 15, categoryPacks: _phones.dayPacks),
        27,
      );
      expect(personal.packSaving(60, 15, categoryPacks: _phones.dayPacks), 3);
    });

    test('ngày miễn phí làm tròn xuống và không vượt thời hạn tối đa', () {
      const growing = DisplayPricing(freeDaysPercent: 110);
      const pro = DisplayPricing(freeDaysPercent: 120);
      expect(growing.freeDaysFor(45, maxDisplayDays: 180), 49);
      expect(pro.freeDaysFor(45, maxDisplayDays: 180), 54);
      expect(pro.freeDaysFor(45, maxDisplayDays: 50), 50);
    });
  });

  test('tin nháp gửi số ngày và ngày bắt đầu (UTC) lên backend', () {
    final start = DateTime.utc(2026, 11, 20, 1);
    final payload = ListingDraft(
      categoryId: 'phones',
      displayDays: 45,
      startsAt: start,
    ).toPayload(category: null);
    expect(payload['displayDays'], 45);
    expect(payload['startsAt'], '2026-11-20T01:00:00.000Z');
    final empty = const ListingDraft().toPayload(category: null);
    expect(empty['displayDays'], isNull);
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
                        walletAvailable: 50,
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
    // Còn 10 ngày, tối đa 120: chỉ có mốc 30 và 60 ngày, không có mốc 90.
    expect(find.text('+90 ngày'), findsNothing);
    await tester.tap(find.text('+30 ngày'));
    await tester.pump();
    expect(find.text('Gia hạn · 15 xu'), findsOneWidget);
    await tester.tap(find.text('Gia hạn · 15 xu'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(result?.days, 30);
    expect(tester.takeException(), isNull);
  });

  testWidgets('gia hạn: đã đủ tối đa thì báo không thêm được', (tester) async {
    final now = DateTime(2026, 11, 11, 9);
    await tester.pumpWidget(
      _app(
        DisplayDaysPicker(
          mode: DisplayDaysMode.extend,
          rule: _phones,
          pricing: const DisplayPricing(),
          walletAvailable: 50,
          currentEnd: now.add(const Duration(days: 120)),
          now: now,
        ),
      ),
    );
    await tester.pump();
    expect(
      find.text('Tin đã hiển thị tối đa 120 ngày, chưa gia hạn thêm được.'),
      findsOneWidget,
    );
  });

  testWidgets('đăng tin: mặc định số ngày miễn phí, không tính xu', (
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
    expect(find.text('Miễn phí 30 ngày'), findsOneWidget);
    expect(find.text('Xong'), findsOneWidget);
    await tester.tap(find.text('+60 ngày'));
    await tester.pump();
    // Mốc 60 ngày lấy trực tiếp giá 27.000đ của chuyên mục.
    expect(find.textContaining('27 xu'), findsWidgets);
  });

  test('cubit gửi số ngày gia hạn và công tắc tự gia hạn', () async {
    final repository = FakeAccountListingsRepository();
    final cubit = AccountListingsCubit(repository);
    await cubit.extend('101', 45);
    await cubit.setAutoExtend('101', true);
    expect(repository.extended, [('101', 45)]);
    expect(repository.autoExtended, [('101', true)]);
    await cubit.close();
  });
}
