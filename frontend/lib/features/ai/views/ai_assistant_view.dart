import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/ui/responsive/responsive_content.dart';
import '../../../l10n/app_localizations.dart';
import '../bloc/ai_assistant_cubit.dart';
import 'widgets/assistant_answer.dart';
import 'widgets/chat_bubble.dart';
import 'widgets/quick_prompts.dart';
import 'widgets/recent_chats_sheet.dart';
import 'widgets/typing_indicator.dart';

/// Màn hình trợ lý AI. Bố cục từ trên xuống:
/// AppBar → danh sách tin nhắn ([_buildMessages]) → gợi ý nhanh ([QuickPrompts])
/// → ô nhập ([_buildComposer]). Nút gửi gọi [_send] để chuyển
/// câu hỏi sang [AiAssistantCubit.submitted].
class AiAssistantView extends StatefulWidget {
  const AiAssistantView({super.key, this.initialQuestion, this.onClose});
  final String? initialQuestion;

  /// Cửa sổ AI nổi trên desktop: nút thu nhỏ ở góc phải đầu cửa sổ
  final VoidCallback? onClose;
  @override
  State<AiAssistantView> createState() => _AiAssistantViewState();
}

class _AiAssistantViewState extends State<AiAssistantView> {
  late final _input = TextEditingController(text: widget.initialQuestion ?? '');
  late final _inputFocus = FocusNode(onKeyEvent: _onInputKey);
  final _scroll = ScrollController();

  /// Người dùng đã cuộn lên xa cuối danh sách: hiện nút mũi tên xuống và
  /// không tự cuộn khi có tin mới
  bool _awayFromEnd = false;

  /// Vừa gửi câu hỏi khi đang đọc ở trên: lần đổi state tới thì về cuối
  bool _returnToEnd = false;
  late int _historyLoads;

  AiAssistantCubit get _cubit => context.read<AiAssistantCubit>();

