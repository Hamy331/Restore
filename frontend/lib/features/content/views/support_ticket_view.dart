import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/features/content/bloc/support/support_cubit.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/utils/app_image_provider.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';
import 'package:restore/shared/widgets/app_load_error_view.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';

import '../models/support_ticket.dart';
import '../repositories/support_repository.dart';
import 'community_content_view.dart';
import 'support_ticket_form.dart';

/// Hội thoại của một yêu cầu hỗ trợ (`/support/tickets/:id`), mở từ Trung tâm
/// trợ giúp hoặc từ thông báo SUPPORT_REPLIED.
class SupportTicketView extends StatelessWidget {
  const SupportTicketView({super.key, required this.ticketId, this.repository});

  static const path = '/support/tickets/:id';
  static String location(String id) =>
      '/support/tickets/${Uri.encodeComponent(id)}';

  final String ticketId;
  final SupportRepository? repository;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SupportCubit(repository: repository),
    child: _SupportTicketViewBody(ticketId: ticketId),
  );
}

class _SupportTicketViewBody extends StatefulWidget {
  const _SupportTicketViewBody({required this.ticketId});
  final String ticketId;
  @override
  State<_SupportTicketViewBody> createState() => _SupportTicketViewState();
}

class _SupportTicketViewState extends State<_SupportTicketViewBody> {
  late final _cubit = context.read<SupportCubit>();
  late Future<SupportTicket?> _ticket = _cubit.ticket(widget.ticketId);
  final _reply = TextEditingController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _reply.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  void _reload() {
    final ticket = _cubit.ticket(widget.ticketId);
    setState(() {
      _ticket = ticket;
    });
  }

  @override
  void didUpdateWidget(_SupportTicketViewBody old) {
    super.didUpdateWidget(old);
    // Mở yêu cầu khác trên cùng màn (VD bấm thông báo khi đang xem): tải lại
    if (old.ticketId != widget.ticketId) {
      _reply.clear();
      _reload();
    }
  }

  void _back() =>
      context.canPop() ? context.pop() : context.go(CommunityContentView.path);

  Future<void> _send() async {
    final text = _reply.text.trim();
    if (_sending || text.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _sending = true);
    try {
      await _cubit.reply(widget.ticketId, text);
      if (!mounted) return;
      _reply.clear();
      _reload();
    } on SupportException catch (error) {
      if (mounted) {
        TSnackBarHelper.showError(
          context,
          message: error.message ?? l10n.helpSendError,
        );
        // Admin có thể vừa đóng yêu cầu: tải lại để thấy trạng thái mới
        _reload();
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _newTicket() async {
    final l10n = AppLocalizations.of(context)!;
    final id = await showSupportTicketForm(context, _cubit);
    if (!mounted || id == null) return;
    TSnackBarHelper.showSuccess(context, message: l10n.helpSent);
    if (id.isNotEmpty) context.pushReplacement(SupportTicketView.location(id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<SupportTicket?>(
      future: _ticket,
      builder: (context, snapshot) {
        final ticket = snapshot.data;
        final Widget body;
        if (snapshot.hasError) {
          body = AppLoadErrorView(
            title: l10n.helpTicketsError,
            onRetry: _reload,
          );
        } else if (snapshot.connectionState != ConnectionState.done &&
            ticket == null) {
          body = const Center(child: AppLoadingIndicator());
        } else if (ticket == null) {
          body = AppLoadErrorView(
            title: l10n.helpTicketMissing,
            onRetry: _reload,
          );
        } else {
          body = _thread(context, ticket);
        }
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(l10n.helpTicketTitle),
            leading: IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: _back,
              icon: const Icon(AppIcons.back),
            ),
            actions: [
              if (ticket != null)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: SupportStatusChip(resolved: ticket.resolved),
                  ),
                ),
            ],
          ),
          body: body,
        );
      },
    );
  }

  Widget _thread(BuildContext context, SupportTicket ticket) {
    final l10n = AppLocalizations.of(context)!;
    final sent = DateFormat('HH:mm · dd/MM/yyyy');
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ticket.subject,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.helpTicketSentAt(
                      sent.format(ticket.createdAt.toLocal()),
                    ),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            Expanded(
              child: ListView(
                key: const ValueKey('support-thread'),
                padding: const EdgeInsets.all(16),
                children: [
                  for (final message in ticket.messages)
                    _Bubble(message: message),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: ticket.resolved
                    ? Column(
                        key: const ValueKey('support-resolved'),
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.helpTicketResolvedNote,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          AppPrimaryActionButton(
                            key: const ValueKey('support-new-ticket'),
                            label: l10n.helpNewRequest,
                            onPressed: _newTicket,
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: TextField(
                              key: const ValueKey('support-reply'),
                              controller: _reply,
                              enabled: !_sending,
                              minLines: 1,
                              maxLines: 4,
                              maxLength: supportContentMax,
                              decoration: InputDecoration(
                                counterText: '',
                                hintText: l10n.helpReplyHint,
                                filled: true,
                                fillColor: AppColors.fill,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            key: const ValueKey('support-reply-send'),
                            tooltip: l10n.helpSendAction,
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.actionPrimary,
                            ),
                            onPressed: _sending || _reply.text.trim().isEmpty
                                ? null
                                : _send,
                            icon: const Icon(
                              AppIcons.send,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tin của người dùng ở bên phải nền xanh nhạt, tin RoundStore ở bên trái nền trắng
class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});
  final SupportMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mine = !message.isAdmin;
    final time = DateFormat('HH:mm').format(message.createdAt.toLocal());
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: mine
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!mine) ...[
                    Container(
                      width: 16,
                      height: 16,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.actionPrimaryDark,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'R',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    '${mine ? l10n.helpYou : 'RoundStore'} · $time',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: mine ? AppColors.actionSoft : AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: mine ? null : Border.all(color: AppColors.border),
                ),
                child: SelectableText(
                  message.content,
                  style: const TextStyle(height: 1.45),
                ),
              ),
              if (message.images.isNotEmpty) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: mine ? WrapAlignment.end : WrapAlignment.start,
                  children: [
                    for (final path in message.images)
                      _AttachedPhoto(key: ValueKey(path), path: path),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Ảnh người dùng đính kèm; bấm để xem lớn
class _AttachedPhoto extends StatelessWidget {
  const _AttachedPhoto({super.key, required this.path});
  final String path;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(10),
    onTap: () => showDialog<void>(
      context: context,
      builder: (dialog) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        clipBehavior: Clip.antiAlias,
        child: GestureDetector(
          onTap: () => Navigator.of(dialog).pop(),
          child: InteractiveViewer(
            child: Image(
              image: appImageProvider(path, decodeWidth: 1600),
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image(
        image: appImageProvider(path, decodeWidth: 240),
        width: 88,
        height: 88,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          width: 88,
          height: 88,
          color: AppColors.border,
          child: const Icon(Icons.broken_image_outlined),
        ),
      ),
    ),
  );
}
