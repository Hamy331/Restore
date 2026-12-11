import 'package:equatable/equatable.dart';

import '../models/listing_promotion.dart';

enum BoostListingStatus { loading, ready, failure }

class BoostListingState extends Equatable {
  const BoostListingState({
    this.status = BoostListingStatus.loading,
    this.promotion,
    this.selectedPackageId,
    this.selectedBoostDays = 1,
    this.selectedKind,
    this.busyKind,
    this.changed = false,
  });

  final BoostListingStatus status;
  final ListingPromotion? promotion;

  /// Gói Spotlight đang chọn (mặc định gói ngắn nhất)
  final String? selectedPackageId;
  final int selectedBoostDays;

  /// Loại quảng bá người dùng đang chọn để thanh toán; null = chưa chọn
  /// (trang tự chọn đẩy tin, hoặc Spotlight khi đẩy tin đang chạy)
  final PromotionKind? selectedKind;

  /// Loại quảng bá đang gửi yêu cầu (đẩy tin hoặc Spotlight): chỉ nút đó hiện
  /// đang tải, null khi rảnh
  final PromotionKind? busyKind;

  /// Đang gửi yêu cầu: khoá mọi nút, chặn bấm liên tục
  bool get busy => busyKind != null;

  /// Đã đẩy hoặc mua Spotlight trong lần mở trang này: trang trước cần tải lại
  final bool changed;

  BoostListingState copyWith({
    BoostListingStatus? status,
    ListingPromotion? promotion,
    String? selectedPackageId,
    int? selectedBoostDays,
    PromotionKind? selectedKind,
    PromotionKind? Function()? busyKind,
    bool? changed,
  }) => BoostListingState(
    status: status ?? this.status,
    promotion: promotion ?? this.promotion,
    selectedPackageId: selectedPackageId ?? this.selectedPackageId,
    selectedBoostDays: selectedBoostDays ?? this.selectedBoostDays,
    selectedKind: selectedKind ?? this.selectedKind,
    busyKind: busyKind == null ? this.busyKind : busyKind(),
    changed: changed ?? this.changed,
  );

  @override
  List<Object?> get props => [
    status,
    promotion,
    selectedPackageId,
    selectedBoostDays,
    selectedKind,
    busyKind,
    changed,
  ];
}

/// Kết quả một lần đẩy tin / mua Spotlight, để trang báo người dùng
sealed class PromotionOutcome {
  const PromotionOutcome();
}

class PromotionDone extends PromotionOutcome {
  const PromotionDone(this.kind);
  final PromotionKind kind;
}

/// Thiếu [missing] xu: mở trang nạp xu
class PromotionNeedsTopUp extends PromotionOutcome {
  const PromotionNeedsTopUp(this.missing);
  final int missing;
}

/// Quảng bá cùng loại đang chạy tới [until]
class PromotionStillRunning extends PromotionOutcome {
  const PromotionStillRunning(this.kind, this.until);
  final PromotionKind kind;
  final DateTime? until;
}

class PromotionFailed extends PromotionOutcome {
  const PromotionFailed([this.message]);
  final String? message;
}
