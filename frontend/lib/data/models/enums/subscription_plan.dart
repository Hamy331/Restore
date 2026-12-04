import 'package:restore/l10n/app_localizations.dart';

/// Hạng gói Business, độc lập với trạng thái người bán Professional.
/// [tier] khớp `StoreTier` ở backend: PERSONAL (Miễn phí), BASIC, GROWING, PRO.
///
/// Mọi chỗ đổi tier sang gói trong app đi qua [fromTier], không tự so chuỗi.
enum SubscriptionPlan {
  /// Gói Business miễn phí, áp dụng cho mọi loại tài khoản.
  personal('PERSONAL'),

  /// Gói Basic.
  basic('BASIC'),

  /// Gói Growing.
  growing('GROWING'),

  /// Gói Pro; quyền người bán Professional được kiểm tra riêng.
  shop('PRO');

  const SubscriptionPlan(this.tier);

  /// Giá trị `StoreTier` ở backend
  final String tier;

  /// Tier không rõ hoặc null là gói Miễn phí.
  static SubscriptionPlan fromTier(String? tier) {
    for (final plan in values) {
      if (plan.tier == tier) return plan;
    }
    return personal;
  }

  String label(AppLocalizations l10n) => switch (this) {
    personal => l10n.plansFreeBusiness,
    basic => l10n.planBasic,
    growing => l10n.planGrowing,
    shop => l10n.planShop,
  };
}
