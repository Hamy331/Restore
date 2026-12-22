import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/desktop/desktop_layout.dart';
import '../../../policies/models/policy_content.dart';
import '../../../policies/views/policies_view.dart';
import '../../models/assistant_reply.dart';

/// Câu trả lời có số nguồn: `[1]` trong [text] thành nút tròn mở nguồn thứ nhất
class CitedText extends StatelessWidget {
  const CitedText({super.key, required this.text, required this.sources});
  final String text;
  final List<KnowledgeSource> sources;

  static final _number = RegExp(r' ?\[(\d+)\]');

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    var end = 0;
    for (final match in _number.allMatches(text)) {
      final number = int.parse(match[1]!);
      if (number < 1 || number > sources.length) continue;
      spans.add(TextSpan(text: text.substring(end, match.start)));
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Semantics(
              button: true,
              label: AppLocalizations.of(context)!.aiSourceOpen(number),
              excludeSemantics: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => _openSource(context, sources[number - 1]),
                child: _SourceNumber(number),
              ),
            ),
          ),
        ),
      );
      end = match.end;
    }
    if (spans.isEmpty) return SelectableText(text);
    spans.add(TextSpan(text: text.substring(end)));
    return SelectionArea(child: Text.rich(TextSpan(children: spans)));
  }
}

/// Danh sách nguồn dưới câu trả lời: mỗi tài liệu một dòng, ghi mục được dẫn
class AnswerSources extends StatelessWidget {
  const AnswerSources({super.key, required this.sources});
  final List<KnowledgeSource> sources;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final vi = Localizations.localeOf(context).languageCode == 'vi';
    final allPolicies = sources.every(
      (source) => findPolicyByTitle(source.title) != null,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 0, 2, 8),
          child: Text(
            allPolicies ? l10n.aiSourcesPolicies : l10n.aiSourcesDocuments,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Material(
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (index, source) in sources.indexed) ...[
                if (index > 0)
                  const Divider(height: 1, color: AppColors.border),
                _row(context, index + 1, source, vi),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    int number,
    KnowledgeSource source,
    bool vi,
  ) {
    final policy = findPolicyByTitle(source.title);
    final sections = {
      for (final section in source.sections)
        if (section.title.isNotEmpty) _sectionTitle(policy, section.title, vi),
    };
    return InkWell(
      key: ValueKey('ai-source-$number'),
      onTap: () => _openSource(context, source),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
        child: Row(
          spacing: 12,
          children: [
            _SourceNumber(number),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    policy?.title.of(vi) ?? source.title,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (sections.isNotEmpty)
                    Text(
                      AppLocalizations.of(
                        context,
                      )!.aiSourceSection(sections.join('”, “')),
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.4,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            const Icon(
              AppIcons.chevronRight,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceNumber extends StatelessWidget {
  const _SourceNumber(this.number);
  final int number;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 20),
    height: 20,
    padding: const EdgeInsets.symmetric(horizontal: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFDCE9FF),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Center(
      widthFactor: 1,
      child: Text(
        '$number',
        textScaler: TextScaler.noScaling,
        style: const TextStyle(
          fontSize: 12,
          height: 1,
          fontWeight: FontWeight.w600,
          color: Color(0xFF0A47AE),
        ),
      ),
    ),
  );
}

PolicySection? _sectionOf(Policy? policy, String title) {
  final slug = PolicySection.slugOf(title);
  for (final section in policy?.sections ?? const <PolicySection>[]) {
    if (section.slug == slug) return section;
  }
  return null;
}

String _sectionTitle(Policy? policy, String title, bool vi) =>
    _sectionOf(policy, title)?.title.of(vi) ?? title;

/// Web: mở thẳng trang chính sách, khung chat vẫn còn bên cạnh. Điện thoại,
/// hoặc tài liệu không có trang trong app: bảng chỉ gồm mục được dẫn.
void _openSource(BuildContext context, KnowledgeSource source) {
  final policy = findPolicyByTitle(source.title);
  if (policy != null && isDesktopLayout(context)) {
    _openPolicy(context, policy, source);
    return;
  }
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    constraints: BoxConstraints(
      maxWidth: 640,
      maxHeight: MediaQuery.sizeOf(context).height * .85,
    ),
    builder: (sheet) => _SourceSheet(
      source: source,
      policy: policy,
      onReadPolicy: () {
        Navigator.pop(sheet);
        _openPolicy(context, policy!, source);
      },
    ),
  );
}

void _openPolicy(BuildContext context, Policy policy, KnowledgeSource source) {
  // Mục đầu tiên có trên trang; "Tóm tắt" và "Câu hỏi hay gặp" chỉ có trong
  // tài liệu của trợ lý nên mở từ đầu bài
  for (final cited in source.sections) {
    if (_sectionOf(policy, cited.title) case final section?) {
      context.push(
        PoliciesView.sectionPath(policy.id, at: section.slug),
        extra: cited.quotes,
      );
      return;
    }
  }
  context.push(PoliciesView.sectionPath(policy.id));
}

class _SourceSheet extends StatelessWidget {
  const _SourceSheet({
    required this.source,
    required this.policy,
    required this.onReadPolicy,
  });
  final KnowledgeSource source;
  final Policy? policy;
  final VoidCallback onReadPolicy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final vi = Localizations.localeOf(context).languageCode == 'vi';
    final policy = this.policy;
    const muted = TextStyle(fontSize: 14, color: AppColors.textSecondary);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(policy?.title.of(vi) ?? source.title, style: muted),
              ),
              IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                icon: const Icon(AppIcons.close, size: 22),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final section in source.sections) ...[
                    if (section.title.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          _sectionTitle(policy, section.title, vi),
                          style: const TextStyle(
                            fontSize: 21,
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    for (final line in section.text.split('\n'))
                      if (line.trim().isNotEmpty)
                        _line(line, section.quotes.contains(line)),
                    const SizedBox(height: 14),
                  ],
                  if (policy != null)
                    Text(
                      policy.revised
                          ? l10n.policiesRevised(policy.revisedDate.of(vi))
                          : l10n.policiesEffective(policyEffectiveDate.of(vi)),
                      style: muted,
                    ),
                ],
              ),
            ),
          ),
          if (policy != null)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: FilledButton(
                key: const ValueKey('ai-source-read'),
                onPressed: onReadPolicy,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.actionPrimary,
                  foregroundColor: AppColors.onAction,
                  minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: Text(l10n.aiSourceReadPolicy),
              ),
            ),
        ],
      ),
    );
  }

  Widget _line(String line, bool quoted) => Container(
    margin: const EdgeInsets.only(bottom: 2),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: quoted ? AppColors.actionSoft : null,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      line.replaceFirst(RegExp(r'^\s*[-*•]\s+'), ''),
      style: TextStyle(
        fontSize: 16,
        height: 1.5,
        fontWeight: quoted ? FontWeight.w500 : FontWeight.w400,
        color: AppColors.textPrimary,
      ),
    ),
  );
}
