import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/theme/app_header_palette.dart';
import 'package:restore/l10n/app_localizations.dart';

import '../../models/policy_content.dart';
import 'policy_blocks.dart';
import 'policy_link.dart';

/// Một bài chính sách. Web rộng: bài bên trái, mục lục và chính sách liên quan
/// bên phải. Màn hình hẹp hơn: một cột, mục lục bấm để mở.
class PolicyArticle extends StatefulWidget {
  const PolicyArticle({
    super.key,
    required this.policy,
    required this.vi,
    required this.desktop,
    required this.onOpen,
    required this.onOpenHub,
    this.at,
    this.quotes = const [],
  });
  final Policy policy;

  /// Mục cần cuộn tới khi mở bài và các dòng tô sáng trong mục đó
  final String? at;
  final List<String> quotes;
  final bool vi;
  final bool desktop;
  final ValueChanged<Policy> onOpen;
  final VoidCallback onOpenHub;

  @override
  State<PolicyArticle> createState() => _PolicyArticleState();
}

class _PolicyArticleState extends State<PolicyArticle> {
  late final _anchors = [for (final _ in widget.policy.sections) GlobalKey()];

  Policy get _policy => widget.policy;

  @override
  void initState() {
    super.initState();
    final index = _policy.sections.indexWhere(
      (section) => section.slug == widget.at,
    );
    if (index >= 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _jumpTo(index, duration: Duration.zero);
      });
    }
  }

  void _jumpTo(
    int index, {
    Duration duration = const Duration(milliseconds: 300),
  }) {
    final target = _anchors[index].currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(target, duration: duration, curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.desktop) return _singleColumn(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        _breadcrumb(context),
        LayoutBuilder(
          builder: (context, constraints) => constraints.maxWidth < 960
              ? _singleColumn(context)
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 32,
                        children: [
                          ..._intro(context),
                          const SizedBox(height: 4),
                          _sections(),
                          const SizedBox(height: 16),
                          _neighbours(),
                        ],
                      ),
                    ),
                    const SizedBox(width: 80),
                    SizedBox(
                      width: 280,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 32,
                          children: [
                            _links(
                              AppLocalizations.of(context)!.policiesOnThisPage,
                              _contents(),
                            ),
                            _related(context),
                            _help(context),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _singleColumn(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 24,
    children: [
      ..._intro(context),
      if (_policy.sections.length > 1)
        _CollapsedContents(
          title: AppLocalizations.of(context)!.policiesOnThisPage,
          children: _contents(padding: 11),
        ),
      const SizedBox.shrink(),
      _sections(),
      _neighbours(),
      _related(context, padding: 11),
      _help(context),
    ],
  );

  Widget _breadcrumb(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 8,
    children: [
      PolicyLink(
        key: const ValueKey('policy-breadcrumb'),
        onTap: widget.onOpenHub,
        child: Text(AppLocalizations.of(context)!.footerPolicies),
      ),
      const Icon(
        AppIcons.chevronRight,
        size: 16,
        color: AppColors.textSecondary,
      ),
      Text(
        _policy.group.title.of(widget.vi),
        style: policyBody.copyWith(
          fontSize: 16,
          color: AppColors.textSecondary,
        ),
      ),
    ],
  );

  /// Tên bài, ngày, đoạn mở đầu, các con số cần nhớ
  List<Widget> _intro(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final desktop = widget.desktop;
    final muted = policyBody.copyWith(
      fontSize: desktop ? 16 : 15,
      color: AppColors.textSecondary,
    );
    return [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!desktop) ...[
            Text(_policy.group.title.of(widget.vi), style: muted),
            const SizedBox(height: 4),
          ],
          Text(
            _policy.title.of(widget.vi),
            style: policyBody.copyWith(
              fontSize: desktop ? 46 : 32,
              height: 1.2,
              fontWeight: FontWeight.w700,
              letterSpacing: desktop ? -.6 : -.3,
            ),
          ),
          SizedBox(height: desktop ? 12 : 8),
          Text(
            _policy.revised
                ? l.policiesRevised(widget.policy.revisedDate.of(widget.vi))
                : l.policiesEffective(policyEffectiveDate.of(widget.vi)),
            style: muted,
          ),
        ],
      ),
      Text(
        _policy.lead.of(widget.vi),
        style: policyBody.copyWith(fontSize: desktop ? 21 : 18),
      ),
      if (_policy.facts.isNotEmpty) _facts(),
    ];
  }

  Widget _facts() {
    final desktop = widget.desktop;
    final number = policyBody.copyWith(
      fontSize: desktop ? 30 : 21,
      height: 1.25,
      fontWeight: FontWeight.w700,
      color: AppHeaderPalette.desktopBar,
    );
    final label = policyBody.copyWith(fontSize: 16, height: 1.5);
    return Container(
      padding: desktop
          ? const EdgeInsets.symmetric(horizontal: 30, vertical: 26)
          : const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.fill,
        borderRadius: BorderRadius.circular(14),
      ),
      child: desktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 32,
              children: [
                for (final (value, text) in _policy.facts)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(value.of(widget.vi), style: number),
                        Text(text.of(widget.vi), style: label),
                      ],
                    ),
                  ),
              ],
            )
          : Table(
              columnWidths: const {0: IntrinsicColumnWidth()},
              defaultVerticalAlignment: TableCellVerticalAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                for (final (value, text) in _policy.facts)
                  TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(0, 6, 16, 6),
                        child: Text(value.of(widget.vi), style: number),
                      ),
                      Text(text.of(widget.vi), style: label),
                    ],
                  ),
              ],
            ),
    );
  }

  Widget _sections() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    // Cùng với 16 phía trên mỗi mục: 60 trên web, 40 trên điện thoại
    spacing: widget.desktop ? 44 : 24,
    children: [
      for (final (index, section) in _policy.sections.indexed)
        Padding(
          // Nhảy tới mục thì tên mục không dính sát mép trên
          key: _anchors[index],
          padding: const EdgeInsets.only(top: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 18,
            children: [
              Text(
                section.title.of(widget.vi),
                style: policyBody.copyWith(
                  fontSize: widget.desktop ? 28 : 23,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final block in section.blocks)
                PolicyBlockView(
                  block: block,
                  vi: widget.vi,
                  compact: !widget.desktop,
                  quotes: section.slug == widget.at ? widget.quotes : const [],
                ),
            ],
          ),
        ),
    ],
  );

  /// Chính sách trước và sau, theo thứ tự ở trang danh mục
  Widget _neighbours() {
    final index = policies.indexOf(_policy);
    final previous = index > 0 ? policies[index - 1] : null;
    final next = index + 1 < policies.length ? policies[index + 1] : null;
    const gap = SizedBox(width: 8);
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 24,
          children: [
            Expanded(
              child: previous == null
                  ? const SizedBox.shrink()
                  : Align(
                      alignment: Alignment.centerLeft,
                      child: PolicyLink(
                        key: const ValueKey('policy-previous'),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        onTap: () => widget.onOpen(previous),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(AppIcons.chevronLeft, size: 18),
                            gap,
                            Flexible(child: Text(previous.title.of(widget.vi))),
                          ],
                        ),
                      ),
                    ),
            ),
            Expanded(
              child: next == null
                  ? const SizedBox.shrink()
                  : Align(
                      alignment: Alignment.centerRight,
                      child: PolicyLink(
                        key: const ValueKey('policy-next'),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        onTap: () => widget.onOpen(next),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                next.title.of(widget.vi),
                                textAlign: TextAlign.right,
                              ),
                            ),
                            gap,
                            const Icon(AppIcons.chevronRight, size: 18),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _contents({double padding = 8}) => [
    for (final (index, section) in _policy.sections.indexed)
      PolicyLink(
        color: AppColors.textPrimary,
        padding: EdgeInsets.symmetric(vertical: padding),
        onTap: () => _jumpTo(index),
        child: Text(section.title.of(widget.vi)),
      ),
  ];

  Widget _related(BuildContext context, {double padding = 8}) {
    final l = AppLocalizations.of(context)!;
    return _links(l.policiesRelated, [
      for (final id in _policy.related)
        if (findPolicy(id) case final policy?)
          PolicyLink(
            padding: EdgeInsets.symmetric(vertical: padding),
            onTap: () => widget.onOpen(policy),
            child: Text(policy.title.of(widget.vi)),
          ),
      if (!widget.desktop)
        PolicyLink(
          key: const ValueKey('policy-all'),
          padding: EdgeInsets.symmetric(vertical: padding),
          onTap: widget.onOpenHub,
          child: Text(l.footerAllPolicies),
        ),
    ]);
  }

  Widget _links(String title, List<Widget> links) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          title,
          style: policyBody.copyWith(
            fontSize: 18,
            height: 1.4,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      ...links,
    ],
  );

  Widget _help(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final aboutData = _policy.id == 'privacy';
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.actionSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.policiesHelpTitle,
            style: policyBody.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            l.policiesHelpBody,
            style: policyBody.copyWith(fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 14),
          FilledButton(
            key: const ValueKey('policy-support'),
            onPressed: () => context.push('/support'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.actionPrimary,
              foregroundColor: AppColors.onAction,
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              textStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: Text(aboutData ? l.legalDataRequest : l.helpSendRequest),
          ),
        ],
      ),
    );
  }
}

/// "Trong bài này" trên màn hình hẹp: một dòng, bấm để mở danh sách mục
class _CollapsedContents extends StatelessWidget {
  const _CollapsedContents({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    child: ExpansionTile(
      title: Text(
        title,
        style: policyBody.copyWith(height: 1.4, fontWeight: FontWeight.w600),
      ),
      shape: const Border.symmetric(
        horizontal: BorderSide(color: AppColors.border),
      ),
      collapsedShape: const Border.symmetric(
        horizontal: BorderSide(color: AppColors.border),
      ),
      iconColor: AppColors.textSecondary,
      collapsedIconColor: AppColors.textSecondary,
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 10),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      expandedAlignment: Alignment.centerLeft,
      children: children,
    ),
  );
}
