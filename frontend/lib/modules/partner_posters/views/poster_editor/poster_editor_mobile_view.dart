import 'package:flutter/material.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';
import 'package:restore/shared/widgets/desktop/desktop_page_title.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/services/media_picker_service.dart';
import 'package:restore/shared/widgets/app_bottom_action_bar.dart';
import 'package:restore/shared/widgets/app_labeled_text_field.dart';

import '../../bloc/poster_editor_cubit.dart';
import 'package:intl/intl.dart';
import '../../utils/poster_labels.dart';
import 'widgets/poster_image_field.dart';
import 'widgets/poster_link_field.dart';
import 'widgets/poster_schedule_field.dart';
import 'widgets/poster_section.dart';

class PosterEditorMobileView extends StatefulWidget {
  const PosterEditorMobileView({super.key, this.picker});

  final MediaPickerService? picker;

  @override
  State<PosterEditorMobileView> createState() => _PosterEditorMobileViewState();
}

class _PosterEditorMobileViewState extends State<PosterEditorMobileView> {
  late final TextEditingController _title = TextEditingController(
    text: context.read<PosterEditorCubit>().state.title,
  );

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context)!;
    final result = await context.read<PosterEditorCubit>().submit();
    if (!mounted || result == null) return;
    switch (result) {
      case PosterSubmitted():
        context.pop(true);
      case PosterSubmitFailed(:final code, :final nextStartsAt):
        TSnackBarHelper.showError(
          context,
          message: code == 'POSTER_SLOT_FULL' && nextStartsAt != null
              ? l.spSlotFullNext(DateFormat('dd/MM/yyyy').format(nextStartsAt))
              : l.posterError(code),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return BlocBuilder<PosterEditorCubit, PosterEditorState>(
      builder: (context, state) {
        final cubit = context.read<PosterEditorCubit>();
        final editing = state.editing;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: isDesktopLayout(context)
              ? DesktopSectionBar(
                  title: state.editing ? l.spEditTitle : l.spNewTitle,
                  onBack: () => context.pop(false),
                )
              : AppBar(
                  backgroundColor: AppColors.background,
                  surfaceTintColor: Colors.transparent,
                  leading: IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    icon: const Icon(
                      AppIcons.close,
                      color: AppColors.textPrimary,
                    ),
                    onPressed: () => context.pop(false),
                  ),
                  centerTitle: true,
                  title: Text(state.editing ? l.spEditTitle : l.spNewTitle),
                ),
          bottomNavigationBar: AppBottomActionBar(
            key: const ValueKey('poster-submit'),
            primaryLabel: editing ? l.spSave : l.spSubmitPaid(state.price),
            primaryIcon: AppIcons.send,
            isLoading: state.submitting,
            onPrimary: state.submitting ? null : _submit,
          ),
          body: ListView(
            key: const ValueKey('poster-editor-list'),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              if (editing)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.warningBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    l.spEditPendingNote,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.warning,
                    ),
                  ),
                ),
              PosterSection(
                title: l.spImage,
                child: PosterImageField(picker: widget.picker),
              ),
              PosterSection(
                child: AppLabeledTextField(
                  key: const ValueKey('poster-title'),
                  label: l.spName,
                  isRequired: true,
                  controller: _title,
                  maxLength: 80,
                  hintText: l.spNameHint,
                  helperText: l.spNameHelper,
                  errorText: state.showErrors && !state.titleValid
                      ? l.spNameRequired
                      : null,
                  onChanged: cubit.setTitle,
                  textInputAction: TextInputAction.done,
                ),
              ),
              PosterSection(title: l.spOpens, child: const PosterLinkField()),
              PosterSection(
                title: l.spSchedule,
                last: true,
                child: const PosterScheduleField(),
              ),
            ],
          ),
        );
      },
    );
  }
}
