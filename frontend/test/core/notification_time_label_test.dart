import 'package:flutter_test/flutter_test.dart';
import 'package:restore/core/utils/formatters/time_ago_formatter.dart';
import 'package:restore/l10n/app_localizations_en.dart';
import 'package:restore/l10n/app_localizations_vi.dart';

void main() {
  // Thứ 4, 02/12/2026 lúc 15:00 giờ máy
  final now = DateTime(2026, 12, 2, 15);
  final vi = AppLocalizationsVi();
  final en = AppLocalizationsEn();
  String label(DateTime time, [dynamic l10n]) =>
      TimeAgoFormatter.notification(time, l10n ?? vi, now: now);

  test('dưới 24 giờ hiện phút / giờ, kể cả khi đã sang ngày hôm trước', () {
    expect(label(now.subtract(const Duration(seconds: 20))), 'Vừa xong');
    expect(label(now.subtract(const Duration(minutes: 5))), '5 phút trước');
    expect(label(DateTime(2026, 12, 1, 18)), '21 giờ trước');
    expect(
      label(now.subtract(const Duration(hours: 23, minutes: 59))),
      '23 giờ trước',
    );
  });

  test('từ 24 giờ tới dưới 7 ngày hiện thứ và ngày', () {
    expect(label(now.subtract(const Duration(hours: 24))), 'Thứ 3, 01/12');
    expect(label(DateTime(2026, 11, 30, 9)), 'Thứ 2, 30/11');
    expect(label(DateTime(2026, 11, 29, 9)), 'Chủ nhật, 29/11');
    expect(label(DateTime(2026, 11, 26, 16)), 'Thứ 5, 26/11');
    expect(label(DateTime(2026, 11, 30, 9), en), 'Mon, Nov 30');
  });

  test('từ 7 ngày trở đi hiện số ngày trước', () {
    expect(label(now.subtract(const Duration(days: 7))), '7 ngày trước');
    expect(label(DateTime(2026, 11, 20, 9)), '12 ngày trước');
  });
}
