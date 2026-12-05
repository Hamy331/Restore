import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'dart:convert';
import 'package:restore/core/utils/formatters/currency_formatter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:restore/modules/location/models/address_info.dart';
import 'package:restore/modules/location/repositories/location_repository.dart';
import 'package:restore/modules/location/widgets/address_picker_sheet.dart';
import 'package:restore/services/device_location_service.dart';
import '../../repositories/chat_repository.dart';
import '../../widgets/chat_attachment.dart';
import 'chat_info_view.dart';
import 'package:flutter/material.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';
import 'package:restore/shared/utils/app_image_provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import '../../bloc/conversation/conversation_cubit.dart';
import '../../bloc/conversation/conversation_state.dart';
import '../../models/chat_models.dart';
import '../../widgets/trade_panel.dart';
import '../../utils/chat_error_text.dart';
import '../../widgets/chat_product_preview.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/modules/listings/repositories/product_detail_repository.dart';
import 'package:restore/modules/listings/views/product_detail/widgets/product_detail_offer_sheet.dart';
import 'package:restore/modules/listings/views/product_detail/product_detail_view.dart';

/// Chỉ giữ controller của ô soạn tin và danh sách; dữ liệu nằm ở cubit.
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
  final composer = TextEditingController();
  final scrollController = ScrollController();
  bool openingOffer = false;
  bool uploading = false;
  XFile? attachment;
  String? attachmentId;
  ChatProduct? quoted;
  final focus = FocusNode();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) ?? true) {
      context.read<ConversationCubit>().markVisible();
    }
  }

  void notice(String value) => TSnackBarHelper.showNotice(context, value);

  Future<void> manage(ChatConversation chat) async {
    final result = await Navigator.push<ChatInfoResult>(
      context,
      MaterialPageRoute(builder: (_) => ChatInfoView(chat: chat)),
    );
    if (!mounted) return;
    if (result?.hidden == true) {
      context.go('/messages');
      return;
    }
    final cubit = context.read<ConversationCubit>();
    final selected = result?.selection;
    if (selected == null) {
      await cubit.load(silent: true);
      return;
    }
    await cubit.selectProduct(selected.contextId);
    if (mounted) {
      setState(() => quoted = selected.product);
      focus.requestFocus();
    }
  }

  Future<void> choose(String action) async {
    final cubit = context.read<ConversationCubit>();
    try {
      if (action == 'address') {
        const storage = FlutterSecureStorage();
        final key = 'chat_address_${cubit.state.selfId}';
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
          locationRepository: ApiLocationRepository(),
          deviceLocationService: DeviceLocationService(),
        );
        if (!mounted || address == null) return;
        composer.value = TextEditingValue(
          text: [
            if (composer.text.trim().isNotEmpty) composer.text.trim(),
            address.fullLabel,
          ].join('\n'),
        );
        focus.requestFocus();
        try {
          await storage.write(key: key, value: jsonEncode(address.toJson()));
        } catch (_) {
          /* The draft is already available. */
        }
        return;
      }
      final file = await ImagePicker().pickMedia(
        maxWidth: 1920,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      if (file == null || !mounted) return;
      final video =
          file.mimeType?.startsWith('video/') == true ||
          RegExp(
            r'\.(mp4|mov|webm)$',
            caseSensitive: false,
          ).hasMatch(file.name);
      final limit = video ? 25 : 5;
      if (await file.length() > limit * 1024 * 1024) {
        if (mounted) {
          notice(AppLocalizations.of(context)!.chatFileTooLarge(limit));
        }
        return;
      }
      if (mounted) {
        setState(() {
          attachment = file;
          attachmentId = newChatClientId();
        });
      }
    } catch (_) {
      if (mounted) notice(AppLocalizations.of(context)!.chatPickFailed);
    }
  }

  Future<void> offer(ChatProduct product) async {
    if (openingOffer) return;
    setState(() => openingOffer = true);
    try {
      final detail = await ApiProductDetailRepository().getDetail(product.id);
      if (!mounted) return;
      if (!detail.isAvailable || !detail.canMakeOffer || detail.isOwner) {
        throw StateError('Offer unavailable');
      }
      final id = await showProductOfferSheet(context, detail);
      if (mounted && id != null) {
        await context.read<ConversationCubit>().load(silent: true);
      }
    } catch (_) {
      if (mounted) {
        TSnackBarHelper.showError(
          context,
          message: AppLocalizations.of(context)!.productActionFailed,
        );
      }
    } finally {
      if (mounted) setState(() => openingOffer = false);
    }
  }

  @override
  void dispose() {
    focus.dispose();
    composer.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Future<void> send() async {
    final cubit = context.read<ConversationCubit>();
    if (uploading || cubit.state.conversation?.blocked == true) {
      return;
    }
    final file = attachment;
    if (file != null) {
      setState(() => uploading = true);
      try {
        final message = await ApiChatRepository().upload(
          cubit.conversationId,
          attachmentId!,
          await file.readAsBytes(),
        );
        if (!mounted) return;
        setState(() => attachment = null);
        cubit.acceptMessage(message);
        scrollToLatest();
      } catch (error) {
        if (mounted) {
          notice(
            error is DioException && error.response?.statusCode == 415
                ? AppLocalizations.of(context)!.chatUnsupportedFile
                : AppLocalizations.of(context)!.chatUploadFailed,
          );
        }
        return;
      } finally {
        if (mounted) setState(() => uploading = false);
      }
    }
    if (!mounted) return;
    final text = composer.text;
    if (text.trim().isNotEmpty) {
      final listingId = quoted?.id;
      composer.clear();
      setState(() => quoted = null);
      final delivery = cubit.send(text, listingId: listingId);
      scrollToLatest();
      await delivery;
    }
  }

  void scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scrollController.hasClients) return;
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ConversationCubit>();
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: BlocConsumer<ConversationCubit, ConversationState>(
          listenWhen: (previous, current) => current.sendFailed,
          listener: (context, state) {
            if (state.sendFailed) {
              TSnackBarHelper.showError(
                context,
                message: AppLocalizations.of(context)!.chatSendFailed,
              );
            }
          },
          builder: (context, state) {
            final person = state.conversation?.otherUser;
            final trade = state.conversation?.trade;
            final messages = state.messages;
            final canTrade =
                state.conversation?.blocked == false && trade != null;
            final hasOfferRow =
                trade?.offer != null &&
                messages.any((m) => m.offerId == trade!.offer!.id);
            final showTradeRow =
                canTrade &&
                trade.agreement == null &&
                ((!hasOfferRow &&
                        (trade.offer != null || trade.agreement != null)) ||
                    trade.canOffer);
            final extraRows = showTradeRow ? 1 : 0;
            Widget tradePanel({bool offerContentShown = false}) => TradePanel(
              key: ValueKey('trade-${trade!.contextId}-${trade.offer?.id}'),
              trade: trade,
              conversation: state.conversation!,
              refresh: () => cubit.load(silent: true),
              embedded: true,
              offerContentShown: offerContentShown,
            );
            // Tin cuối mình gửi: hiện trạng thái Đã gửi / Đã xem
            final lastMine = messages.where(state.isMine).lastOrNull;
            final messageIndices = {
              for (var i = 0; i < messages.length; i++)
                messages[i].rowKey: messages.length - 1 - i + extraRows,
              if (showTradeRow) 'inline-trade': 0,
            };
            return Column(
              children: [
                Material(
                  color: AppColors.surface,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: kToolbarHeight,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: AppLocalizations.of(context)!.back,
                          onPressed:
                              widget.onBack ??
                              () {
                                if (context.canPop()) {
                                  context.pop();
                                } else {
                                  context.go('/messages');
                                }
                              },
                          icon: const Icon(AppIcons.back),
                        ),
                        if (person != null) _Header(person: person),
                        if (state.conversation case final chat?)
                          IconButton(
                            tooltip: AppLocalizations.of(context)!.chatInfo,
                            icon: const Icon(Icons.format_list_bulleted),
                            onPressed: () => manage(chat),
                          ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFF0F2F5)),
                if (trade?.product case final product?)
                  Container(
                    key: const ValueKey('chat-product-header'),
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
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
                        ChatProductPreview(
                          product: product,
                          priceLabel: trade!.agreement == null
                              ? null
                              : '${AppLocalizations.of(context)!.offerAcceptedStatus} · ${CurrencyFormatter.formatVnd(trade.agreement!.price, locale: Localizations.localeOf(context).toLanguageTag())}',
                          priceColor: trade.agreement == null
                              ? null
                              : AppColors.success,
                          onTap: () => context.push(
                            ProductDetailView.location(product.id),
                          ),
                        ),
                        if (canTrade && trade.agreement != null) ...[
                          const SizedBox(height: 8),
                          TradePanel(
                            key: ValueKey('agreed-header-${trade.contextId}'),
                            trade: trade,
                            conversation: state.conversation!,
                            refresh: () => cubit.load(silent: true),
                            embedded: true,
                            showAgreementSummary: false,
                          ),
                        ],
                      ],
                    ),
                  ),
                if (canTrade &&
                    trade.agreement != null &&
                    trade.product == null)
                  TradePanel(
                    key: ValueKey('agreed-header-${trade.contextId}'),
                    trade: trade,
                    conversation: state.conversation!,
                    refresh: () => cubit.load(silent: true),
                  ),
                if (state.loading)
                  const Expanded(child: Center(child: AppLoadingIndicator()))
                else if (state.failed)
                  Expanded(
                    child: Center(
                      child: TextButton(
                        onPressed: cubit.load,
                        child: Text(
                          AppLocalizations.of(context)!.chatLoadFailed,
                        ),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ListView.builder(
                        shrinkWrap: true,
                        controller: scrollController,
                        padding: const EdgeInsets.all(14),
                        reverse: true,
                        findChildIndexCallback: (key) => key is ValueKey<String>
                            ? messageIndices[key.value]
                            : null,
                        itemCount:
                            messages.length +
                            extraRows +
                            (state.hasOlder ? 1 : 0),
                        itemBuilder: (_, offset) {
                          if (showTradeRow && offset == 0) {
                            return Align(
                              key: const ValueKey('inline-trade'),
                              alignment: Alignment.centerRight,
                              child: Container(
                                constraints: const BoxConstraints(
                                  maxWidth: 320,
                                ),
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.actionSoft,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (!hasOfferRow) tradePanel(),
                                    if (trade.canOffer &&
                                        trade.product != null) ...[
                                      FilledButton(
                                        onPressed: openingOffer
                                            ? null
                                            : () => offer(trade.product!),
                                        child: Text(
                                          trade.fixedPrice
                                              ? AppLocalizations.of(
                                                  context,
                                                )!.productBuy
                                              : AppLocalizations.of(
                                                  context,
                                                )!.productOfferTitle,
                                        ),
                                      ),
                                      // Đánh giá chỉ mở sau khi người bán
                                      // chấp nhận đề nghị
                                      const SizedBox(height: 6),
                                      Text(
                                        AppLocalizations.of(
                                          context,
                                        )!.reviewNeedsDealHint,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          }
                          final messageOffset = offset - extraRows;
                          if (messageOffset == messages.length) {
                            return TextButton(
                              onPressed: () async {
                                try {
                                  await cubit.older();
                                } catch (_) {
                                  if (mounted) {
                                    notice(
                                      // context của State (đã kiểm mounted),
                                      // không phải context của builder
                                      AppLocalizations.of(
                                        this.context,
                                      )!.chatOlderFailed,
                                    );
                                  }
                                }
                              },
                              child: Text(
                                AppLocalizations.of(context)!.chatShowOlder,
                              ),
                            );
                          }
                          final index = messages.length - 1 - messageOffset;
                          final message = messages[index];
                          final first =
                              index == 0 ||
                              !DateUtils.isSameDay(
                                message.createdAt,
                                messages[index - 1].createdAt,
                              );
                          return Column(
                            key: ValueKey(message.rowKey),
                            children: [
                              if (first)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  child: Text(
                                    DateFormat(
                                      'EEEE, dd/MM/yyyy',
                                      Localizations.localeOf(
                                        context,
                                      ).languageCode,
                                    ).format(message.createdAt),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ),
                              _MessageBubble(
                                key: const ValueKey('message-bubble'),
                                message: message,
                                thread: cubit.conversationId,
                                mine: state.isMine(message),
                                offerAccepted:
                                    canTrade &&
                                    trade.agreement != null &&
                                    trade.offer != null &&
                                    message.offerId == trade.offer!.id,
                                tradePanel:
                                    canTrade &&
                                        trade.agreement == null &&
                                        trade.offer != null &&
                                        message.offerId == trade.offer!.id
                                    ? tradePanel(offerContentShown: true)
                                    : null,
                                // Tin cuối mình gửi: Đã gửi / Đã xem
                                seen:
                                    message.delivery == null &&
                                        message.id == lastMine?.id
                                    ? (message.sequence ?? 0) <=
                                          (state
                                                  .conversation
                                                  ?.otherReadSequence ??
                                              0)
                                    : null,
                                onOpenProduct: message.product == null
                                    ? null
                                    : () => context.push(
                                        ProductDetailView.location(
                                          message.product!.id,
                                        ),
                                      ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                if (state.conversation?.blocked == true)
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        AppLocalizations.of(context)!.chatBlockedNotice,
                      ),
                    ),
                  )
                else ...[
                  if (quoted case final product?)
                    ListTile(
                      title: ChatProductPreview(
                        product: product,
                        compact: true,
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => quoted = null),
                      ),
                    ),
                  if (attachment case final file?)
                    ListTile(
                      leading: const Icon(Icons.attachment),
                      title: Text(
                        file.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: uploading
                            ? null
                            : () => setState(() => attachment = null),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
                    child: Row(
                      children: [
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.add_circle_outline),
                          tooltip: AppLocalizations.of(context)!.chatAttach,
                          enabled: !uploading && person != null,
                          onSelected: choose,
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'media',
                              child: Text(
                                AppLocalizations.of(context)!.chatAttachMedia,
                              ),
                            ),
                            PopupMenuItem(
                              value: 'address',
                              child: Text(
                                AppLocalizations.of(context)!.chatSendAddress,
                              ),
                            ),
                          ],
                        ),
                        Expanded(
                          child: TextField(
                            focusNode: focus,
                            controller: composer,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => send(),
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(
                                context,
                              )!.chatInputHint,
                              fillColor: AppColors.surface,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(8),
                                ),
                                borderSide: BorderSide(
                                  color: Color(0xFFE5E7EB),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(8),
                                ),
                                borderSide: BorderSide(
                                  color: AppColors.actionPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: AppLocalizations.of(
                            context,
                          )!.chatSendMessage,
                          onPressed: uploading || person == null ? null : send,
                          icon: uploading
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(AppIcons.send),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.person});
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
                activityLabel(person),
                style: TextStyle(
                  fontSize: 11,
                  color: person.isOnline
                      ? const Color(0xFF22A06B)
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

/// Dòng đầu `<nhãn giá>: <giá>` do form trả giá ghép vào tin, theo ngôn ngữ
/// của người gửi: lấy nhãn từ mọi ngôn ngữ app hỗ trợ thay vì viết cứng.
final RegExp _offerPriceLine = RegExp(
  '^(?:${AppLocalizations.supportedLocales.map((locale) => RegExp.escape(lookupAppLocalizations(locale).productOfferAmountLabel)).join('|')}):[^\\r\\n]*(?:\\r?\\n|\$)',
);

/// Lời nhắn của tin trả giá, đã bỏ dòng giá (giá hiện riêng từ offerPrice)
@visibleForTesting
String offerNote(String text) => text.replaceFirst(_offerPriceLine, '').trim();

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    super.key,
    required this.message,
    required this.mine,
    required this.thread,
    this.onOpenProduct,
    this.seen,
    this.tradePanel,
    this.offerAccepted = false,
  });
  final ChatMessage message;
  final bool mine;
  final String thread;
  final VoidCallback? onOpenProduct;

  /// Chỉ có ở tin cuối mình gửi: true "Đã xem", false "Đã gửi"
  final bool? seen;
  final Widget? tradePanel;
  final bool offerAccepted;

  @override
  Widget build(BuildContext context) {
    final time = message.createdAt;
    final result = message.offerResult;
    final plainText =
        result == null &&
        message.offerAmount == null &&
        message.mediaName == null &&
        message.product == null;
    final isOffer = message.offerAmount != null;
    final note = offerNote(message.text);
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: isOffer ? 320 : 285),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(
          color: mine ? AppColors.actionSoft : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(16),
        ),
        child: _fitPlainText(
          plainText,
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if ((result, message.product) case (null, final product?)) ...[
                ChatProductPreview(
                  product: product,
                  compact: true,
                  priceColor: isOffer ? AppColors.textSecondary : null,
                  priceStrikethrough: offerAccepted,
                  onTap: onOpenProduct,
                ),
                SizedBox(height: isOffer ? 16 : 8),
              ],
              if (result != null)
                _OfferResultBody(result)
              else if (offerAccepted) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    AppLocalizations.of(context)!.offerAcceptedStatus,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: AppColors.success),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    CurrencyFormatter.formatVnd(
                      message.offerAmount!,
                      locale: Localizations.localeOf(context).toLanguageTag(),
                    ),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.success,
                    ),
                  ),
                ),
              ] else if (isOffer) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    // Tin giá cố định: thẻ "Tôi muốn mua", giá hiện bên dưới
                    message.buyRequest
                        ? AppLocalizations.of(context)!.buyRequestCard
                        : note.isEmpty
                        ? AppLocalizations.of(context)!.sellerOfferNote
                        : note,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    CurrencyFormatter.formatVnd(
                      message.offerAmount!,
                      locale: Localizations.localeOf(context).toLanguageTag(),
                    ),
                    key: ValueKey('offer-price-${message.id}'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.success,
                    ),
                  ),
                ),
                if (tradePanel != null) ...[
                  const SizedBox(height: 12),
                  tradePanel!,
                ],
              ] else if (message.mediaName != null)
                ChatAttachment(thread: thread, message: message)
              else
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(message.text),
                ),
              const SizedBox(height: 3),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    [
                      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                      if ((seen, AppLocalizations.of(context)) case (
                        final seen?,
                        final l?,
                      ))
                        seen ? l.chatSeen : l.chatSent,
                    ].join(' | '),
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (mine && message.isSending) ...[
                    const SizedBox(width: 4),
                    Tooltip(
                      message: AppLocalizations.of(context)!.chatMessageSending,
                      child: const Icon(
                        Icons.schedule,
                        size: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  if (seen == true) ...[
                    const SizedBox(width: 3),
                    const Icon(
                      Icons.check_circle,
                      size: 11,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ],
              ),
              if (message.isFailed)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: InkWell(
                    onTap: message.retryable
                        ? () => context.read<ConversationCubit>().retry(
                            message.id,
                          )
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Text(
                        AppLocalizations.of(context)!.chatSendError(
                          chatApiErrorMessage(
                                message.failureCode,
                                message.failureMessage,
                                AppLocalizations.of(context)!,
                              ) ??
                              AppLocalizations.of(context)!.chatTapToRetry,
                        ),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nội dung bong bóng kết quả đề nghị: giá đã nằm ở bong bóng đề nghị phía trên
/// nên chỉ ghi kết quả, kèm hạn đánh giá khi chấp nhận
class _OfferResultBody extends StatelessWidget {
  const _OfferResultBody(this.result);
  final ChatOfferResult result;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final (icon, color, title) = result.accepted
        ? (AppIcons.checkCircleActive, AppColors.success, l.offerResultAccepted)
        : result.rejected
        ? (AppIcons.remove, AppColors.error, l.offerResultRejected)
        : (Icons.undo_rounded, AppColors.textSecondary, l.offerResultCancelled);
    final deadline = result.accepted ? result.reviewDeadline : null;
    return Column(
      key: ValueKey('offer-result-${result.status}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
        if (deadline != null) ...[
          const SizedBox(height: 4),
          Text(
            l.offerResultReviewUntil(DateFormat('dd/MM/yyyy').format(deadline)),
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

/// Bong bóng chữ thường co theo nội dung, chữ canh trái còn giờ gửi canh phải
Widget _fitPlainText(bool plain, Widget child) =>
    plain ? IntrinsicWidth(child: child) : child;
