import 'package:equatable/equatable.dart';

import 'enums/credit_enums.dart';

/// Đơn nạp xu (bảng CreditTopupOrder) kèm cách trả do backend trả về
class CreditTopupModel extends Equatable {
  final String id;

  /// Mã ngắn, VD RS8F2K1X
  final String code;
  final TopupStatus status;
  final CreditPayMethod method;
  final int amountVnd;
  final int credits;
  final int bonusCredits;
  final DateTime expiresAt;
  final DateTime? paidAt;

  /// Đang ở chế độ thử: được giả lập kết quả trả tiền
  final bool sandbox;

  /// Trang thanh toán VNPAY của đơn (có khi đơn còn chờ trả)
  final String? paymentUrl;

  /// Mã giao dịch thanh toán, VD VNPAY-14732658 (có khi đã trả)
  final String? providerTxnId;

  /// Ngân hàng / loại thẻ VNPAY báo về, VD NCB / ATM
  final String? bankCode;
  final String? cardType;

  /// vnp_ResponseCode VNPAY báo về: 00 thành công, còn lại là lý do thất bại
  final String? responseCode;

  /// Đơn trả gói Business qua VNPAY (không phải nạp xu): gói kích hoạt khi tiền về
  final String? planPackageId;

  const CreditTopupModel({
    required this.id,
    required this.code,
    required this.status,
    required this.method,
    required this.amountVnd,
    required this.credits,
    required this.bonusCredits,
    required this.expiresAt,
    this.paidAt,
    this.sandbox = false,
    this.paymentUrl,
    this.providerTxnId,
    this.bankCode,
    this.cardType,
    this.responseCode,
    this.planPackageId,
  });

  /// Mã giao dịch VNPAY (bỏ tiền tố VNPAY-), null khi chưa trả hoặc trả giả lập
  String? get vnpayTransactionNo {
    final id = providerTxnId;
    return id != null && id.startsWith('VNPAY-') ? id.substring(6) : null;
  }

  /// Đơn này trả cho một gói Business
  bool get isPlanPayment => planPackageId != null;

  int get totalCredits => credits + bonusCredits;

  factory CreditTopupModel.fromJson(Map<String, dynamic> json) {
    final payment = json['payment'];
    final pay = payment is Map ? Map<String, dynamic>.from(payment) : const {};
    final vnpay = pay['vnpay'];
    String? text(Object? value) =>
        value is String && value.isNotEmpty ? value : null;
    return CreditTopupModel(
      id: '${json['id']}',
      code: '${json['code'] ?? ''}',
      status: TopupStatus.fromApi(json['status'] as String?),
      method: CreditPayMethod.fromApi(json['method'] as String?),
      amountVnd: (json['amountVnd'] as num?)?.toInt() ?? 0,
      credits: (json['credits'] as num?)?.toInt() ?? 0,
      bonusCredits: (json['bonusCredits'] as num?)?.toInt() ?? 0,
      expiresAt:
          DateTime.tryParse('${json['expiresAt']}')?.toLocal() ??
          DateTime.now(),
      paidAt: DateTime.tryParse('${json['paidAt']}')?.toLocal(),
      sandbox: pay['sandbox'] == true,
      paymentUrl: vnpay is Map ? text(vnpay['paymentUrl']) : null,
      providerTxnId: text(json['providerTxnId']),
      bankCode: text(json['providerBankCode']),
      cardType: text(json['providerCardType']),
      responseCode: text(json['providerResponseCode']),
      planPackageId: json['planPackageId'] as String?,
    );
  }

  CreditTopupModel copyWith({TopupStatus? status, DateTime? paidAt}) =>
      CreditTopupModel(
        id: id,
        code: code,
        status: status ?? this.status,
        method: method,
        amountVnd: amountVnd,
        credits: credits,
        bonusCredits: bonusCredits,
        expiresAt: expiresAt,
        paidAt: paidAt ?? this.paidAt,
        sandbox: sandbox,
        paymentUrl: paymentUrl,
        providerTxnId: providerTxnId,
        bankCode: bankCode,
        cardType: cardType,
        responseCode: responseCode,
        planPackageId: planPackageId,
      );

  @override
  List<Object?> get props => [
    id,
    code,
    status,
    method,
    amountVnd,
    paidAt,
    paymentUrl,
    responseCode,
  ];
}
