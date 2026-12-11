import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/features/content/bloc/support/support_cubit.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/policies/models/policy_content.dart';
import 'package:restore/features/policies/views/legal_view.dart';
import 'package:restore/features/policies/views/policies_view.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';

import '../models/support_ticket.dart';
import '../repositories/support_repository.dart';
import 'support_ticket_form.dart';
import 'support_ticket_view.dart';

export 'report_listing_sheet.dart' show reportListing;

/// Một chủ đề hướng dẫn: mở mục tương ứng trong Chính sách RoundStore,
/// riêng "Điều khoản và dữ liệu" mở trang Điều khoản.
class HelpTopic {
  const HelpTopic(this.id, this.icon);
  final String id;
  final IconData icon;

  String location() => id == 'terms'
      ? LegalView.location(LegalDocumentId.terms)
      : PoliciesView.sectionPath(id);

  static IconData _policyIcon(String id) =>
      policySections.firstWhere((s) => s.id == id).icon;

  static final all = [
    for (final id in [
      'safety',
      'listings',
      'offers',
      'reviews',
      'services',
      'reports',
      'conduct',
      'privacy',
    ])
      HelpTopic(id, _policyIcon(id)),
    const HelpTopic('terms', AppIcons.lock),
  ];

  (String, String) text(AppLocalizations l10n) => switch (id) {
    'safety' => (l10n.helpTopicSafety, l10n.helpTopicSafetyBody),
    'listings' => (l10n.helpTopicListings, l10n.helpTopicListingsBody),
    'offers' => (l10n.helpTopicOffers, l10n.helpTopicOffersBody),
    'reviews' => (l10n.helpTopicReviews, l10n.helpTopicReviewsBody),
    'services' => (l10n.helpTopicServices, l10n.helpTopicServicesBody),
    'reports' => (l10n.helpTopicReports, l10n.helpTopicReportsBody),
    'conduct' => (l10n.helpTopicConduct, l10n.helpTopicConductBody),
    'privacy' => (l10n.helpTopicPrivacy, l10n.helpTopicPrivacyBody),
    _ => (l10n.helpTopicTerms, l10n.helpTopicTermsBody),
  };
}

/// Trung tâm trợ giúp (`/support`): tìm tài liệu hướng dẫn, chủ đề,
/// và các yêu cầu hỗ trợ đã gửi.
class CommunityContentView extends StatelessWidget {
  const CommunityContentView({
    super.key,
    this.repository,
    this.openRequestForm = false,
  });

  static const path = '/support';

  /// Mở trang với form gửi yêu cầu bật sẵn (mục Đóng góp ý kiến)
  static const newRequestPath = '/support?new=1';
  final SupportRepository? repository;

  /// Mở form gửi yêu cầu ngay khi vào trang
  final bool openRequestForm;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SupportCubit(repository: repository),
    child: _CommunityContentViewBody(openRequestForm: openRequestForm),
  );
}

class _CommunityContentViewBody extends StatefulWidget {
  const _CommunityContentViewBody({required this.openRequestForm});
  final bool openRequestForm;
  @override
  State<_CommunityContentViewBody> createState() =>
      _CommunityContentViewState();
}

class _CommunityContentViewState extends State<_CommunityContentViewBody> {
  late final _cubit = context.read<SupportCubit>();
  late Future<List<SupportTicket>> _tickets = _cubit.tickets();
  final _query = TextEditingController();
  bool _allTopics = false;

