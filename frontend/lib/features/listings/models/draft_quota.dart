import 'package:equatable/equatable.dart';
import 'package:restore/data/models/enums/subscription_plan.dart';

/// Số tin nháp đang giữ so với giới hạn của gói, nhận từ API
/// `GET /listings/drafts/quota`. Gói Miễn phí 3, Basic 10, Growing 20, Pro 30
/// (backend quyết định, admin chỉnh được trong gói).
class DraftQuota extends Equatable {
  final int used;
  final int limit;

  const DraftQuota({required this.used, required this.limit});

  /// Giới hạn mặc định của tài khoản cá nhân (dữ liệu mẫu)
  static const int personalLimit = 3;

  /// Giới hạn mẫu theo gói Business.
  static int mockLimitFor(SubscriptionPlan plan) => switch (plan) {
    SubscriptionPlan.personal => personalLimit,
    SubscriptionPlan.basic => 10,
    SubscriptionPlan.growing => 20,
    SubscriptionPlan.shop => 30,
  };

  int get remaining => (limit - used).clamp(0, limit);
  bool get isFull => used >= limit;

  factory DraftQuota.fromJson(Map<String, dynamic> json) => DraftQuota(
    used: (json['used'] as num?)?.toInt() ?? 0,
    limit: (json['limit'] as num).toInt(),
  );

  @override
  List<Object?> get props => [used, limit];
}

/// Đã giữ đủ số tin nháp của gói (API trả 409 `DRAFT_LIMIT_REACHED`)
class DraftLimitReachedException implements Exception {
  const DraftLimitReachedException();

  static const String code = 'DRAFT_LIMIT_REACHED';
}
