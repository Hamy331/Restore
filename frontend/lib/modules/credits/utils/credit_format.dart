import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:restore/core/utils/formatters/currency_formatter.dart';
import 'package:restore/data/models/credit_topup_model.dart';
import 'package:restore/data/models/credit_transaction_model.dart';
import 'package:restore/data/models/enums/credit_enums.dart';
import 'package:restore/l10n/app_localizations.dart';

/// Cách hiển thị số xu, tiền và tên giao dịch dùng chung trong module xu
class CreditFormat {
  CreditFormat._();

  static String _locale(BuildContext context) =>
      Localizations.localeOf(context).toLanguageTag();

  /// Số có dấu phân cách theo ngôn ngữ, VD 1.250
  static String number(BuildContext context, int value) =>
      CurrencyFormatter.formatNumber(value, locale: _locale(context));

  /// "125 xu" / "125 points"
  static String points(BuildContext context, int value) =>
      AppLocalizations.of(context)!.creditPoints(value, number(context, value));

  static String vnd(BuildContext context, int value) =>
      CurrencyFormatter.formatVnd(value, locale: _locale(context));

  static String date(BuildContext context, DateTime value) =>
      DateFormat('dd/MM/yyyy', _locale(context)).format(value);

  static String dateTime(BuildContext context, DateTime value) =>
      DateFormat('HH:mm · dd/MM', _locale(context)).format(value);

  static String time(BuildContext context, DateTime value) =>
      DateFormat('HH:mm', _locale(context)).format(value);

  /// Thời gian còn lại dạng mm:ss, VD 14:59; hết giờ thì 00:00
  static String countdown(Duration left) {
    final seconds = left.isNegative ? 0 : left.inSeconds;
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(seconds ~/ 60)}:${two(seconds % 60)}';
  }

  /// Số xu có dấu: +110 / −5
  static String signed(BuildContext context, int value) =>
      '${value >= 0 ? '+' : '−'}${number(context, value.abs())}';

  static String transactionTitle(AppLocalizations l10n, CreditTxnType type) =>
      switch (type) {
        CreditTxnType.topup => l10n.creditTxnTopup,
        CreditTxnType.bonus => l10n.creditTxnBonus,
        CreditTxnType.spend => l10n.creditTxnSpend,
        CreditTxnType.refund => l10n.creditTxnRefund,
        CreditTxnType.expire => l10n.creditTxnExpire,
        CreditTxnType.adjust => l10n.creditTxnAdjust,
      };

  static String methodName(AppLocalizations l10n, CreditPayMethod method) =>
      switch (method) {
        CreditPayMethod.vnpay => l10n.creditMethodVnpay,
        CreditPayMethod.vietQr => l10n.creditMethodVietqr,
      };

  /// Cách trả kèm ngân hàng / loại thẻ VNPAY báo về, VD "VNPAY · ATM NCB"
  static String methodDetail(AppLocalizations l10n, CreditTopupModel order) {
    final card = [order.cardType, order.bankCode].whereType<String>().join(' ');
    final name = methodName(l10n, order.method);
    return card.isEmpty ? name : '$name · $card';
  }

  /// Lý do đơn không thành công theo mã VNPAY (vnp_ResponseCode); đơn hết hạn
  /// chưa trả có lý do riêng
  static String failReason(AppLocalizations l10n, CreditTopupModel order) {
    if (order.status == TopupStatus.expired) return l10n.creditReasonExpired;
    return switch (order.responseCode) {
      '24' => l10n.creditReasonCancelled,
      '51' => l10n.creditReasonBalance,
      '10' || '13' || '79' => l10n.creditReasonOtp,
      '12' => l10n.creditReasonLocked,
      '09' => l10n.creditReasonNotRegistered,
      '11' => l10n.creditReasonTimeout,
      '65' => l10n.creditReasonLimit,
      '75' => l10n.creditReasonMaintenance,
      // Không có mã VNPAY: huỷ trong app hoặc giả lập thất bại
      _ => l10n.creditReasonOther,
    };
  }

  /// Dòng phụ của giao dịch: ghi chú hoặc mã đơn nạp, kèm thời gian
  static String transactionSubtitle(
    BuildContext context,
    CreditTransactionModel item,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final detail =
        item.note ??
        (item.topupCode == null ? null : l10n.creditTxnOrder(item.topupCode!));
    final when = dateTime(context, item.createdAt);
    return detail == null ? when : '$detail · $when';
  }
}
