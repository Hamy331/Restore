import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/features/account/bloc/notification_settings/notification_settings_cubit.dart';
import 'package:flutter/material.dart';
import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:restore/features/notifications/models/notification_settings.dart';
import 'package:restore/features/notifications/repositories/notification_repository.dart';
import 'package:restore/features/notifications/services/push_messaging_service.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../l10n/app_localizations.dart';
import '../../widgets/settings_group.dart';
import 'settings_view.dart';

/// Cài đặt > Thông báo: bật / tắt thông báo đẩy theo nhóm.
///
/// Tắt một nhóm chỉ ngừng push lên máy; thông báo vẫn có trong tab Thông báo.
/// Thiết bị đang chặn thông báo của app thì hiện dòng nhắc bật lại.
class NotificationSettingsView extends StatelessWidget {
  const NotificationSettingsView({
    this.repository,
    this.blockedOnDevice,
    super.key,
  });

  final NotificationRepository? repository;

  /// Test: thay việc hỏi quyền thông báo của thiết bị
  final Future<bool> Function()? blockedOnDevice;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => NotificationSettingsCubit(repository: repository)..load(),
    child: _NotificationSettingsViewBody(blockedOnDevice: blockedOnDevice),
  );
}

class _NotificationSettingsViewBody extends StatefulWidget {
  const _NotificationSettingsViewBody({required this.blockedOnDevice});
  final Future<bool> Function()? blockedOnDevice;
  @override
  State<_NotificationSettingsViewBody> createState() =>
      _NotificationSettingsViewState();
}

class _NotificationSettingsViewState
    extends State<_NotificationSettingsViewBody> {
  bool _blocked = false;

  @override
  void initState() {
    super.initState();
    (widget.blockedOnDevice ?? PushMessagingService.isBlockedOnDevice)().then((
      blocked,
    ) {
      if (mounted) setState(() => _blocked = blocked);
    });
  }

  Future<void> _toggle(PushCategory category, bool on) async {
    try {
      await context.read<NotificationSettingsCubit>().toggle(category, on);
    } catch (_) {
      if (!mounted) return;
      TSnackBarHelper.showError(
        context,
        message: AppLocalizations.of(context)!.notifSettingsSaveFailed,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final state = context.watch<NotificationSettingsCubit>().state;
    final settings = state.settings;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: settingsAppBar(context, l.settingsNotifications),
      body: SettingsPageBody(
        children: [
          if (_blocked) ...[
            _DeviceBlockedNotice(message: l.notifSettingsDeviceOff),
            const SizedBox(height: 16),
          ],
          if (settings == null && state.failed)
            _LoadFailed(
              message: l.notifSettingsLoadFailed,
              onRetry: context.read<NotificationSettingsCubit>().load,
            )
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
                    onSwitch: state.saving.contains(item.category)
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
      AppIcons.megaphone,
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
