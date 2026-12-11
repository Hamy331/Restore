import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/features/notifications/repositories/notification_repository.dart';
import 'package:restore/features/notifications/models/notification_settings.dart';
import 'package:restore/core/config/app_environment.dart';
import 'notification_settings_state.dart';

class NotificationSettingsCubit extends Cubit<NotificationSettingsState> {
  NotificationSettingsCubit({NotificationRepository? repository})
    : _repository =
          repository ??
          (AppEnvironment.useMockData
              ? MockNotificationRepository()
              : ApiNotificationRepository()),
      super(const NotificationSettingsState());
  final NotificationRepository _repository;

  Future<void> load() async {
    emit(NotificationSettingsState(settings: state.settings));
    try {
      final settings = await _repository.getSettings();
      if (!isClosed) emit(NotificationSettingsState(settings: settings));
    } catch (_) {
      if (!isClosed) {
        emit(NotificationSettingsState(settings: state.settings, failed: true));
      }
    }
  }

  Future<void> toggle(PushCategory category, bool on) async {
    final before = state.settings;
    if (before == null || state.saving.contains(category)) return;
    emit(
      NotificationSettingsState(
        settings: before.copyWith(category, on),
        saving: {...state.saving, category},
      ),
    );
    try {
      final saved = await _repository.updateSetting(category, on);
      if (!isClosed) {
        emit(
          NotificationSettingsState(
            settings: saved,
            saving: {...state.saving}..remove(category),
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          NotificationSettingsState(
            settings: before,
            saving: {...state.saving}..remove(category),
          ),
        );
      }
      rethrow;
    }
  }
}
