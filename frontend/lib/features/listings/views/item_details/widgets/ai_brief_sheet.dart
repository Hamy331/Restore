import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';
import 'package:restore/shared/widgets/glass/app_glass_sheet.dart';
import '../../../repositories/listing_ai_repository.dart';
import 'listing_form_widgets.dart';

/// Sheet "Kể nhanh về món đồ" trước khi AI soạn: lời kể không bắt buộc (tối
/// đa [ListingAiRepository.maxNoteLength] ký tự) gửi kèm ảnh, điền sẵn từ ô
/// Mô tả nếu đã có. Trả về lời kể ('' khi để trống) khi bấm "Soạn ngay", null
/// khi đóng sheet.
Future<String?> showAiBriefSheet(
  BuildContext context, {
  required String categoryId,
  String initial = '',
}) {
  final l10n = AppLocalizations.of(context)!;
  return showAppGlassSheet<String>(
    context,
    title: l10n.aiBriefTitle,
    subtitle: l10n.aiBriefSubtitle,
    icon: AppIcons.sparkle,
    builder: (_) =>
        _BriefForm(initial: initial, hint: aiBriefHint(l10n, categoryId)),
  );
}

/// Câu gợi ý trong ô kể nhanh theo danh mục cha
String aiBriefHint(AppLocalizations l10n, String categoryId) =>
    switch (categoryId) {
      'vehicles' => l10n.aiBriefHintVehicles,
      'electronics' => l10n.aiBriefHintElectronics,
      'pets' => l10n.aiBriefHintPets,
      'appliances' => l10n.aiBriefHintAppliances,
      'furniture' => l10n.aiBriefHintFurniture,
      'fashion' => l10n.aiBriefHintFashion,
      _ => l10n.aiBriefHintDefault,
    };

class _BriefForm extends StatefulWidget {
  const _BriefForm({required this.initial, required this.hint});

  final String initial;
  final String hint;

  @override
  State<_BriefForm> createState() => _BriefFormState();
}

class _BriefFormState extends State<_BriefForm> {
  late final _controller = TextEditingController(
    text: widget.initial.characters
        .take(ListingAiRepository.maxNoteLength)
        .toString(),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop(_controller.text.trim());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListingFilledTextField(
            key: const ValueKey('ai-brief-note'),
            controller: _controller,
            hintText: widget.hint,
            minLines: 3,
            maxLines: 5,
            maxLength: ListingAiRepository.maxNoteLength,
            keyboardType: TextInputType.multiline,
          ),
          const SizedBox(height: 12),
          AppPrimaryActionButton(label: l10n.aiBriefSubmit, onPressed: _submit),
        ],
      ),
    );
  }
}
