import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/blocs/language/language_bloc.dart';
import '../../../../core/blocs/language/language_event.dart';
import '../../../../core/blocs/language/language_state.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../widgets/settings_group.dart';
import '../settings/settings_view.dart';

/// Cài đặt > Ngôn ngữ ứng dụng
class LanguageSettingsMobileView extends StatelessWidget {
  const LanguageSettingsMobileView({super.key});

  /// Tên ngôn ngữ luôn viết bằng chính ngôn ngữ đó
  static const _languages = {'vi': 'Tiếng Việt', 'en': 'English'};

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<LanguageBloc, LanguageState>(
        listener: (context, state) {
          if (state.saveFailed) {
            TSnackBarHelper.showError(
              context,
              message: AppLocalizations.of(context)!.settingsLanguageError,
            );
          }
        },
        builder: (context, state) {
          final l = AppLocalizations.of(context)!;
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: settingsAppBar(context, l.settingsLanguage),
            body: SettingsPageBody(
              children: [
                SettingsGroup(
                  tiles: [
                    for (final entry in _languages.entries)
                      SettingsTile(
                        title: entry.value,
                        selected: state.locale.languageCode == entry.key,
                        onTap: () => context.read<LanguageBloc>().add(
                          ChangeLanguage(Locale(entry.key)),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
                  child: Text(
                    l.settingsLanguageHint,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
}