  @override
  void initState() {
    super.initState();
    if (widget.openRequestForm) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _newTicket();
      });
    }
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _refresh() {
    final tickets = _cubit.tickets();
    setState(() {
      _tickets = tickets;
    });
  }

  Future<void> _search([String? text]) async {
    if (text != null) _query.text = text;
    final query = _query.text.trim();
    await _cubit.search(query);
  }

  Future<void> _newTicket() async {
    final l10n = AppLocalizations.of(context)!;
    final id = await showSupportTicketForm(context, _cubit);
    if (!mounted || id == null) return;
    TSnackBarHelper.showSuccess(context, message: l10n.helpSent);
    _refresh();
  }

  Future<void> _open(SupportTicket ticket) async {
    await context.push(SupportTicketView.location(ticket.id));
    if (mounted) _refresh();
  }

  void _back() => context.canPop() ? context.pop() : context.go('/home');

  @override
  Widget build(BuildContext context) {
    context.watch<SupportCubit>();
    final l10n = AppLocalizations.of(context)!;
    final desktop = isDesktopLayout(context);
    return Scaffold(
      backgroundColor: desktop ? AppColors.background : AppColors.fill,
      appBar: desktop
          ? null
          : AppBar(
              title: Text(l10n.helpCenterTitle),
              leading: IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: _back,
                icon: const Icon(AppIcons.back),
              ),
            ),
      body: desktop ? _desktop(context) : _mobile(context),
    );
  }

  Widget _desktop(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      key: const ValueKey('help-center'),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.actionPrimary, AppColors.actionPrimaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Breadcrumb(onHome: () => context.go('/home')),
                  const SizedBox(height: 20),
                  Text(
                    l10n.helpGreeting,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.helpHeroSubtitle,
                    style: const TextStyle(fontSize: 15, color: Colors.white),
                  ),
                  const SizedBox(height: 18),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: _SearchField(
                      controller: _query,
                      busy: _cubit.state.searching,
                      onSearch: _search,
                      withButton: true,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _PopularSearches(onPick: _search, onDark: true),
                ],
              ),
            ),
          ),
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ..._resultsSection(context),
                        _SectionTitle(l10n.helpTopicsTitle),
                        const SizedBox(height: 12),
                        _TopicGrid(topics: HelpTopic.all, columns: 3),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  SizedBox(
                    width: 340,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Box(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.helpNotFoundTitle,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.helpNotFoundBody,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 14),
                              AppPrimaryActionButton(
                                key: const ValueKey('help-new-ticket'),
                                label: l10n.helpSendRequest,
                                onPressed: _newTicket,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _Box(child: _ticketsSection(context)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _mobile(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final topics = _allTopics ? HelpTopic.all : HelpTopic.all.take(6).toList();
    return RefreshIndicator(
      onRefresh: () async {
        _refresh();
        await _tickets.catchError((_) => <SupportTicket>[]);
      },
      child: ListView(
        key: const ValueKey('help-center'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            l10n.helpMobileGreeting,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          _SearchField(
            controller: _query,
            busy: _cubit.state.searching,
            onSearch: _search,
          ),
          const SizedBox(height: 16),
          ..._resultsSection(context),
          _SectionTitle(l10n.helpTopicsShort),
          const SizedBox(height: 10),
          _TopicGrid(topics: topics, columns: 2),
          if (!_allTopics)
            Align(
              alignment: Alignment.centerLeft,
              child: AppLinkButton(
                label: l10n.helpAllTopics,
                onPressed: () => setState(() => _allTopics = true),
              ),
            ),
          const SizedBox(height: 16),
          _Box(child: _ticketsSection(context)),
          const SizedBox(height: 12),
          AppPrimaryActionButton(
            key: const ValueKey('help-new-ticket'),
            label: l10n.helpSendRequest,
            onPressed: _newTicket,
          ),
          const SizedBox(height: 16),
          _Box(
            padding: EdgeInsets.zero,
            child: ListTile(
              title: Text(
                '${l10n.legalTermsTitle} · ${l10n.legalPrivacyTitle}',
                style: const TextStyle(fontSize: 13.5),
              ),
              trailing: const Icon(AppIcons.chevronRight, size: 18),
              onTap: () =>
                  context.push(LegalView.location(LegalDocumentId.terms)),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _resultsSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_cubit.state.searching) {
      return const [
        Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: LinearProgressIndicator(),
        ),
      ];
    }
    if (_cubit.state.failed) {
      return [
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            l10n.helpSearchError,
            style: const TextStyle(color: AppColors.error),
          ),
        ),
      ];
    }
    final results = _cubit.state.results;
    if (results == null) return const [];
    return [
      _SectionTitle(l10n.helpResultsTitle(_cubit.state.query)),
      const SizedBox(height: 8),
      if (results.isEmpty)
        Text(
          l10n.helpNoResults,
          style: const TextStyle(color: AppColors.textSecondary),
        )
      else
        _Box(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final article in results)
                ExpansionTile(
                  key: ValueKey('help-article-${article.title}'),
                  shape: const Border(),
                  title: Text(
                    article.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    SelectableText(
                      article.content,
                      style: const TextStyle(height: 1.5),
                    ),
                  ],
                ),
            ],
          ),
        ),
      const SizedBox(height: 20),
    ];
  }

  Widget _ticketsSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<List<SupportTicket>>(
      future: _tickets,
      builder: (context, snapshot) {
        final tickets = snapshot.data;
        return Column(
          key: const ValueKey('help-tickets'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.helpYourRequests,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (tickets != null)
                  Text(
                    l10n.helpRequestCount(tickets.length),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (snapshot.hasError)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.helpTicketsError,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  AppLinkButton(label: l10n.retry, onPressed: _refresh),
                ],
              )
            else if (tickets == null)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: AppLoadingIndicator()),
              )
            else if (tickets.isEmpty)
              Text(
                l10n.helpNoRequests,
                style: const TextStyle(color: AppColors.textSecondary),
              )
            else
              for (final ticket in tickets)
                _TicketTile(ticket: ticket, onTap: () => _open(ticket)),
          ],
        );
      },
    );
  }
}

