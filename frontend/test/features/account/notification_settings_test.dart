import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/features/account/views/settings/notification_settings_view.dart';
import 'package:restore/features/account/views/settings/settings_view.dart';
import 'package:restore/features/notifications/models/notification_settings.dart';
import 'package:restore/features/notifications/repositories/notification_repository.dart';
import '../feeds/feeds_test.dart' show host;

/// Repo giả: chỉ có phần cài đặt push; [failSave] để thử lưu lỗi
class _FakeRepository implements NotificationRepository {
  _FakeRepository({this.failSave = false});

  final bool failSave;
  NotificationSettings settings = const NotificationSettings({
    PushCategory.listing: false,
  });
  final saved = <(PushCategory, bool)>[];

  @override
  Future<NotificationSettings> getSettings() async => settings;

  @override
  Future<NotificationSettings> updateSetting(
    PushCategory category,
    bool on,
  ) async {
    saved.add((category, on));
    if (failSave) throw Exception('offline');
    return settings = settings.copyWith(category, on);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

bool _switchOf(WidgetTester tester, PushCategory category) => tester
    .widget<Switch>(
      find.descendant(
        of: find.byKey(ValueKey('notif-${category.apiValue}')),
        matching: find.byType(Switch),
      ),
    )
    .value;

void main() {
  testWidgets('settings page lists notifications and language', (tester) async {
    await tester.pumpWidget(host(const Locale('en'), const SettingsView()));
    expect(find.text('Settings'), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-notifications')), findsOne);
    expect(find.byKey(const ValueKey('settings-language')), findsOne);
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('notification categories load, toggle and save', (tester) async {
    final repository = _FakeRepository();
    await tester.pumpWidget(
      host(
        const Locale('en'),
        NotificationSettingsView(
          repository: repository,
          blockedOnDevice: () async => false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('notif-device-blocked')), findsNothing);
    expect(_switchOf(tester, PushCategory.chat), isTrue);
    expect(_switchOf(tester, PushCategory.listing), isFalse);

    await tester.tap(find.byKey(const ValueKey('notif-chat')));
    await tester.pumpAndSettle();
    expect(repository.saved, [(PushCategory.chat, false)]);
    expect(_switchOf(tester, PushCategory.chat), isFalse);
  });

  testWidgets('failed save restores the switch; blocked device shows notice', (
    tester,
  ) async {
    final repository = _FakeRepository(failSave: true);
    await tester.pumpWidget(
      host(
        const Locale('vi'),
        NotificationSettingsView(
          repository: repository,
          blockedOnDevice: () async => true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('notif-device-blocked')), findsOneWidget);
    expect(find.text('Tin nhắn'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('notif-wallet')));
    await tester.pumpAndSettle();
    expect(repository.saved, [(PushCategory.wallet, false)]);
    expect(_switchOf(tester, PushCategory.wallet), isTrue);
    // Toast lỗi tự tắt sau 3 giây
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });
}
