import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/core/utils/formatters/currency_formatter.dart';
import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/listings/views/product_detail/product_detail_view.dart';
import 'package:restore/features/listings/views/product_detail/widgets/product_detail_offer_sheet.dart';
import 'package:restore/features/location/models/address_info.dart';
import 'package:restore/features/location/widgets/address_picker_sheet.dart';
import 'package:restore/services/device_location_service.dart';
import 'package:restore/shared/utils/app_image_provider.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';

import '../../bloc/conversation/conversation_cubit.dart';
import '../../bloc/conversation/conversation_state.dart';
import '../../models/chat_models.dart';
import '../../repositories/chat_repository.dart';
import '../../widgets/chat_composer.dart';
import '../../widgets/chat_message_bubble.dart';
import '../../widgets/chat_product_preview.dart';
import '../../widgets/online_dot.dart';
import '../../widgets/trade_panel.dart';
import 'chat_info_view.dart';

/// Màn một cuộc trò chuyện. Chỉ giữ trạng thái của ô soạn tin và danh sách;
/// dữ liệu nằm ở [ConversationCubit].
class LiveChatConversationMobileView extends StatefulWidget {
  const LiveChatConversationMobileView({super.key, this.onBack});

  /// Nhúng trong cửa sổ chat nổi: quay về danh sách thay vì đóng trang
  final VoidCallback? onBack;

  @override
  State<LiveChatConversationMobileView> createState() =>
      _LiveChatConversationMobileViewState();
}

