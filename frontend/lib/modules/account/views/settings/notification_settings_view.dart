import 'package:flutter/material.dart';
import 'package:restore/core/config/app_environment.dart';
import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:restore/modules/notifications/models/notification_settings.dart';
import 'package:restore/modules/notifications/repositories/notification_repository.dart';
import 'package:restore/modules/notifications/services/push_messaging_service.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../l10n/app_localizations.dart';
import '../../widgets/settings_group.dart';
import 'settings_view.dart';

/// Cài đặt > Thông báo: bật / tắt thông báo đẩy theo nhóm.
///
/// Tắt một nhóm chỉ ngừng push lên máy; thông báo vẫn có trong tab Thông báo.
/// Thiết bị đang chặn thông báo của app thì hiện dòng nhắc bật lại.
class NotificationSettingsView extends StatefulWidget {
  const NotificationSettingsView({
    this.repository,
    this.blockedOnDevice,
    super.key,
  });

  final NotificationRepository? repository;

  /// Test: thay việc hỏi quyền thông báo của thiết bị
  final Future<bool> Function()? blockedOnDevice;

  @override
  State<NotificationSettingsView> createState() =>
      _NotificationSettingsViewState();
}

class _NotificationSettingsViewState extends State<NotificationSettingsView> {
  late final NotificationRepository _repository =
      widget.repository ??
      (AppEnvironment.useMockData
          ? MockNotificationRepository()
          : ApiNotificationRepository());

  NotificationSettings? _settings;
  bool _failed = false, _blocked = false;

  /// Nhóm đang lưu (tắt công tắc đó cho tới khi xong)
  final _saving = <PushCategory>{};

  @override
  void initState() {
    super.initState();
    _load();
    (widget.blockedOnDevice ?? PushMessagingService.isBlockedOnDevice)().then((
      blocked,
    ) {
      if (mounted) setState(() => _blocked = blocked);
    });
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final settings = await _repository.getSettings();
      if (mounted) setState(() => _settings = settings);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _toggle(PushCategory category, bool on) async {
    final before = _settings;
    if (before == null || _saving.contains(category)) return;
    // Đổi ngay trên màn hình, lỗi thì trả lại
    setState(() {
      _settings = before.copyWith(category, on);
      _saving.add(category);
    });
    try {
      final saved = await _repository.updateSetting(category, on);
      if (mounted) setState(() => _settings = saved);
    } catch (_) {
      if (!mounted) return;
      setState(() => _settings = before);
      TSnackBarHelper.showError(
        context,
        message: AppLocalizations.of(context)!.notifSettingsSaveFailed,
      );
    } finally {
      if (mounted) setState(() => _saving.remove(category));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final settings = _settings;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: settingsAppBar(context, l.settingsNotifications),
      body: SettingsPageBody(
        children: [
          if (_blocked) ...[
            _DeviceBlockedNotice(message: l.notifSettingsDeviceOff),
            const SizedBox(height: 16),
          ],
          if (settings == null && _failed)
            _LoadFailed(message: l.notifSettingsLoadFailed, onRetry: _load)
          else if (settings == null)
            const Padding(
              padding: EdgeInsets.only(top: 48),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            SettingsGroup(
              tiles: [
                for (final item in _categories(l))
                  SettingsTile(
                    tileKey: ValueKey('notif-${item.category.apiValue}'),
                    icon: item.icon,
                    title: item.title,
                    subtitle: item.hint,
                    switchValue: settings.isOn(item.category),
                    onSwitch: _saving.contains(item.category)
                        ? null
                        : (on) => _toggle(item.category, on),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
              child: Text(
                l.notifSettingsIntro,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static List<_Category> _categories(AppLocalizations l) => [
    _Category(
      PushCategory.chat,
      AppIcons.chat,
      l.notifCatChat,
      l.notifCatChatHint,
    ),
    _Category(
      PushCategory.listing,
      AppIcons.listings,
      l.notifCatListing,
      l.notifCatListingHint,
    ),
    _Category(
      PushCategory.activity,
      AppIcons.favorite,
      l.notifCatActivity,
      l.notifCatActivityHint,
    ),
    _Category(
      PushCategory.wallet,
      AppIcons.coin,
      l.notifCatWallet,
      l.notifCatWalletHint,
    ),
    _Category(
      PushCategory.system,
      AppIcons.posterPromo,
      l.notifCatSystem,
      l.notifCatSystemHint,
    ),
  ];
}

class _Category {
  const _Category(this.category, this.icon, this.title, this.hint);
  final PushCategory category;
  final IconData icon;
  final String title, hint;
}

class _DeviceBlockedNotice extends StatelessWidget {
  const _DeviceBlockedNotice({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('notif-device-blocked'),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.warning.withValues(alpha: .1),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.warning.withValues(alpha: .35)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(AppIcons.info, size: 20, color: AppColors.warning),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(fontSize: 13, height: 1.4),
          ),
        ),
      ],
    ),
  );
}

class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 48),
    child: Column(
      children: [
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: onRetry,
          child: Text(AppLocalizations.of(context)!.retry),
        ),
      ],
    ),
  );
}
