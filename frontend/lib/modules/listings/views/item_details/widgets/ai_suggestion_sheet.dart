import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/data/models/category_attribute_model.dart';
import 'package:restore/data/models/category_model.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';
import 'package:restore/shared/widgets/glass/app_glass_sheet.dart';
import '../../../models/listing_draft.dart';
import '../../../repositories/listing_ai_repository.dart';

/// Thông tin chi tiết AI gợi ý sẽ được điền: chỉ trường của danh mục đang
/// chọn, kiểu chọn (giá trị có trong danh sách) hoặc chữ, và người bán chưa
/// nhập. Key → giá trị lưu.
Map<String, String> applicableAiAttributes(
  ListingAiSuggestion suggestion,
  CategoryModel? category,
  ListingDraft draft,
) {
  final result = <String, String>{};
  for (final attribute
      in category?.attributes ?? const <CategoryAttributeModel>[]) {
    final value = suggestion.attributes[attribute.key]?.value;
    if (value == null) continue;
    if ((draft.attributes[attribute.key] ?? '').trim().isNotEmpty) continue;
    final valid = switch (attribute.type) {
      AttributeType.select => attribute.optionOf(value) != null,
      AttributeType.text => value.length <= (attribute.maxLength ?? 200),
      AttributeType.number || AttributeType.boolean => false,
    };
    if (valid) result[attribute.key] = value;
  }
  return result;
}

/// Gợi ý AI soạn: xem trước tiêu đề, mô tả, thông tin chi tiết sẽ điền (kèm
/// nguồn: từ ảnh / lời bạn) và các trường người bán tự điền. AI nghi hàng cấm
/// thì chỉ có cảnh báo và nút Đóng. Trả về true khi người bán muốn dùng gợi ý.
Future<bool?> showAiSuggestionSheet(
  BuildContext context, {
  required ListingAiSuggestion suggestion,
  required CategoryModel? category,
  required ListingDraft draft,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showAppGlassSheet<bool>(
    context,
    title: l10n.aiComposeTitle,
    icon: AppIcons.sparkle,
    builder: (sheetContext) => _SuggestionBody(
      suggestion: suggestion,
      category: category,
      draft: draft,
      onClose: (apply) => Navigator.of(sheetContext).pop(apply),
    ),
  );
}

class _SuggestionBody extends StatelessWidget {
  const _SuggestionBody({
    required this.suggestion,
    required this.category,
    required this.draft,
    required this.onClose,
  });

  final ListingAiSuggestion suggestion;
  final CategoryModel? category;
  final ListingDraft draft;
  final ValueChanged<bool> onClose;

  static const _body = TextStyle(
    fontSize: 14,
    height: 1.45,
    color: AppColors.textSecondary,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final children = suggestion.prohibited
        ? _prohibited(l10n)
        : _content(context, l10n);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  List<Widget> _prohibited(AppLocalizations l10n) => [
    _Banner(
      icon: AppIcons.warning,
      color: AppColors.error,
      background: AppColors.errorBg,
      text: l10n.aiComposeProhibited(suggestion.reason),
    ),
    const SizedBox(height: 16),
    AppSecondaryActionButton(
      label: l10n.close,
      onPressed: () => onClose(false),
    ),
  ];

  List<Widget> _content(BuildContext context, AppLocalizations l10n) {
    final attributes = applicableAiAttributes(suggestion, category, draft);
    final all = category?.attributes ?? const <CategoryAttributeModel>[];
    // Trường còn trống sau khi dùng gợi ý: người bán tự điền
    final manual = [
      if ((category?.hasCondition ?? true) && draft.condition == null)
        l10n.conditionLabel,
      for (final attribute in all)
        if (!attributes.containsKey(attribute.key) &&
            (draft.attributes[attribute.key] ?? '').trim().isEmpty)
          attribute.label.of(context),
    ];
    final replaces =
        (suggestion.title.isNotEmpty &&
            draft.title.trim().isNotEmpty &&
            draft.title.trim() != suggestion.title) ||
        (suggestion.description.isNotEmpty &&
            draft.description.trim().isNotEmpty &&
            draft.description.trim() != suggestion.description);

    return [
      if (suggestion.noteIgnored) ...[
        _Banner(
          icon: AppIcons.info,
          color: AppColors.textSecondary,
          background: AppColors.cream,
          text: l10n.aiComposeNoteIgnored,
        ),
        const SizedBox(height: 12),
      ],
      Flexible(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (suggestion.title.isNotEmpty)
                Text(
                  suggestion.title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              if (suggestion.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(suggestion.description, style: _body),
              ],
              if (attributes.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  l10n.detailedInfoTitle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                for (final attribute in all)
                  if (attributes[attribute.key] case final value?)
                    _AttributeLine(
                      label: attribute.label.of(context),
                      value:
                          attribute.optionOf(value)?.label.of(context) ?? value,
                      source:
                          suggestion.attributes[attribute.key]?.from ==
                              AiAttributeSource.note
                          ? l10n.aiSourceNote
                          : l10n.aiSourcePhoto,
                    ),
              ],
              if (manual.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.aiComposeManual(manual.join(', ')),
                  style: _body.copyWith(color: AppColors.textPrimary),
                ),
              ],
            ],
          ),
        ),
      ),
      if (replaces) ...[
        const SizedBox(height: 12),
        Text(
          l10n.aiComposeReplaceWarning,
          style: _body.copyWith(fontSize: 13, color: AppColors.warning),
        ),
      ],
      const SizedBox(height: 12),
      Text(l10n.aiComposeNote, style: _body.copyWith(fontSize: 13)),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: AppSecondaryActionButton(
              label: l10n.cancel,
              onPressed: () => onClose(false),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AppPrimaryActionButton(
              label: l10n.aiComposeApply,
              onPressed: () => onClose(true),
            ),
          ),
        ],
      ),
    ];
  }
}

/// "Hãng: Honda (từ ảnh)"
class _AttributeLine extends StatelessWidget {
  const _AttributeLine({
    required this.label,
    required this.value,
    required this.source,
  });

  final String label;
  final String value;
  final String source;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text.rich(
        TextSpan(
          style: _SuggestionBody._body,
          children: [
            TextSpan(text: '$label: '),
            TextSpan(
              text: value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            TextSpan(text: ' ($source)', style: const TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.icon,
    required this.color,
    required this.background,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: _SuggestionBody._body.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
