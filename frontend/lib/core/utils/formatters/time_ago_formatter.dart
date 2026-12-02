import 'package:intl/intl.dart';
import 'package:restore/l10n/app_localizations.dart';

/// Hiển thị thời gian tương đối: "Vừa xong", "5 phút trước", "2 ngày trước"
class TimeAgoFormatter {
  TimeAgoFormatter._();

  static String format(DateTime time, AppLocalizations l10n, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(time);
    if (diff.inMinutes < 1) return l10n.timeJustNow;
    if (diff.inHours < 1) return l10n.timeMinutesAgo(diff.inMinutes);
    if (diff.inDays < 1) return l10n.timeHoursAgo(diff.inHours);
    return l10n.timeDaysAgo(diff.inDays);
  }

  /// Thời gian của thông báo: dưới 24 giờ như [format] ("5 giờ trước"), trong 7 ngày
  /// hiện thứ và ngày ("Thứ 2, 30/11"), từ 7 ngày trở đi thì "7 ngày trước"
  static String notification(
    DateTime time,
    AppLocalizations l10n, {
    DateTime? now,
  }) {
    final diff = (now ?? DateTime.now()).difference(time);
    if (diff.inDays < 1 || diff.inDays >= 7) {
      return format(time, l10n, now: now);
    }
    final local = time.toLocal();
    final date = l10n.localeName.startsWith('vi')
        ? DateFormat('dd/MM').format(local)
        // en_US có sẵn trong intl, không cần nạp dữ liệu locale
        : DateFormat.MMMd('en_US').format(local);
    return l10n.timeWeekdayDate('${local.weekday}', date);
  }
}