/// Nhãn trạng thái của một yêu cầu: xanh dương khi đang xử lý, xanh lá khi xong
class SupportStatusChip extends StatelessWidget {
  const SupportStatusChip({super.key, required this.resolved});
  final bool resolved;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: resolved ? AppColors.successBg : AppColors.infoBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        resolved ? l10n.helpStatusResolved : l10n.helpStatusOpen,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: resolved ? AppColors.success : AppColors.info,
        ),
      ),
    );
  }
}

class _TicketTile extends StatelessWidget {
  const _TicketTile({required this.ticket, required this.onTap});
  final SupportTicket ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final date = DateFormat('dd/MM');
    final reply = ticket.lastReplyAt;
    return InkWell(
      key: ValueKey('help-ticket-${ticket.id}'),
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ticket.subject,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    reply == null
                        ? l10n.helpTicketSent(
                            date.format(ticket.createdAt.toLocal()),
                          )
                        : l10n.helpTicketReplied(date.format(reply.toLocal())),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SupportStatusChip(resolved: ticket.resolved),
          ],
        ),
      ),
    );
  }
}

class _Breadcrumb extends StatelessWidget {
  const _Breadcrumb({required this.onHome});
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const style = TextStyle(fontSize: 13, color: Colors.white70);
    return Row(
      children: [
        InkWell(
          onTap: onHome,
          child: Text(l10n.helpBreadcrumbHome, style: style),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6),
          child: Icon(AppIcons.chevronRight, size: 14, color: Colors.white70),
        ),
        Text(l10n.helpCenterTitle, style: style.copyWith(color: Colors.white)),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.busy,
    required this.onSearch,
    this.withButton = false,
  });
  final TextEditingController controller;
  final bool busy;
  final Future<void> Function([String?]) onSearch;
  final bool withButton;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final field = TextField(
      key: const ValueKey('help-search'),
      controller: controller,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => onSearch(),
      decoration: InputDecoration(
        hintText: withButton ? l10n.helpSearchHint : l10n.helpSearchHintShort,
        prefixIcon: const Icon(AppIcons.search, size: 20),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
    );
    if (!withButton) return field;
    return Row(
      children: [
        Expanded(child: field),
        const SizedBox(width: 10),
        SizedBox(
          height: 48,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.actionPrimaryDark,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: busy ? null : () => onSearch(),
            child: Text(l10n.helpSearchAction),
          ),
        ),
      ],
    );
  }
}

class _PopularSearches extends StatelessWidget {
  const _PopularSearches({required this.onPick, this.onDark = false});
  final Future<void> Function([String?]) onPick;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          l10n.helpPopular,
          style: TextStyle(
            fontSize: 13,
            color: onDark ? Colors.white70 : AppColors.textSecondary,
          ),
        ),
        for (final term in [
          l10n.helpPopularTopup,
          l10n.helpPopularBoost,
          l10n.professionalTitle,
          l10n.helpPopularReport,
        ])
          // Chip tự vẽ thay cho ActionChip: trên web ActionChip phủ nền trắng
          // lên băng xanh, chữ trắng bị mất
          Material(
            key: ValueKey('help-popular-$term'),
            color: onDark
                ? Colors.white.withValues(alpha: 0.16)
                : AppColors.surface,
            shape: StadiumBorder(
              side: BorderSide(
                color: onDark ? Colors.white38 : AppColors.border,
              ),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => onPick(term),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                child: Text(
                  term,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: onDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _TopicGrid extends StatelessWidget {
  const _TopicGrid({required this.topics, required this.columns});
  final List<HelpTopic> topics;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final wide = columns > 2;
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final topic in topics)
              SizedBox(
                width: width,
                child: _Box(
                  padding: EdgeInsets.zero,
                  child: InkWell(
                    key: ValueKey('help-topic-${topic.id}'),
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => context.push(topic.location()),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppColors.actionSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              topic.icon,
                              size: 18,
                              color: AppColors.actionPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            topic.text(l10n).$1,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (wide) ...[
                            const SizedBox(height: 4),
                            Text(
                              topic.text(l10n).$2,
                              style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.4,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
  );
}

class _Box extends StatelessWidget {
  const _Box({required this.child, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.border),
    ),
    child: Material(color: Colors.transparent, child: child),
  );
}
