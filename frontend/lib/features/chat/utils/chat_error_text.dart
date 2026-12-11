import 'package:dio/dio.dart';
import 'package:restore/l10n/app_localizations.dart';

/// Câu lỗi cho người dùng từ lỗi API chat / giao dịch: `code` và `error`
/// (câu tiếng Việt) trong body.
///
/// - Tiếng Việt: dùng câu server (cụ thể hơn, VD "Hai bên chưa thống nhất giá.").
/// - Ngôn ngữ khác: dịch theo [code]; mã chưa biết thì trả null để nơi gọi
///   dùng câu chung, không hiện câu tiếng Việt.
String? chatApiErrorMessage(
  String? code,
  String? serverMessage,
  AppLocalizations l,
) {
  if (l.localeName == 'vi' && serverMessage != null) return serverMessage;
  return switch (code) {
    'TRADE_CHANGED' => l.errTradeChanged,
    'TRADE_FORBIDDEN' || 'INVALID_ACTION' => l.errTradeForbidden,
    'REVIEW_CLOSED' => l.errReviewClosed,
    'REVIEW_LOCKED' => l.errReviewLocked,
    'INVALID_REVIEW' || 'INVALID_TAG' => l.errInvalidReview,
    'REPLY_NOT_ALLOWED' => l.errReplyNotAllowed,
    'INVALID_REPLY' => l.errInvalidReply,
    'OFFER_NOT_FOUND' => l.errOfferNotFound,
    'OFFER_EXPIRED' => l.errOfferExpired,
    'OFFER_AGREED' => l.errOfferAgreed,
    'OFFER_PENDING' => l.errOfferPending,
    'OFFER_LIMIT' => l.errOfferLimit,
    'INVALID_OFFER' => l.errInvalidOffer,
    'FIXED_PRICE' => l.errFixedPrice,
    'OFFER_OWN_LISTING' => l.errOfferOwnListing,
    'LISTING_UNAVAILABLE' || 'LISTING_NOT_FOUND' => l.errListingUnavailable,
    'INVALID_STATUS' || 'INVALID_STATUS_CHANGE' => l.errStatusChange,
    'CONVERSATION_NOT_FOUND' => l.errConversationNotFound,
    'CHAT_BLOCKED' => l.errChatBlocked,
    'INVALID_MESSAGE' => l.errInvalidMessage,
    'PHONE_NOT_VERIFIED' => l.phoneRequiredBody,
    _ => null,
  };
}

/// [chatApiErrorMessage] đọc từ lỗi Dio; không đọc được thì câu chung
String tradeErrorText(Object error, AppLocalizations l) {
  final data = error is DioException ? error.response?.data : null;
  if (data is! Map) return l.tradeError;
  return chatApiErrorMessage(
        data['code'] as String?,
        data['error'] as String?,
        l,
      ) ??
      l.tradeError;
}
