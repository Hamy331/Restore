import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/theme/app_header_palette.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/desktop/desktop_footer.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';

import '../../models/policy_content.dart';
import '../../utils/policy_search.dart';
import 'policy_blocks.dart';
import 'policy_link.dart';

/// Trang danh mục: ô tìm, các chính sách theo nhóm, câu hỏi hay gặp.
/// Các dải màu phủ hết bề ngang, nội dung thẳng mép với đầu trang.
class PolicyHub extends StatefulWidget {
  const PolicyHub({
    super.key,
    required this.vi,
    required this.desktop,
    required this.onOpen,
  });
  final bool vi;
  final bool desktop;
  final ValueChanged<Policy> onOpen;

  @override
  State<PolicyHub> createState() => _PolicyHubState();
}

class _PolicyHubState extends State<PolicyHub> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final gutter = widget.desktop
          ? desktopGutter(constraints.maxWidth)
          : 20.0;
      Widget band(
        Widget child, {
        Color? color,
        double top = 0,
        double? bottom,
      }) => ColoredBox(
        color: color ?? AppColors.surface,
        child: Padding(
          padding: EdgeInsets.fromLTRB(gutter, top, gutter, bottom ?? top),
          child: child,
        ),
      );
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            band(
              _hero(context),
              color: AppHeaderPalette.desktopBar,
              top: widget.desktop ? 60 : 28,
              bottom: widget.desktop ? 64 : 28,
            ),
            band(
              ListenableBuilder(
                listenable: _query,
                builder: (context, _) => _groups(context),
              ),
              top: widget.desktop ? 24 : 0,
              bottom: widget.desktop ? 72 : 36,
            ),
            band(
              _faqs(context),
              color: AppColors.fill,
              top: widget.desktop ? 60 : 32,
              bottom: widget.desktop ? 68 : 40,
            ),
            if (widget.desktop) const DesktopFooter(),
          ],
        ),
      );
    },
  );

  Widget _hero(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final desktop = widget.desktop;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.accPolicies,
          style: TextStyle(
            fontSize: desktop ? 44 : 30,
            height: 1.2,
            fontWeight: FontWeight.w700,
            letterSpacing: desktop ? -.5 : 0,
            color: AppHeaderPalette.foreground,
          ),
        ),
        SizedBox(height: desktop ? 12 : 8),
        Text(
          l.policiesSubtitle,
          style: TextStyle(
            fontSize: desktop ? 19 : 16,
            height: 1.5,
            letterSpacing: 0,
            color: AppHeaderPalette.foregroundMuted,
          ),
        ),
        SizedBox(height: desktop ? 28 : 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListenableBuilder(
            listenable: _query,
            builder: (context, _) => TextField(
              key: const ValueKey('policy-search'),
              controller: _query,
              textInputAction: TextInputAction.search,
              style: policyBody.copyWith(height: 1.3),
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.surface,
                hintText: l.policiesSearchHint,
                hintStyle: policyBody.copyWith(
                  height: 1.3,
                  color: AppColors.textSecondary,
                ),
                contentPadding: EdgeInsets.symmetric(
                  vertical: desktop ? 20 : 16,
                ),
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(left: 16, right: 10),
                  child: Icon(
                    AppIcons.search,
                    size: 22,
                    color: AppColors.textSecondary,
                  ),
                ),
                suffixIcon: _query.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).clearButtonTooltip,
                        icon: const Icon(AppIcons.close, size: 20),
                        onPressed: _query.clear,
                      ),
                border: _searchBorder(BorderSide.none),
                enabledBorder: _searchBorder(BorderSide.none),
                focusedBorder: _searchBorder(
                  const BorderSide(color: AppColors.primary, width: 3),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _searchBorder(BorderSide side) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: side,
  );

  Widget _groups(BuildContext context) {
    final found = searchPolicies(_query.text, widget.vi);
    if (found.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Text(
          AppLocalizations.of(context)!.policiesNoMatch,
          style: policyBody,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in PolicyGroup.values)
          if (found.where((policy) => policy.group == group).toList()
              case final items when items.isNotEmpty)
            widget.desktop ? _row(group, items) : _list(group, items),
      ],
    );
  }

  /// Web: tên nhóm bên trái, chính sách xếp hai cột bên phải
  Widget _row(PolicyGroup group, List<Policy> items) => Container(
    padding: const EdgeInsets.symmetric(vertical: 40),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.border)),
    ),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final title = Text(
          group.title.of(widget.vi),
          style: policyBody.copyWith(
            fontSize: 24,
            height: 1.3,
            fontWeight: FontWeight.w600,
          ),
        );
        final grid = _TwoColumns(
          gap: 48,
          rowGap: 32,
          children: [
            for (final policy in items)
              _DesktopItem(
                policy: policy,
                vi: widget.vi,
                onTap: () => widget.onOpen(policy),
              ),
          ],
        );
        if (constraints.maxWidth < 960) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 20,
            children: [title, grid],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 240, child: title),
            const SizedBox(width: 48),
            Expanded(child: grid),
          ],
        );
      },
    ),
  );

  Widget _list(PolicyGroup group, List<Policy> items) => Padding(
    padding: const EdgeInsets.only(top: 28),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            group.title.of(widget.vi),
            style: policyBody.copyWith(
              fontSize: 20,
              height: 1.3,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        for (final policy in items)
          _MobileItem(
            policy: policy,
            vi: widget.vi,
            onTap: () => widget.onOpen(policy),
          ),
      ],
    ),
  );

  Widget _faqs(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final desktop = widget.desktop;
    final items = [
      for (final faq in policyFaqs)
        if (findPolicy(faq.policyId) case final policy?)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                faq.question.of(widget.vi),
                style: policyBody.copyWith(
                  fontSize: desktop ? 18 : 17,
                  height: 1.45,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                faq.answer.of(widget.vi),
                style: policyBody.copyWith(fontSize: desktop ? 17 : 16),
              ),
              PolicyLink(
                onTap: () => widget.onOpen(policy),
                child: Text(l.policiesRead(policy.title.of(widget.vi))),
              ),
            ],
          ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.policiesFaqTitle,
          style: policyBody.copyWith(
            fontSize: desktop ? 30 : 22,
            height: 1.3,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: desktop ? 32 : 20),
        if (desktop)
          _TwoColumns(gap: 72, rowGap: 32, children: items)
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: items,
          ),
      ],
    );
  }
}

