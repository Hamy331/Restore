import 'package:restore/features/notifications/models/notification_settings.dart';

class NotificationSettingsState {
  const NotificationSettingsState({
    this.settings,
    this.failed = false,
    this.saving = const {},
  });
  final NotificationSettings? settings;
  final bool failed;
  final Set<PushCategory> saving;
}