  @override
  void initState() {
    super.initState();
    _historyLoads = _cubit.historyLoads;
    WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToEnd());
    _scroll.addListener(_updateAwayFromEnd);
  }

  @override
  void dispose() {
    _input.dispose();
    _inputFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AiAssistantCubit, AiAssistantState>(
      listener: (context, state) => _onStateChanged(),
      builder: (context, state) => Scaffold(
        backgroundColor: Colors.white,
        appBar: _buildAppBar(context, state),
        body: SafeArea(
          child: ResponsiveContent(
            maxWidth: 720,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(child: _buildMessages(context, state)),
                      if (_awayFromEnd) _buildScrollToEndButton(context),
                    ],
                  ),
                ),
                QuickPrompts(enabled: state.canSend, onPick: _fillInput),
                _buildComposer(context, state),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Ô nhập và nút gửi dùng chung [_input].
  Widget _buildComposer(BuildContext context, AiAssistantState state) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFF0F0F0)),
        boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 14)],
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.aiRecentChats,
            icon: const Icon(Icons.history, color: Colors.black87),
            onPressed: state.busy ? null : _openRecentChats,
          ),
          Expanded(
            child: TextField(
              controller: _input,
              focusNode: _inputFocus,
              maxLength: 2000,
              minLines: 1,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: l10n.aiComposerHint,
                counterText: '',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.listingSend,
            icon: const Icon(Icons.send_outlined),
            onPressed: state.canSend
                ? () {
                    // Bấm nút thì đóng bàn phím để thấy câu trả lời
                    _inputFocus.unfocus();
                    _send();
                  }
                : null,
          ),
        ],
      ),
    );
  }

  /// Enter gửi câu hỏi, Shift + Enter xuống dòng. Đang chờ trả lời thì Enter
  /// không làm gì, chữ đã gõ vẫn còn.
  KeyEventResult _onInputKey(FocusNode node, KeyEvent event) {
    final enter =
        event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter;
    // Bộ gõ đang ghép chữ thì Enter là để chốt chữ, chưa phải gửi
    if (!enter ||
        event is KeyUpEvent ||
        HardwareKeyboard.instance.isShiftPressed ||
        _input.value.isComposingRangeValid) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) _send();
    return KeyEventResult.handled;
  }

  /// Nút Gửi và phím Enter gọi hàm này. Cubit nhận câu hỏi trước khi View xóa ô nhập.
  void _send() {
    if (_input.text.trim().isEmpty || !_cubit.state.canSend) return;
    _returnToEnd = _awayFromEnd;
    _cubit.submitted(_input.text);
    _input.clear();
  }

  void _updateAwayFromEnd() {
    final away = _scroll.position.extentAfter > 120;
    if (away != _awayFromEnd) setState(() => _awayFromEnd = away);
  }

  /// Vừa mở một cuộc chat cũ: tới thẳng tin mới nhất. Danh sách chỉ ước lượng
  /// chiều dài phần chưa hiện, nên nhảy lại tới khi chạm đúng cuối.
  void _jumpToEnd([int attempts = 10]) {
    if (!mounted || !_scroll.hasClients) return;
    if (_scroll.position.extentAfter > 0) {
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
      if (attempts > 0) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _jumpToEnd(attempts - 1),
        );
      }
    }
    _updateAwayFromEnd();
  }

  void _scrollToEnd() {
    if (mounted && _scroll.hasClients) {
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  /// Mỗi lần state đổi: mở chat cũ hoặc vừa gửi thì tới tin mới nhất, còn lại
  /// thì cuộn theo tin mới (trừ khi người dùng đang cuộn lên đọc)
  void _onStateChanged() {
    if (_historyLoads != _cubit.historyLoads || _returnToEnd) {
      _historyLoads = _cubit.historyLoads;
      _returnToEnd = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToEnd());
    } else if (!_awayFromEnd) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToEnd());
    }
  }

  /// Điền [text] vào ô nhập, đặt con trỏ ở cuối
  void _fillInput(String text) => _input.value = TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: text.length),
  );

  void _startOver() {
    _input.clear();
    _cubit.startOver();
    FocusScope.of(context).unfocus();
  }

  Future<void> _openRecentChats() async {
    final cubit = _cubit;
    final id = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => RecentChatsSheet(cubit: cubit),
    );
    if (id == null || !mounted) return;
    await cubit.openConversation(id);
    if (mounted && cubit.state.error == null) _input.clear();
  }

  /// Tiêu đề "RoundStore AI", nút bắt đầu lại và (trên desktop) nút thu nhỏ
  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    AiAssistantState state,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      foregroundColor: Colors.black87,
      elevation: 0,
      centerTitle: true,
      title: Column(
        children: [
          Text(
            l10n.restoreAi,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
          ),
          Text(
            l10n.aiByline,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: l10n.aiStartOver,
          icon: const Icon(Icons.edit_note_outlined),
          onPressed: state.busy ? null : _startOver,
        ),
        if (widget.onClose case final onClose?)
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: const Icon(Icons.keyboard_arrow_down),
            onPressed: onClose,
          ),
      ],
    );
  }

  /// Danh sách tin nhắn: lời chào (chat mới) → từng lượt hỏi + trả lời →
  /// "đang trả lời" → lỗi kèm nút thử lại
  Widget _buildMessages(BuildContext context, AiAssistantState state) {
    final l10n = AppLocalizations.of(context)!;
    final startedAt = _cubit.startedAt;
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.all(16),
      children: [
        if (startedAt != null) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Text(
              MaterialLocalizations.of(context).formatMediumDate(startedAt),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ),
          ChatBubble(child: Text(l10n.aiWelcome)),
          ChatBubble(child: Text(l10n.aiOpeningQuestion)),
        ],
        for (final turn in state.turns) ...[
          ChatBubble(outgoing: true, child: Text(turn.input)),
          if (turn.reply case final reply?)
            AssistantAnswer(
              reply: reply,
              latest: identical(turn, state.turns.last),
              onSuggestion: state.canSend ? _cubit.submitted : null,
            ),
        ],
        if (state.busy)
          TypingIndicator(
            key: const ValueKey('ai-typing'),
            semanticsLabel: l10n.aiAnswering,
            label: _stageLabel(l10n, state.stage),
          ),
        if (state.error case final error?)
          _ErrorBox(
            message: error,
            onRetry: state.canRetry ? _cubit.retry : null,
          ),
      ],
    );
  }

  /// Chữ nhỏ dưới ba chấm theo bước máy chủ báo; null = chỉ hiện ba chấm
  String? _stageLabel(AppLocalizations l10n, String? stage) => switch (stage) {
    'searching_listings' => l10n.aiSearchingListings,
    'reading_listings' => l10n.aiReadingListings,
    'searching_knowledge' => l10n.aiSearchingKnowledge,
    'reading_quota' => l10n.aiReadingQuota,
    _ => null,
  };

  /// Nút tròn mũi tên xuống, hiện khi người dùng đã cuộn lên
  Widget _buildScrollToEndButton(BuildContext context) => Positioned(
    bottom: 6,
    left: 0,
    right: 0,
    child: Center(
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(),
        elevation: 2,
        child: IconButton(
          tooltip: MaterialLocalizations.of(context).lastPageTooltip,
          icon: const Icon(Icons.arrow_downward, size: 20),
          onPressed: _scrollToEnd,
        ),
      ),
    ),
  );
}

/// Hộp báo lỗi đỏ; có [onRetry] thì kèm nút "Thử lại" (gửi lại lượt lỗi)
class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final onRetry = this.onRetry;
    return Container(
      padding: const EdgeInsets.all(12),
      color: AppColors.errorBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: const TextStyle(color: AppColors.error)),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context)!.retry),
            ),
        ],
      ),
    );
  }
}