/// Lưới hai cột, mỗi hàng cao theo nội dung
class _TwoColumns extends StatelessWidget {
  const _TwoColumns({
    required this.gap,
    required this.rowGap,
    required this.children,
  });
  final double gap;
  final double rowGap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    spacing: rowGap,
    children: [
      for (var i = 0; i < children.length; i += 2)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: gap,
          children: [
            Expanded(child: children[i]),
            Expanded(
              child: i + 1 < children.length
                  ? children[i + 1]
                  : const SizedBox.shrink(),
            ),
          ],
        ),
    ],
  );
}

class _DesktopItem extends StatelessWidget {
  const _DesktopItem({
    required this.policy,
    required this.vi,
    required this.onTap,
  });
  final Policy policy;
  final bool vi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PolicyLink(
    key: ValueKey('policy-${policy.id}'),
    onTap: onTap,
    padding: EdgeInsets.zero,
    fontSize: 19,
    fontWeight: FontWeight.w600,
    child: SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(policy.title.of(vi)),
          Text(
            policy.summary.of(vi),
            style: policyBody.copyWith(
              fontSize: 16,
              height: 1.55,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    ),
  );
}

class _MobileItem extends StatelessWidget {
  const _MobileItem({
    required this.policy,
    required this.vi,
    required this.onTap,
  });
  final Policy policy;
  final bool vi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    shape: const Border(top: BorderSide(color: AppColors.border)),
    child: InkWell(
      key: ValueKey('policy-${policy.id}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    policy.title.of(vi),
                    style: policyBody.copyWith(
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    policy.summary.of(vi),
                    style: policyBody.copyWith(
                      fontSize: 15,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              AppIcons.chevronRight,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    ),
  );
}
