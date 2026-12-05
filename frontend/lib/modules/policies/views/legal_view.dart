import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';

import '../models/legal_content.dart';
import '../models/policy_content.dart';
import 'policies_view.dart';

export '../models/legal_content.dart' show LegalDocumentId;

/// Điều khoản người dùng và Chính sách dữ liệu cá nhân (`/legal?doc=terms|privacy`).
/// Desktop: cột trái chọn tài liệu và mục lục; mobile: 2 tab ở trên.
class LegalView extends StatefulWidget {
  const LegalView({super.key, this.document = LegalDocumentId.terms});

  static const path = '/legal';
  static String location(LegalDocumentId id) => '$path?doc=${id.slug}';

  final LegalDocumentId document;

  @override
  State<LegalView> createState() => _LegalViewState();
}

class _LegalViewState extends State<LegalView> {
  late LegalDocumentId _document = widget.document;
  final _scroll = ScrollController();
  final _keys = <String, GlobalKey>{};

  @override
  void didUpdateWidget(LegalView old) {
    super.didUpdateWidget(old);
    if (widget.document != old.document) _document = widget.document;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  GlobalKey _key(String id) =>
      _keys.putIfAbsent('$_document/$id', GlobalKey.new);

  void _pick(LegalDocumentId id) {
    if (id == _document) return;
    setState(() => _document = id);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    // Giữ URL khớp tài liệu đang xem để chia sẻ link
    context.replace(LegalView.location(id));
  }

  void _jump(String id) {
    final target = _keys['$_document/$id']?.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void _back() => context.canPop() ? context.pop() : context.go('/home');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final desktop = isDesktopLayout(context);
    final vi = Localizations.localeOf(context).languageCode == 'vi';
    final document = legalDocument(_document);
    final content = _Content(
      document: document,
      vi: vi,
      sectionKey: _key,
      scroll: _scroll,
    );
    if (!desktop) {
      return DefaultTabController(
        key: ValueKey(_document),
        length: LegalDocumentId.values.length,
        initialIndex: _document.index,
        child: Scaffold(
          backgroundColor: AppColors.surface,
          appBar: AppBar(
            title: Text(l10n.legalTitle),
            leading: IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: _back,
              icon: const Icon(AppIcons.back),
            ),
            bottom: TabBar(
              onTap: (index) => _pick(LegalDocumentId.values[index]),
              labelColor: AppColors.actionPrimaryDark,
              indicatorColor: AppColors.actionPrimary,
              tabs: [
                Tab(text: l10n.legalTermsTab),
                Tab(text: l10n.legalPrivacyTab),
              ],
            ),
          ),
          body: content,
        ),
      );
    }
    // Desktop nằm trong khung trang (đầu trang và chân trang có sẵn)
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 260,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 32, 16, 24),
                  children: [
                    for (final id in LegalDocumentId.values)
                      _DocLink(
                        label: legalDocument(id).title.of(vi),
                        selected: id == _document,
                        onTap: () => _pick(id),
                      ),
                    _DocLink(
                      label: l10n.accPolicies,
                      selected: false,
                      onTap: () => context.push(PoliciesView.path),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l10n.legalOnThisPage,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: const BoxDecoration(
                        border: Border(
                          left: BorderSide(color: AppColors.border, width: 2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < document.sections.length; i++)
                            InkWell(
                              onTap: () => _jump(document.sections[i].id),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                child: Text(
                                  '${i + 1}. ${document.sections[i].title.of(vi)}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: content),
            ],
          ),
        ),
      ),
    );
  }
}

class _DocLink extends StatelessWidget {
  const _DocLink({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Material(
      color: selected ? AppColors.actionSoft : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected
                  ? AppColors.actionPrimaryDark
                  : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    ),
  );
}

class _Content extends StatelessWidget {
  const _Content({
    required this.document,
    required this.vi,
    required this.sectionKey,
    required this.scroll,
  });
  final LegalDocument document;
  final bool vi;
  final GlobalKey Function(String id) sectionKey;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      key: ValueKey('legal-${document.id.slug}'),
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              document.title.of(vi),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${l10n.policiesEffective} ${legalEffectiveDate.of(vi)}',
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
            for (var i = 0; i < document.sections.length; i++) ...[
              if (i > 0) const Divider(height: 40, color: AppColors.border),
              if (i == 0) const SizedBox(height: 20),
              _Section(
                key: sectionKey(document.sections[i].id),
                index: i + 1,
                section: document.sections[i],
                vi: vi,
              ),
            ],
            if (document.id == LegalDocumentId.privacy) ...[
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton(
                  key: const ValueKey('legal-data-request'),
                  onPressed: () => context.push('/support'),
                  child: Text(l10n.legalDataRequest),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    super.key,
    required this.index,
    required this.section,
    required this.vi,
  });
  final int index;
  final PolicySection section;
  final bool vi;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        '$index. ${section.title.of(vi)}',
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      for (final block in section.blocks) ...[
        const SizedBox(height: 12),
        PolicyBlockView(block: block, vi: vi),
      ],
    ],
  );
}
