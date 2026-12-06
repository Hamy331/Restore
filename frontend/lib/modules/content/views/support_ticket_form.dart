import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';

import '../models/support_ticket.dart';
import '../repositories/support_repository.dart';

/// Gửi yêu cầu hỗ trợ mới: bottom sheet trên mobile, dialog trên desktop.
/// Trả về id yêu cầu vừa tạo, null nếu người dùng đóng.
Future<String?> showSupportTicketForm(
  BuildContext context,
  SupportRepository repository,
) {
  final form = _TicketForm(repository: repository);
  if (isDesktopLayout(context)) {
    return showDialog<String>(
      context: context,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: form,
        ),
      ),
    );
  }
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: form,
    ),
  );
}

class _TicketForm extends StatefulWidget {
  const _TicketForm({required this.repository});
  final SupportRepository repository;

  @override
  State<_TicketForm> createState() => _TicketFormState();
}

class _TicketFormState extends State<_TicketForm> {
  final _subject = TextEditingController();
  final _content = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _subject.addListener(_changed);
    _content.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _subject.dispose();
    _content.dispose();
    super.dispose();
  }

  bool get _valid {
    final subject = _subject.text.trim().length;
    final content = _content.text.trim().length;
    return subject >= supportSubjectMin &&
        subject <= supportSubjectMax &&
        content >= supportContentMin &&
        content <= supportContentMax;
  }

  Future<void> _send() async {
    if (_busy || !_valid) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final id = await widget.repository.create(
        _subject.text.trim(),
        _content.text.trim(),
      );
      if (mounted) Navigator.of(context).pop(id);
    } on SupportException catch (error) {
      if (mounted) {
        setState(
          () => _error =
              error.message ?? AppLocalizations.of(context)!.helpSendError,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final desktop = isDesktopLayout(context);
    const label = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: AppColors.textSecondary,
    );
    const hint = TextStyle(fontSize: 12, color: AppColors.textSecondary);
    return SingleChildScrollView(
      key: const ValueKey('support-ticket-form'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!desktop)
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.helpSendRequest,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.close,
                onPressed: _busy ? null : () => Navigator.of(context).pop(),
                icon: const Icon(AppIcons.close),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(l10n.helpSubjectLabel, style: label),
          const SizedBox(height: 6),
          TextField(
            key: const ValueKey('support-subject'),
            controller: _subject,
            enabled: !_busy,
            maxLength: supportSubjectMax,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(counterText: ''),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.helpSubjectRange(supportSubjectMin, supportSubjectMax),
                  style: hint,
                ),
              ),
              Text('${_subject.text.length}/$supportSubjectMax', style: hint),
            ],
          ),
          const SizedBox(height: 12),
          Text(l10n.helpContentLabel, style: label),
          const SizedBox(height: 6),
          TextField(
            key: const ValueKey('support-content'),
            controller: _content,
            enabled: !_busy,
            minLines: 4,
            maxLines: 8,
            maxLength: supportContentMax,
            decoration: const InputDecoration(counterText: ''),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.warningBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(AppIcons.lock, size: 18, color: AppColors.warning),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.helpNoPasswordWarning,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      color: AppColors.warning,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: const TextStyle(color: AppColors.error)),
          ],
          const SizedBox(height: 16),
          AppPrimaryActionButton(
            key: const ValueKey('support-send'),
            label: l10n.helpSendAction,
            isLoading: _busy,
            onPressed: _valid && !_busy ? _send : null,
          ),
        ],
      ),
    );
  }
}