class _LiveChatConversationMobileViewState
    extends State<LiveChatConversationMobileView> {
  final _composer = TextEditingController();
  final _scrollController = ScrollController();
  final _focus = FocusNode();
  bool _openingOffer = false;
  bool _uploading = false;

  /// Ảnh/video đã chọn, gửi lần lượt từng tệp khi bấm Gửi
  final List<ChatDraftAttachment> _attachments = [];

  /// Sản phẩm chọn từ trang Thông tin để gắn vào tin sắp gửi
  ChatProduct? _quoted;

  ConversationCubit get _cubit => context.read<ConversationCubit>();
  AppLocalizations get _l => AppLocalizations.of(context)!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) ?? true) _cubit.markVisible();
  }

  @override
  void dispose() {
    _focus.dispose();
    _composer.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _notice(String value) => TSnackBarHelper.showNotice(context, value);

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/messages');
    }
  }

  /// Mở trang Thông tin; quay về có thể ẩn hội thoại hoặc chọn sản phẩm để nhắn
  Future<void> _openInfo(ChatConversation chat) async {
    final result = await Navigator.push<ChatInfoResult>(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: _cubit,
          child: ChatInfoView(chat: chat),
        ),
      ),
    );
    if (!mounted) return;
    if (result?.hidden == true) {
      context.go('/messages');
      return;
    }
    final selected = result?.selection;
    if (selected == null) {
      await _cubit.load(silent: true);
      return;
    }
    await _cubit.selectProduct(selected.contextId);
    if (mounted) {
      setState(() => _quoted = selected.product);
      _focus.requestFocus();
    }
  }

  Future<void> _attach(ChatAttachKind kind) async {
    try {
      switch (kind) {
        case ChatAttachKind.address:
          await _pickAddress();
        case ChatAttachKind.media:
          await _pickMedia();
      }
    } catch (_) {
      if (mounted) _notice(_l.chatPickFailed);
    }
  }

  /// Chọn địa chỉ (gợi ý lại địa chỉ gửi lần trước) rồi chèn vào ô soạn tin
  Future<void> _pickAddress() async {
    const storage = FlutterSecureStorage();
    final key = 'chat_address_${_cubit.state.selfId}';
    AddressInfo? initial;
    try {
      final value = await storage.read(key: key);
      if (value != null) {
        initial = AddressInfo.fromJson(
          jsonDecode(value) as Map<String, dynamic>,
        );
      }
    } catch (_) {
      /* A saved address is optional. */
    }
    if (!mounted) return;
    final address = await showAddressPickerSheet(
      context,
      initial: initial,
      deviceLocationService: DeviceLocationService(),
    );
    if (!mounted || address == null) return;
    _composer.value = TextEditingValue(
      text: [
        if (_composer.text.trim().isNotEmpty) _composer.text.trim(),
        address.fullLabel,
      ].join('\n'),
    );
    _focus.requestFocus();
    try {
      await storage.write(key: key, value: jsonEncode(address.toJson()));
    } catch (_) {
      /* The draft is already available. */
    }
  }

  /// Chọn nhiều ảnh (mỗi ảnh tối đa 5 MB) hoặc video (tối đa 25 MB) để gửi
  /// kèm, tổng cộng tối đa [chatMaxAttachments] tệp chờ gửi
  Future<void> _pickMedia() async {
    final remaining = chatMaxAttachments - _attachments.length;
    if (remaining <= 0) return;
    final picker = ImagePicker();
    // pickMultipleMedia không nhận limit dưới 2
    final files = remaining == 1
        ? [
            ?await picker.pickMedia(
              maxWidth: 1920,
              imageQuality: 85,
              requestFullMetadata: false,
            ),
          ]
        : await picker.pickMultipleMedia(
            limit: remaining,
            maxWidth: 1920,
            imageQuality: 85,
            requestFullMetadata: false,
          );
    if (files.isEmpty || !mounted) return;
    final accepted = <ChatDraftAttachment>[];
    int? tooLargeMb;
    for (final file in files.take(remaining)) {
      final item = ChatDraftAttachment(file: file, clientId: newChatClientId());
      final limitMb = item.isVideo ? 25 : 5;
      if (await file.length() > limitMb * 1024 * 1024) {
        tooLargeMb ??= limitMb;
      } else {
        accepted.add(item);
      }
    }
    if (!mounted) return;
    if (tooLargeMb != null) _notice(_l.chatFileTooLarge(tooLargeMb));
    if (accepted.isEmpty) return;
    setState(() => _attachments.addAll(accepted));
  }

  Future<void> _makeOffer(ChatProduct product) async {
    if (_openingOffer) return;
    setState(() => _openingOffer = true);
    try {
      final detail = await _cubit.productDetail(product.id);
      if (!mounted) return;
      if (!detail.isAvailable || !detail.canMakeOffer || detail.isOwner) {
        throw StateError('Offer unavailable');
      }
      final id = await showProductOfferSheet(context, detail);
      if (mounted && id != null) await _cubit.load(silent: true);
    } catch (_) {
      if (mounted) {
        TSnackBarHelper.showError(context, message: _l.productActionFailed);
      }
    } finally {
      if (mounted) setState(() => _openingOffer = false);
    }
  }

  /// Gửi tệp đính kèm (nếu có) rồi tới chữ trong ô soạn tin
  Future<void> _send() async {
    final cubit = _cubit;
    if (_uploading || cubit.state.conversation?.blocked == true) return;
    if (_attachments.isNotEmpty && !await _uploadAttachments(cubit)) return;
    if (!mounted) return;
    final text = _composer.text;
    if (text.trim().isEmpty) return;
    final listingId = _quoted?.id;
    _composer.clear();
    setState(() => _quoted = null);
    final delivery = cubit.send(text, listingId: listingId);
    _scrollToLatest();
    await delivery;
  }

  /// Gửi lần lượt từng tệp; tệp gửi xong rời khỏi ô soạn tin. false khi một
  /// tệp lỗi: giữ tệp đó, các tệp sau và chữ để người dùng gửi lại
  Future<bool> _uploadAttachments(ConversationCubit cubit) async {
    setState(() => _uploading = true);
    try {
      while (_attachments.isNotEmpty) {
        final item = _attachments.first;
        final message = await cubit.upload(
          item.clientId,
          await item.file.readAsBytes(),
        );
        if (!mounted) return false;
        setState(() => _attachments.remove(item));
        cubit.acceptMessage(message);
        _scrollToLatest();
      }
      return true;
    } catch (error) {
      if (mounted) {
        _notice(
          error is DioException && error.response?.statusCode == 415
              ? _l.chatUnsupportedFile
              : _l.chatUploadFailed,
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _loadOlder() async {
    try {
      await _cubit.older();
    } catch (_) {
      if (mounted) _notice(_l.chatOlderFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: BlocConsumer<ConversationCubit, ConversationState>(
          listenWhen: (previous, current) => current.sendFailed,
          listener: (context, state) => TSnackBarHelper.showError(
            context,
            message: AppLocalizations.of(context)!.chatSendFailed,
          ),
          builder: (context, state) {
            final chat = state.conversation;
            final person = chat?.otherUser;
            final trade = chat?.trade;
            final canTrade = chat?.blocked == false && trade != null;
            final agreed = canTrade && trade.agreement != null;
            Widget agreedPanel({bool embedded = false}) => TradePanel(
              key: ValueKey('agreed-header-${trade!.contextId}'),
              trade: trade,
              conversation: chat!,
              refresh: () => _cubit.load(silent: true),
              embedded: embedded,
              showAgreementSummary: !embedded,
            );
            return Column(
              children: [
                _TopBar(
                  person: person,
                  onBack: widget.onBack ?? _back,
                  onInfo: chat == null ? null : () => _openInfo(chat),
                ),
                const Divider(height: 1, color: Color(0xFFF0F2F5)),
                if (trade?.product case final product?)
                  _ProductCard(
                    product: product,
                    agreedPrice: trade!.agreement?.price,
                    agreedPanel: agreed ? agreedPanel(embedded: true) : null,
                    // Mua / Trả giá nằm sẵn trên thẻ tin ghim, không chen vào
                    // giữa các tin nhắn
                    actionLabel: canTrade && !agreed && trade.canOffer
                        ? (trade.fixedPrice
                              ? _l.productBuy
                              : _l.productMakeOffer)
                        : null,
                    onAction: _openingOffer ? null : () => _makeOffer(product),
                  ),
                if (agreed && trade.product == null) agreedPanel(),
                if (state.loading)
                  const Expanded(child: Center(child: AppLoadingIndicator()))
                else if (state.failed)
                  Expanded(
                    child: Center(
                      child: TextButton(
                        onPressed: _cubit.load,
                        child: Text(_l.chatLoadFailed),
                      ),
                    ),
                  )
                else
                  Expanded(child: _messageList(state)),
                if (chat?.blocked == true)
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(_l.chatBlockedNotice),
                    ),
                  )
                else
                  ChatComposer(
                    controller: _composer,
                    focusNode: _focus,
                    enabled: person != null,
                    uploading: _uploading,
                    quoted: _quoted,
                    attachments: List.unmodifiable(_attachments),
                    onAttach: _attach,
                    onSend: _send,
                    onClearQuote: () => setState(() => _quoted = null),
                    onRemoveAttachment: (item) =>
                        setState(() => _attachments.remove(item)),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Danh sách tin, mới nhất ở dưới cùng (ListView đảo ngược). Hàng đầu tiên
  /// có thể là trạng thái đề nghị chưa có tin riêng; hàng cuối là nút Xem tin
  /// cũ hơn. Nút Mua / Trả giá nằm trên thẻ tin ghim ở đầu hội thoại.
  Widget _messageList(ConversationState state) {
    final chat = state.conversation;
    final trade = chat?.trade;
    final messages = state.messages;
    final canTrade = chat?.blocked == false && trade != null;
    final pendingOffer = canTrade && trade.agreement == null
        ? trade.offer
        : null;
    final hasOfferRow =
        trade?.offer != null &&
        messages.any((m) => m.offerId == trade!.offer!.id);
    final showTradeRow =
        canTrade &&
        trade.agreement == null &&
        !hasOfferRow &&
        trade.offer != null;
    final extraRows = showTradeRow ? 1 : 0;
    Widget tradePanel({bool offerContentShown = false}) => TradePanel(
      key: ValueKey('trade-${trade!.contextId}-${trade.offer?.id}'),
      trade: trade,
      conversation: chat!,
      refresh: () => _cubit.load(silent: true),
      embedded: true,
      offerContentShown: offerContentShown,
    );
    final lastMine = messages.where(state.isMine).lastOrNull;
    final rowIndices = {
      for (var i = 0; i < messages.length; i++)
        messages[i].rowKey: messages.length - 1 - i + extraRows,
      if (showTradeRow) 'inline-trade': 0,
    };
    return Align(
      alignment: Alignment.topCenter,
      child: ListView.builder(
        shrinkWrap: true,
        controller: _scrollController,
        padding: const EdgeInsets.all(14),
        reverse: true,
        findChildIndexCallback: (key) =>
            key is ValueKey<String> ? rowIndices[key.value] : null,
        itemCount: messages.length + extraRows + (state.hasOlder ? 1 : 0),
        itemBuilder: (context, offset) {
          if (showTradeRow && offset == 0) {
            return _InlineTradeRow(
              key: const ValueKey('inline-trade'),
              panel: tradePanel(),
            );
          }
          final messageOffset = offset - extraRows;
          if (messageOffset == messages.length) {
            return TextButton(
              onPressed: _loadOlder,
              child: Text(_l.chatShowOlder),
            );
          }
          final index = messages.length - 1 - messageOffset;
          final message = messages[index];
          final firstOfDay =
              index == 0 ||
              !DateUtils.isSameDay(
                message.createdAt,
                messages[index - 1].createdAt,
              );
          final isTradeOffer =
              trade?.offer != null && message.offerId == trade!.offer!.id;
          return Column(
            key: ValueKey(message.rowKey),
            children: [
              if (firstOfDay) _DayDivider(message.createdAt),
              ChatMessageBubble(
                key: const ValueKey('message-bubble'),
                message: message,
                thread: _cubit.conversationId,
                mine: state.isMine(message),
                offerAccepted:
                    canTrade && trade.agreement != null && isTradeOffer,
                tradePanel: pendingOffer != null && isTradeOffer
                    ? tradePanel(offerContentShown: true)
                    : null,
                // Tin cuối mình gửi: Đã gửi / Đã xem
                seen: message.delivery == null && message.id == lastMine?.id
                    ? (message.sequence ?? 0) <= (chat?.otherReadSequence ?? 0)
                    : null,
                onOpenProduct: message.product == null
                    ? null
                    : () => context.push(
                        ProductDetailView.location(message.product!.id),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Thanh trên cùng: quay lại, người đang trò chuyện, nút Thông tin
class _TopBar extends StatelessWidget {
  const _TopBar({required this.person, required this.onBack, this.onInfo});
  final ChatPerson? person;
  final VoidCallback onBack;
  final VoidCallback? onInfo;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Material(
      color: AppColors.surface,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kToolbarHeight),
        child: Row(
          children: [
            IconButton(
              tooltip: l.back,
              onPressed: onBack,
              icon: const Icon(AppIcons.back),
            ),
            if (person case final person?) _PersonHeader(person: person),
            if (onInfo != null)
              IconButton(
                tooltip: l.chatInfo,
                icon: const Icon(Icons.format_list_bulleted),
                onPressed: onInfo,
              ),
          ],
        ),
      ),
    );
  }
}

class _PersonHeader extends StatelessWidget {
  const _PersonHeader({required this.person});
  final ChatPerson person;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Row(
      children: [
        CircleAvatar(
          radius: 19,
          backgroundImage: person.avatarUrl != null
              ? appImageProvider(person.avatarUrl!)
              : null,
          child: person.avatarUrl == null
              ? Text(person.fullName.isEmpty ? '?' : person.fullName[0])
              : null,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                person.fullName,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                activityLabel(person, AppLocalizations.of(context)!),
                style: TextStyle(
                  fontSize: 11,
                  color: person.isOnline
                      ? chatOnlineColor
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Thẻ sản phẩm đang trao đổi ở đầu hội thoại: nút nhỏ Mua (giá cố định) hoặc
/// Trả giá khi người mua còn đề nghị được; đã chốt giá thì kèm giá chốt và
/// thao tác đánh giá
class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    this.agreedPrice,
    this.agreedPanel,
    this.actionLabel,
    this.onAction,
  });
  final ChatProduct product;
  final num? agreedPrice;
  final Widget? agreedPanel;

  /// Nhãn nút Mua / Trả giá; null thì không có nút
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final price = agreedPrice;
    return Container(
      key: const ValueKey('chat-product-header'),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: ChatProductPreview(
                  product: product,
                  priceLabel: price == null
                      ? null
                      : '${l.offerAcceptedStatus} · ${CurrencyFormatter.formatVnd(price, locale: Localizations.localeOf(context).toLanguageTag())}',
                  priceColor: price == null ? null : AppColors.success,
                  onTap: () =>
                      context.push(ProductDetailView.location(product.id)),
                ),
              ),
              if (actionLabel case final label?) ...[
                const SizedBox(width: 10),
                // Đánh giá chỉ mở sau khi người bán chấp nhận đề nghị
                Tooltip(
                  message: l.reviewNeedsDealHint,
                  child: FilledButton(
                    key: const ValueKey('chat-product-action'),
                    onPressed: onAction,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      visualDensity: VisualDensity.compact,
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: Text(label),
                  ),
                ),
              ],
            ],
          ),
          if (agreedPanel case final panel?) ...[
            const SizedBox(height: 8),
            panel,
          ],
        ],
      ),
    );
  }
}

/// Trạng thái đề nghị chưa có tin riêng (VD vừa huỷ), ở cuối hội thoại
class _InlineTradeRow extends StatelessWidget {
  const _InlineTradeRow({super.key, required this.panel});
  final Widget panel;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 320),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.actionSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: panel,
    ),
  );
}

/// Ngày, hiện trước tin đầu tiên của mỗi ngày
class _DayDivider extends StatelessWidget {
  const _DayDivider(this.date);
  final DateTime date;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Text(
      DateFormat(
        'EEEE, dd/MM/yyyy',
        Localizations.localeOf(context).languageCode,
      ).format(date),
      style: Theme.of(context).textTheme.bodySmall,
    ),
  );
}
