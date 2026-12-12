import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/chat/models/chat_models.dart';

void main() {
  test(
    'chat presence shows online and elapsed hours from server timestamp',
    () {
      final now = DateTime.now();
      final online = ChatPerson(
        id: 'a',
        fullName: 'Minh Anh',
        lastActiveAt: now.subtract(const Duration(seconds: 30)),
      );
      final offline = ChatPerson(
        id: 'b',
        fullName: 'Huy',
        lastActiveAt: now.subtract(const Duration(hours: 4, minutes: 5)),
      );
      final vi = lookupAppLocalizations(const Locale('vi'));
      final en = lookupAppLocalizations(const Locale('en'));
      expect(activityLabel(online, vi), 'Đang hoạt động');
      expect(activityLabel(offline, vi), 'Hoạt động 4 giờ trước');
      expect(activityLabel(online, en), 'Active now');
      expect(activityLabel(offline, en), 'Active 4 hours ago');
    },
  );
}
